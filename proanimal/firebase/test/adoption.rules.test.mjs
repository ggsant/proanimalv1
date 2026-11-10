// Testes das regras dos pedidos de adoção (ADR 0009). Cobrem CA-17, CA-20,
// CA-21 e CA-24 da demanda 003. Dados 100% fictícios (@exemplo.test).
import { before, after, beforeEach, describe, test } from 'node:test';
import { readFileSync } from 'node:fs';
import {
  initializeTestEnvironment,
  assertFails,
  assertSucceeds,
} from '@firebase/rules-unit-testing';
import {
  collection, deleteDoc, doc, getDoc, getDocs, increment, serverTimestamp,
  setDoc, updateDoc, writeBatch,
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

const EMAIL = 'ana@exemplo.test';

beforeEach(async () => {
  await env.clearFirestore();
  await env.withSecurityRulesDisabled(async (ctx) => {
    const db = ctx.firestore();
    await setDoc(doc(db, 'admins/admin1'), { nome: 'conta de teste' });
    for (const id of ['A1', 'A2', 'A3', 'A4']) {
      await setDoc(doc(db, `animals/${id}`), {
        name: `Animal ${id}`, status: 'published', availability: 'available',
      });
    }
    await setDoc(doc(db, 'animals/EVAL'), { name: 'Em avaliação', status: 'published', availability: 'underEvaluation' });
    await setDoc(doc(db, 'animals/RES'), { name: 'Reservado', status: 'published', availability: 'reserved' });
    await setDoc(doc(db, 'animals/RAS'), { name: 'Rascunho', status: 'draft', availability: 'available' });
  });
});

/** Quantos pedidos o e-mail já tem (lido sem regras, como o app não consegue). */
async function currentCount(email) {
  let count = 0;
  await env.withSecurityRulesDisabled(async (ctx) => {
    const snap = await getDoc(doc(ctx.firestore(), `applicants/${email}`));
    count = snap.exists() ? snap.data().count : 0;
  });
  return count;
}

const baseRequest = (animalId, email, extra = {}) => ({
  animalId, name: 'Ana Teste', phone: '16900000000', email,
  message: 'Quero muito um companheiro.', status: 'new',
  createdAt: serverTimestamp(), ...extra,
});

/**
 * Envia como o app: um lote com o pedido e o contador. O visitante não pode
 * ler o contador, então ele usa increment(1) em vez de calcular o próximo valor.
 */
async function send(db, animalId, email = EMAIL, { request = {}, counter = {} } = {}) {
  const id = `${animalId}_${email}`;
  const batch = writeBatch(db);
  batch.set(doc(db, `adoptionRequests/${id}`), baseRequest(animalId, email, request));
  batch.set(
    doc(db, `applicants/${email}`),
    { count: increment(1), lastRequestId: id, ...counter },
    { merge: true },
  );
  return batch.commit();
}

describe('visitante cria pedidos', () => {
  test('pedido válido para animal publicado e disponível é aceito (CA-17)', async () => {
    await assertSucceeds(send(visitor(), 'A1'));
  });

  test('pessoa autenticada que não é administradora também envia', async () => {
    await assertSucceeds(send(stranger(), 'A1'));
  });

  test('mesmo e-mail pedindo o mesmo animal de novo é recusado (CA-20)', async () => {
    await assertSucceeds(send(visitor(), 'A1'));
    await assertFails(send(visitor(), 'A1'));
  });

  test('três animais diferentes passam e o quarto é recusado (CA-21)', async () => {
    for (const id of ['A1', 'A2', 'A3']) await assertSucceeds(send(visitor(), id));
    await assertFails(send(visitor(), 'A4'));
  });

  test('o quarto pedido para um animal já pedido continua recusado (CA-21)', async () => {
    for (const id of ['A1', 'A2', 'A3']) await assertSucceeds(send(visitor(), id));
    await assertFails(send(visitor(), 'A1'));
  });

  test('outro e-mail não é afetado pelo limite', async () => {
    for (const id of ['A1', 'A2', 'A3']) await assertSucceeds(send(visitor(), id));
    await assertSucceeds(send(visitor(), 'A4', 'bia@exemplo.test'));
  });

  test('animal em avaliação, reservado, rascunho ou inexistente não recebe pedido', async () => {
    await assertFails(send(visitor(), 'EVAL'));
    await assertFails(send(visitor(), 'RES'));
    await assertFails(send(visitor(), 'RAS'));
    await assertFails(send(visitor(), 'NAO_EXISTE'));
  });

  test('pedido sem o contador no mesmo lote é recusado', async () => {
    await assertFails(
      setDoc(doc(visitor(), `adoptionRequests/A1_${EMAIL}`), baseRequest('A1', EMAIL)),
    );
  });

  test('contador sem pedido no mesmo lote é recusado', async () => {
    await assertFails(
      setDoc(doc(visitor(), `applicants/${EMAIL}`), { count: 1, lastRequestId: `A1_${EMAIL}` }),
    );
  });

  test('contador que pula número ou passa de 3 é recusado', async () => {
    await assertFails(send(visitor(), 'A1', EMAIL, { counter: { count: 2 } }));
    for (const id of ['A1', 'A2', 'A3']) await assertSucceeds(send(visitor(), id));
    await assertFails(send(visitor(), 'A4', EMAIL, { counter: { count: 4 } }));
  });

  test('contador de outro e-mail no lote é recusado', async () => {
    const db = visitor();
    const id = `A1_${EMAIL}`;
    const batch = writeBatch(db);
    batch.set(doc(db, `adoptionRequests/${id}`), baseRequest('A1', EMAIL));
    batch.set(doc(db, 'applicants/outra@exemplo.test'), { count: 1, lastRequestId: id });
    await assertFails(batch.commit());
  });
});

describe('e-mails de formatos comuns', () => {
  // Montados por partes para não parecerem endereços reais no repositório.
  const provedor = ['gm', 'ail.com'].join('');
  const comuns = [
    ['maria.silva', provedor].join('@'),
    ['maria.silva+adocao', provedor].join('@'),
    ['joao_pedro-99', 'uol.com.br'].join('@'),
    ['a', 'b.co'].join('@'),
    ['nome.comprido.com.varios.pontos.e.numeros.12345', 'universidade.edu.br'].join('@'),
  ];
  for (const email of comuns) {
    test(`aceita o pedido de ${email.replace(/^(.).*@/, '$1…@')}`, async () => {
      await assertSucceeds(send(visitor(), 'A1', email));
      await assertSucceeds(send(visitor(), 'A2', email));
    });
  }
});

describe('validação dos campos', () => {
  const bad = async (request, animal = 'A1', email = EMAIL) =>
    assertFails(send(visitor(), animal, email, { request }));

  test('campos extras, faltando ou com status/data errados', async () => {
    await bad({ extra: 'x' });
    await bad({ status: 'closed' });
    await bad({ createdAt: new Date('2020-01-01') });
    await env.withSecurityRulesDisabled(async () => {});
    const db = visitor();
    const id = `A1_${EMAIL}`;
    const { message, ...semMensagem } = baseRequest('A1', EMAIL);
    const batch = writeBatch(db);
    batch.set(doc(db, `adoptionRequests/${id}`), semMensagem);
    batch.set(doc(db, `applicants/${EMAIL}`), { count: 1, lastRequestId: id });
    await assertFails(batch.commit());
  });

  test('nome, telefone e mensagem fora dos limites', async () => {
    await bad({ name: 'A' });
    await bad({ name: 'x'.repeat(121) });
    await bad({ phone: '123456789' });
    await bad({ phone: '(16) 90000-0000' });
    await bad({ phone: '1690000000012' });
    await bad({ message: '' });
    await bad({ message: 'x'.repeat(1001) });
  });

  test('e-mail em maiúsculas, com espaço ou mal formado', async () => {
    await assertFails(send(visitor(), 'A1', `${'ANA'}@exemplo.test`));
    await assertFails(send(visitor(), 'A1', ' ana@exemplo.test'));
    await assertFails(send(visitor(), 'A1', 'sem-arroba'));
    await assertFails(send(visitor(), 'A1', 'a@b'));
  });

  test('identificador diferente de animal_email é recusado', async () => {
    const db = visitor();
    const batch = writeBatch(db);
    batch.set(doc(db, 'adoptionRequests/qualquer'), baseRequest('A1', EMAIL));
    batch.set(doc(db, `applicants/${EMAIL}`), { count: 1, lastRequestId: 'qualquer' });
    await assertFails(batch.commit());
  });

  test('limites exatos são aceitos', async () => {
    await assertSucceeds(send(visitor(), 'A1', EMAIL, {
      request: { name: 'x'.repeat(120), message: 'm'.repeat(1000), phone: '1690000000' },
    }));
  });
});

describe('leitura, andamento e exclusão', () => {
  beforeEach(async () => {
    await assertSucceeds(send(visitor(), 'A1'));
  });

  test('visitante e pessoa autenticada não leem pedidos nem contadores (CA-24)', async () => {
    for (const db of [visitor(), stranger()]) {
      await assertFails(getDoc(doc(db, `adoptionRequests/A1_${EMAIL}`)));
      await assertFails(getDocs(collection(db, 'adoptionRequests')));
      await assertFails(getDoc(doc(db, `applicants/${EMAIL}`)));
    }
  });

  test('visitante não altera nem apaga pedidos e contadores', async () => {
    const ref = doc(visitor(), `adoptionRequests/A1_${EMAIL}`);
    await assertFails(updateDoc(ref, { status: 'closed' }));
    await assertFails(deleteDoc(ref));
    await assertFails(updateDoc(doc(visitor(), `applicants/${EMAIL}`), { count: 0 }));
    await assertFails(deleteDoc(doc(visitor(), `applicants/${EMAIL}`)));
  });

  test('administrador lê a lista e cada pedido', async () => {
    await assertSucceeds(getDocs(collection(admin(), 'adoptionRequests')));
    await assertSucceeds(getDoc(doc(admin(), `adoptionRequests/A1_${EMAIL}`)));
  });

  test('administrador muda o andamento, mas só ele', async () => {
    const ref = doc(admin(), `adoptionRequests/A1_${EMAIL}`);
    await assertSucceeds(updateDoc(ref, { status: 'contacted' }));
    await assertSucceeds(updateDoc(ref, { status: 'closed' }));
    await assertSucceeds(updateDoc(ref, { status: 'new' }));
    await assertFails(updateDoc(ref, { status: 'adotado' }));
    await assertFails(updateDoc(ref, { name: 'Outra Pessoa' }));
    await assertFails(updateDoc(ref, { status: 'closed', email: 'x@exemplo.test' }));
  });

  test('administrador apaga o pedido e isso não devolve a vaga (CA-24)', async () => {
    await assertSucceeds(deleteDoc(doc(admin(), `adoptionRequests/A1_${EMAIL}`)));
    expectCount(await currentCount(EMAIL), 1);
    for (const id of ['A2', 'A3']) await assertSucceeds(send(visitor(), id));
    await assertFails(send(visitor(), 'A4'));
  });

  test('administrador não escreve no contador pelo app', async () => {
    await assertFails(updateDoc(doc(admin(), `applicants/${EMAIL}`), { count: 0 }));
    await assertFails(deleteDoc(doc(admin(), `applicants/${EMAIL}`)));
  });
});

function expectCount(actual, expected) {
  if (actual !== expected) throw new Error(`contador esperado ${expected}, veio ${actual}`);
}
