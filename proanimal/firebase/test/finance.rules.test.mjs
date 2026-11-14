// Testes das regras de finanças e comprovantes (ADR 0012). Cobrem CA-12 a
// CA-16, CA-19, CA-28 a CA-30, CA-34 e CA-35 da demanda 005. Dados 100%
// fictícios.
import { before, after, beforeEach, describe, test } from 'node:test';
import { readFileSync } from 'node:fs';
import {
  initializeTestEnvironment,
  assertFails,
  assertSucceeds,
} from '@firebase/rules-unit-testing';
import {
  addDoc, collection, deleteDoc, doc, getDoc, getDocs, query, serverTimestamp,
  setDoc, Timestamp, updateDoc, deleteField, where, writeBatch, Bytes,
} from 'firebase/firestore';

let env;

before(async () => {
  env = await initializeTestEnvironment({
    projectId: 'demo-proanimal',
    firestore: { rules: readFileSync('firestore.rules', 'utf8') },
  });
});

after(async () => {
  await env.cleanup();
});

const admin = () => env.authenticatedContext('admin1').firestore();
const stranger = () => env.authenticatedContext('stranger1').firestore();
const visitor = () => env.unauthenticatedContext().firestore();

beforeEach(async () => {
  await env.clearFirestore();
  await env.withSecurityRulesDisabled(async (ctx) => {
    await setDoc(doc(ctx.firestore(), 'admins/admin1'), { nome: 'conta de teste' });
  });
});

const receipt = (extra = {}) => ({
  bytes: Bytes.fromUint8Array(new Uint8Array([1, 2, 3])),
  contentType: 'application/pdf', name: 'comprovante.pdf', ...extra,
});

const moneyDonation = (extra = {}) => ({
  type: 'money', donorName: 'Doador Teste', phone: '16900000000',
  showName: false, status: 'pending', method: 'Pix', amountCents: 5000,
  receiptName: 'comprovante.pdf',
  donatedAt: serverTimestamp(), createdAt: serverTimestamp(),
  origin: 'public', ...extra,
});

const ledger = (extra = {}) => ({
  type: 'expense', description: 'Ração do mês', amountCents: 8900,
  category: 'food', date: Timestamp.fromDate(new Date('2026-11-03')),
  isPublic: true, source: 'manual', receiptName: 'nota.pdf',
  receiptType: 'application/pdf', createdAt: serverTimestamp(),
  updatedAt: serverTimestamp(), ...extra,
});

/** Aviso público: doação + comprovante no mesmo lote, como o app. */
async function submitMoney(db, data = moneyDonation(), r = receipt()) {
  const ref = doc(collection(db, 'donations'));
  const batch = writeBatch(db);
  batch.set(doc(db, `donationReceipts/${ref.id}`), r);
  batch.set(ref, data);
  await batch.commit();
  return ref.id;
}

/** Doação financeira pendente criada sem passar pelas regras. */
async function seedMoney(extra = {}) {
  const id = 'don1';
  await env.withSecurityRulesDisabled(async (ctx) => {
    const db = ctx.firestore();
    await setDoc(doc(db, `donations/${id}`), {
      ...moneyDonation(), donatedAt: Timestamp.now(), createdAt: Timestamp.now(),
      ...extra,
    });
    await setDoc(doc(db, `donationReceipts/${id}`), receipt());
  });
  return id;
}

/** Lote que confirma a doação e cria a receita, como o app. */
function confirmBatch(db, id, { description = 'Doação anônima', showName = false,
  authorized = showName, donorName = 'Doador Teste', amountCents = 5000, entry = {} } = {}) {
  const batch = writeBatch(db);
  batch.update(doc(db, `donations/${id}`), {
    status: 'confirmed', confirmedAt: serverTimestamp(),
  });
  batch.set(doc(db, `ledger/${id}`), ledger({
    type: 'income', description, amountCents, category: 'donations',
    source: 'donation', receiptName: 'comprovante.pdf', ...entry,
  }));
  batch.set(doc(db, `ledgerPrivate/${id}`), { donorName, showName, authorized });
  batch.set(doc(db, `ledgerReceipts/${id}`), receipt());
  return batch;
}

/** Estado confirmado completo (sem passar pelas regras). */
async function seedConfirmed({ showName = false } = {}) {
  const id = await seedMoney({ showName, status: 'confirmed', confirmedAt: Timestamp.now() });
  await env.withSecurityRulesDisabled(async (ctx) => {
    const db = ctx.firestore();
    await setDoc(doc(db, `ledger/${id}`), ledger({
      type: 'income', description: showName ? 'Doação · Doador Teste' : 'Doação anônima',
      amountCents: 5000, category: 'donations', source: 'donation',
      receiptName: 'comprovante.pdf', createdAt: Timestamp.now(), updatedAt: Timestamp.now(),
    }));
    await setDoc(doc(db, `ledgerPrivate/${id}`), { donorName: 'Doador Teste', showName, authorized: showName });
    await setDoc(doc(db, `ledgerReceipts/${id}`), receipt());
  });
  return id;
}

/** Lançamento manual com comprovante (sem passar pelas regras). */
async function seedManual(id, extra = {}, r = receipt({ name: 'nota.pdf' })) {
  await env.withSecurityRulesDisabled(async (ctx) => {
    const db = ctx.firestore();
    await setDoc(doc(db, `ledger/${id}`), ledger({
      createdAt: Timestamp.now(), updatedAt: Timestamp.now(), ...extra,
    }));
    await setDoc(doc(db, `ledgerReceipts/${id}`), r);
  });
}

function createManual(db, id, entry = {}, r = receipt({ name: 'nota.pdf' })) {
  const batch = writeBatch(db);
  batch.set(doc(db, `ledger/${id}`), ledger(entry));
  batch.set(doc(db, `ledgerReceipts/${id}`), r);
  return batch.commit();
}

describe('CA-17 e CA-30: comprovante no aviso público', () => {
  test('visitante avisa o Pix com comprovante', async () => {
    await assertSucceeds(submitMoney(visitor()));
  });

  test('sem comprovante o aviso é recusado', async () => {
    const ref = doc(collection(visitor(), 'donations'));
    await assertFails(setDoc(ref, moneyDonation()));
  });

  test('comprovante com nome diferente, tipo ou tamanho inválidos é recusado', async () => {
    await assertFails(submitMoney(visitor(), moneyDonation(), receipt({ name: 'outro.pdf' })));
    await assertFails(submitMoney(visitor(), moneyDonation(), receipt({ contentType: 'text/html' })));
    await assertFails(submitMoney(visitor(), moneyDonation(), receipt({
      bytes: Bytes.fromUint8Array(new Uint8Array(700001)),
    })));
    await assertFails(submitMoney(visitor(), moneyDonation(), receipt({
      bytes: Bytes.fromUint8Array(new Uint8Array(0)),
    })));
    await assertFails(submitMoney(visitor(), moneyDonation(), receipt({ extra: 'x' })));
  });

  test('aceita comprovante com exatamente 700000 bytes e imagem', async () => {
    await assertSucceeds(submitMoney(visitor(), moneyDonation(), receipt({
      bytes: Bytes.fromUint8Array(new Uint8Array(700000)), contentType: 'image/jpeg',
    })));
  });

  test('visitante não grava comprovante solto nem de doação já existente', async () => {
    await assertFails(setDoc(doc(visitor(), 'donationReceipts/solto'), receipt()));
    const id = await seedMoney();
    await assertFails(setDoc(doc(visitor(), `donationReceipts/${id}`), receipt()));
  });

  test('comprovante da doação só é lido por administrador', async () => {
    const id = await submitMoney(visitor());
    await assertFails(getDoc(doc(visitor(), `donationReceipts/${id}`)));
    await assertFails(getDoc(doc(stranger(), `donationReceipts/${id}`)));
    await assertSucceeds(getDoc(doc(admin(), `donationReceipts/${id}`)));
  });

  test('doação de materiais não leva comprovante', async () => {
    await assertSucceeds(addDoc(collection(visitor(), 'donations'), {
      type: 'materials', donorName: 'Doador Teste', phone: '16900000000',
      showName: true, status: 'pending', method: 'Entrega no abrigo',
      itemName: 'Ração para filhotes', quantity: '10 kg',
      donatedAt: serverTimestamp(), createdAt: serverTimestamp(), origin: 'public',
    }));
  });
});

describe('CA-12, CA-13, CA-15: confirmar cria a receita, desfazer a remove', () => {
  test('o lote de confirmação é aceito (dentro do limite de leituras)', async () => {
    const id = await seedMoney();
    await assertSucceeds(confirmBatch(admin(), id).commit());
    const entry = await getDoc(doc(admin(), `ledger/${id}`));
    assert_(entry.exists());
  });

  test('confirmar sem a receita no mesmo lote é recusado', async () => {
    const id = await seedMoney();
    await assertFails(updateDoc(doc(admin(), `donations/${id}`), {
      status: 'confirmed', confirmedAt: serverTimestamp(),
    }));
  });

  test('criar a receita sem confirmar a doação é recusado', async () => {
    const id = await seedMoney();
    const db = admin();
    const batch = writeBatch(db);
    batch.set(doc(db, `ledger/${id}`), ledger({
      type: 'income', description: 'Doação anônima', amountCents: 5000,
      category: 'donations', source: 'donation', receiptName: 'comprovante.pdf',
    }));
    batch.set(doc(db, `ledgerPrivate/${id}`), { donorName: 'Doador Teste', showName: false, authorized: false });
    batch.set(doc(db, `ledgerReceipts/${id}`), receipt());
    await assertFails(batch.commit());
  });

  test('valor diferente do da doação é recusado', async () => {
    const id = await seedMoney();
    await assertFails(confirmBatch(admin(), id, { amountCents: 9999 }).commit());
  });

  test('visitante e logado que não é administrador não confirmam', async () => {
    const id = await seedMoney();
    await assertFails(confirmBatch(visitor(), id).commit());
    await assertFails(confirmBatch(stranger(), id).commit());
  });

  test('doação de materiais confirma sem criar lançamento', async () => {
    let id;
    await env.withSecurityRulesDisabled(async (ctx) => {
      const ref = await addDoc(collection(ctx.firestore(), 'donations'), {
        type: 'materials', donorName: 'Doador Teste', phone: '16900000000',
        showName: true, status: 'pending', method: 'Entrega no abrigo',
        itemName: 'Areia sanitária', quantity: '3 caixas',
        donatedAt: Timestamp.now(), createdAt: Timestamp.now(), origin: 'public',
      });
      id = ref.id;
    });
    await assertSucceeds(updateDoc(doc(admin(), `donations/${id}`), {
      status: 'confirmed', confirmedAt: serverTimestamp(),
    }));
  });

  test('desfazer: volta a pendente e remove a receita no mesmo lote', async () => {
    const id = await seedConfirmed();
    const db = admin();
    const batch = writeBatch(db);
    batch.update(doc(db, `donations/${id}`), { status: 'pending', confirmedAt: deleteField() });
    batch.delete(doc(db, `ledger/${id}`));
    batch.delete(doc(db, `ledgerPrivate/${id}`));
    batch.delete(doc(db, `ledgerReceipts/${id}`));
    await assertSucceeds(batch.commit());
  });

  test('desfazer sem remover a receita, ou remover a receita sem desfazer, é recusado', async () => {
    const id = await seedConfirmed();
    await assertFails(updateDoc(doc(admin(), `donations/${id}`), {
      status: 'notReceived', confirmedAt: deleteField(),
    }));
    const db = admin();
    const batch = writeBatch(db);
    batch.delete(doc(db, `ledger/${id}`));
    batch.delete(doc(db, `ledgerReceipts/${id}`));
    batch.delete(doc(db, `ledgerPrivate/${id}`));
    await assertFails(batch.commit());
  });

  test('excluir a receita (e a doação desfeita) é aceito; excluir a doação confirmada sozinha, não', async () => {
    const id = await seedConfirmed();
    await assertFails(deleteDoc(doc(admin(), `donations/${id}`)));
    const db = admin();
    const batch = writeBatch(db);
    batch.delete(doc(db, `donations/${id}`));
    batch.delete(doc(db, `donationReceipts/${id}`));
    batch.delete(doc(db, `ledger/${id}`));
    batch.delete(doc(db, `ledgerPrivate/${id}`));
    batch.delete(doc(db, `ledgerReceipts/${id}`));
    await assertSucceeds(batch.commit());
  });

  test('registro manual financeiro já confirmado exige a receita no lote', async () => {
    const db = admin();
    const ref = doc(collection(db, 'donations'));
    const donation = moneyDonation({
      origin: 'manual', status: 'confirmed', confirmedAt: serverTimestamp(),
      phone: '', donatedAt: Timestamp.fromDate(new Date('2026-11-01')),
    });
    const sem = writeBatch(db);
    sem.set(doc(db, `donationReceipts/${ref.id}`), receipt());
    sem.set(ref, donation);
    await assertFails(sem.commit());

    const com = writeBatch(db);
    com.set(doc(db, `donationReceipts/${ref.id}`), receipt());
    com.set(ref, donation);
    com.set(doc(db, `ledger/${ref.id}`), ledger({
      type: 'income', description: 'Doação anônima', amountCents: 5000,
      category: 'donations', source: 'donation', receiptName: 'comprovante.pdf',
    }));
    com.set(doc(db, `ledgerPrivate/${ref.id}`), { donorName: 'Doador Teste', showName: false, authorized: false });
    com.set(doc(db, `ledgerReceipts/${ref.id}`), receipt());
    await assertSucceeds(com.commit());
  });
});

describe('CA-16: nome na prestação pública', () => {
  test('quem não autorizou: a descrição tem de ser "Doação anônima"', async () => {
    const id = await seedMoney({ showName: false });
    await assertFails(confirmBatch(admin(), id, { description: 'Doação · Doador Teste' }).commit());
    await assertFails(confirmBatch(admin(), id, { showName: true, authorized: true }).commit());
    await assertFails(confirmBatch(admin(), id, { showName: true, authorized: false }).commit());
  });

  test('quem autorizou: "Doação · nome" ou anônima', async () => {
    const id = await seedMoney({ showName: true });
    await assertSucceeds(confirmBatch(admin(), id, {
      description: 'Doação · Doador Teste', showName: true,
    }).commit());
  });

  test('o nome real e o telefone não estão em nenhum documento público', async () => {
    const id = await seedConfirmed();
    const snap = await getDoc(doc(visitor(), `ledger/${id}`));
    assert_(snap.exists());
    const text = JSON.stringify(snap.data());
    assert_(!text.includes('Doador Teste'));
    assert_(!text.includes('16900000000'));
  });

  test('anonimizar muda a descrição e o nome divulgado juntos; divulgar quem não autorizou, não', async () => {
    const id = await seedConfirmed({ showName: true });
    const db = admin();
    const anon = writeBatch(db);
    anon.update(doc(db, `ledger/${id}`), { description: 'Doação anônima', updatedAt: serverTimestamp() });
    anon.update(doc(db, `ledgerPrivate/${id}`), { showName: false });
    await assertSucceeds(anon.commit());

    const nao = await seedConfirmedOther();
    const rev = writeBatch(db);
    rev.update(doc(db, `ledger/${nao}`), { description: 'Doação · Doador Teste', updatedAt: serverTimestamp() });
    rev.update(doc(db, `ledgerPrivate/${nao}`), { showName: true });
    await assertFails(rev.commit());
  });

  test('quem autorizou pode voltar a ser divulgado depois de anonimizado', async () => {
    const id = await seedConfirmed({ showName: true });
    const db = admin();
    const anon = writeBatch(db);
    anon.update(doc(db, `ledger/${id}`), { description: 'Doação anônima', updatedAt: serverTimestamp() });
    anon.update(doc(db, `ledgerPrivate/${id}`), { showName: false });
    await assertSucceeds(anon.commit());
    const reveal = writeBatch(db);
    reveal.update(doc(db, `ledger/${id}`), { description: 'Doação · Doador Teste', updatedAt: serverTimestamp() });
    reveal.update(doc(db, `ledgerPrivate/${id}`), { showName: true });
    await assertSucceeds(reveal.commit());
  });

  test('a equipe não altera a autorização nem o nome real do doador', async () => {
    const id = await seedConfirmed({ showName: false });
    const db = admin();
    await assertFails(updateDoc(doc(db, `ledgerPrivate/${id}`), { authorized: true }));
    await assertFails(updateDoc(doc(db, `ledgerPrivate/${id}`), { donorName: 'Outro Nome' }));
  });

  test('a descrição de receita de doação não muda sozinha', async () => {
    const id = await seedConfirmed({ showName: true });
    await assertFails(updateDoc(doc(admin(), `ledger/${id}`), {
      description: 'Qualquer texto', updatedAt: serverTimestamp(),
    }));
  });
});

async function seedConfirmedOther() {
  const id = 'don2';
  await env.withSecurityRulesDisabled(async (ctx) => {
    const db = ctx.firestore();
    await setDoc(doc(db, `donations/${id}`), {
      ...moneyDonation(), showName: false, status: 'confirmed',
      confirmedAt: Timestamp.now(), donatedAt: Timestamp.now(), createdAt: Timestamp.now(),
    });
    await setDoc(doc(db, `ledger/${id}`), ledger({
      type: 'income', description: 'Doação anônima', amountCents: 5000,
      category: 'donations', source: 'donation', receiptName: 'comprovante.pdf',
      createdAt: Timestamp.now(), updatedAt: Timestamp.now(),
    }));
    await setDoc(doc(db, `ledgerPrivate/${id}`), { donorName: 'Doador Teste', showName: false, authorized: false });
    await setDoc(doc(db, `ledgerReceipts/${id}`), receipt());
  });
  return id;
}

describe('CA-28: leitura pública', () => {
  test('visitante lê lançamento público e consulta com isPublic == true', async () => {
    await seedManual('e1', { isPublic: true });
    await seedManual('e2', { isPublic: false, description: 'Aluguel do espaço' });
    await assertSucceeds(getDoc(doc(visitor(), 'ledger/e1')));
    const snap = await assertSucceeds(
      getDocs(query(collection(visitor(), 'ledger'), where('isPublic', '==', true))),
    );
    assert_(snap.size === 1);
  });

  test('lançamento oculto e listagem sem filtro são negados ao visitante e ao logado', async () => {
    await seedManual('e2', { isPublic: false });
    await assertFails(getDoc(doc(visitor(), 'ledger/e2')));
    await assertFails(getDocs(collection(visitor(), 'ledger')));
    await assertFails(getDoc(doc(stranger(), 'ledger/e2')));
    await assertSucceeds(getDoc(doc(admin(), 'ledger/e2')));
    await assertSucceeds(getDocs(collection(admin(), 'ledger')));
  });

  test('comprovante: só de despesa pública para o visitante', async () => {
    await seedManual('desp', { isPublic: true });
    await seedManual('oculta', { isPublic: false });
    await seedManual('rec', { isPublic: true, type: 'income' });
    await assertSucceeds(getDoc(doc(visitor(), 'ledgerReceipts/desp')));
    await assertFails(getDoc(doc(visitor(), 'ledgerReceipts/oculta')));
    await assertFails(getDoc(doc(visitor(), 'ledgerReceipts/rec')));
    await assertFails(getDoc(doc(stranger(), 'ledgerReceipts/rec')));
    await assertSucceeds(getDoc(doc(admin(), 'ledgerReceipts/rec')));
    await assertSucceeds(getDoc(doc(admin(), 'ledgerReceipts/oculta')));
  });

  test('comprovante de receita de doação nunca é público', async () => {
    const id = await seedConfirmed();
    await assertFails(getDoc(doc(visitor(), `ledgerReceipts/${id}`)));
  });

  test('dados internos (ledgerPrivate) só para administrador', async () => {
    const id = await seedConfirmed();
    await assertFails(getDoc(doc(visitor(), `ledgerPrivate/${id}`)));
    await assertFails(getDoc(doc(stranger(), `ledgerPrivate/${id}`)));
    await assertSucceeds(getDoc(doc(admin(), `ledgerPrivate/${id}`)));
  });
});

describe('CA-29: administrador grava lançamentos', () => {
  test('cria despesa e receita manuais com comprovante', async () => {
    await assertSucceeds(createManual(admin(), 'm1'));
    await assertSucceeds(createManual(admin(), 'm2', { type: 'income', category: 'events', description: 'Bazar beneficente' }));
  });

  test('visitante e logado que não é administrador não gravam', async () => {
    await assertFails(createManual(visitor(), 'm1'));
    await assertFails(createManual(stranger(), 'm1'));
  });

  test('sem comprovante, ou com comprovante que não combina, é recusado', async () => {
    await assertFails(setDoc(doc(admin(), 'ledger/m1'), ledger()));
    await assertFails(createManual(admin(), 'm1', {}, receipt({ name: 'outro.pdf' })));
    await assertFails(createManual(admin(), 'm1', { receiptType: 'image/png' }));
  });

  test('campos inválidos são recusados', async () => {
    const bad = [
      { description: 'A' }, { description: 'd'.repeat(121) },
      { amountCents: 0 }, { amountCents: 100000001 }, { amountCents: 10.5 },
      { type: 'transfer' }, { category: 'xxx' }, { isPublic: 'sim' },
      { source: 'outro' }, { date: '2026-11-03' }, { extra: 1 },
      { createdAt: Timestamp.fromDate(new Date('2020-01-01')) },
    ];
    for (const [i, entry] of bad.entries()) {
      await assertFails(createManual(admin(), `bad${i}`, entry));
    }
  });

  test('aceita descrição de 120 caracteres e valor de R$ 1.000.000,00', async () => {
    await assertSucceeds(createManual(admin(), 'm1', {
      description: 'd'.repeat(120), amountCents: 100000000,
    }));
  });

  test('receita de doação não nasce sem doação confirmada', async () => {
    await assertFails(createManual(admin(), 'x', {
      type: 'income', category: 'donations', source: 'donation', description: 'Doação anônima',
    }));
  });
});

describe('CA-34 e CA-35: editar e excluir', () => {
  test('edita lançamento manual (todos os campos, menos origem e criação)', async () => {
    await seedManual('m1');
    const db = admin();
    const batch = writeBatch(db);
    batch.update(doc(db, 'ledger/m1'), {
      description: 'Ração do mês (corrigido)', amountCents: 9900, category: 'other',
      type: 'expense', isPublic: false, updatedAt: serverTimestamp(),
    });
    await assertSucceeds(batch.commit());
    await assertFails(updateDoc(doc(db, 'ledger/m1'), { source: 'donation', updatedAt: serverTimestamp() }));
    await assertFails(updateDoc(doc(db, 'ledger/m1'), { createdAt: serverTimestamp(), updatedAt: serverTimestamp() }));
  });

  test('troca o comprovante junto do nome do arquivo', async () => {
    await seedManual('m1');
    const db = admin();
    const batch = writeBatch(db);
    batch.update(doc(db, 'ledger/m1'), { receiptName: 'nova.png', receiptType: 'image/png', updatedAt: serverTimestamp() });
    batch.set(doc(db, 'ledgerReceipts/m1'), receipt({ name: 'nova.png', contentType: 'image/png' }));
    await assertSucceeds(batch.commit());
    const sem = writeBatch(db);
    sem.update(doc(db, 'ledger/m1'), { receiptName: 'outra.png', updatedAt: serverTimestamp() });
    await assertFails(sem.commit());
  });

  test('receita de doação: edita categoria, público e comprovante; não valor nem tipo', async () => {
    const id = await seedConfirmed();
    const db = admin();
    await assertSucceeds(updateDoc(doc(db, `ledger/${id}`), {
      category: 'other', isPublic: false, updatedAt: serverTimestamp(),
    }));
    await assertFails(updateDoc(doc(db, `ledger/${id}`), { amountCents: 1, updatedAt: serverTimestamp() }));
    await assertFails(updateDoc(doc(db, `ledger/${id}`), { type: 'expense', updatedAt: serverTimestamp() }));
  });

  test('exclui lançamento manual com o comprovante; visitante não', async () => {
    await seedManual('m1');
    await assertFails(deleteDoc(doc(visitor(), 'ledger/m1')));
    const db = admin();
    const sem = writeBatch(db);
    sem.delete(doc(db, 'ledger/m1'));
    await assertFails(sem.commit());
    const batch = writeBatch(db);
    batch.delete(doc(db, 'ledger/m1'));
    batch.delete(doc(db, 'ledgerReceipts/m1'));
    await assertSucceeds(batch.commit());
  });
});

function assert_(cond) {
  if (!cond) throw new Error('afirmação falhou');
}
