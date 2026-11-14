// Testes das regras das doações (ADR 0011). Cobrem CA-10, CA-25 e CA-26 da
// demanda 004. Dados 100% fictícios.
import { before, after, beforeEach, describe, test } from 'node:test';
import { readFileSync } from 'node:fs';
import {
  initializeTestEnvironment,
  assertFails,
  assertSucceeds,
} from '@firebase/rules-unit-testing';
import {
  addDoc, collection, deleteDoc, doc, getDoc, getDocs, serverTimestamp,
  setDoc, Timestamp, updateDoc, deleteField, writeBatch, Bytes,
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

const money = (extra = {}) => ({
  type: 'money', donorName: 'Doador Teste', phone: '16900000000',
  showName: false, status: 'pending', method: 'Pix', amountCents: 5000,
  receiptName: 'comprovante.pdf',
  donatedAt: serverTimestamp(), createdAt: serverTimestamp(),
  origin: 'public', ...extra,
});

const materials = (extra = {}) => ({
  type: 'materials', donorName: 'Doador Teste', phone: '16900000000',
  showName: true, status: 'pending', method: 'Entrega no abrigo',
  itemName: 'Ração para filhotes', quantity: '10 kg',
  donatedAt: serverTimestamp(), createdAt: serverTimestamp(),
  origin: 'public', ...extra,
});

const receipt = (extra = {}) => ({
  bytes: Bytes.fromUint8Array(new Uint8Array([1, 2, 3])),
  contentType: 'application/pdf', name: 'comprovante.pdf', ...extra,
});

/**
 * Grava a doação financeira com o comprovante no mesmo lote (ADR 0012), como
 * o app. `col` é a coleção `donations`.
 */
async function addMoney(col, data, receiptData = receipt()) {
  const db = col.firestore;
  const ref = doc(col);
  const batch = writeBatch(db);
  batch.set(doc(db, `donationReceipts/${ref.id}`), receiptData);
  batch.set(ref, data);
  await batch.commit();
  return ref;
}

/** Cria uma doação sem passar pelas regras e devolve o id. */
async function seedDonation(data = {}) {
  let id;
  await env.withSecurityRulesDisabled(async (ctx) => {
    const ref = await addDoc(collection(ctx.firestore(), 'donations'), {
      ...materials(), donatedAt: Timestamp.now(), createdAt: Timestamp.now(), ...data,
    });
    id = ref.id;
  });
  return id;
}

describe('CA-10: aviso público de doação', () => {
  test('visitante cria aviso de dinheiro válido', async () => {
    await assertSucceeds(addMoney(collection(visitor(), 'donations'), money()));
  });

  test('visitante cria aviso de materiais válido', async () => {
    await assertSucceeds(addDoc(collection(visitor(), 'donations'), materials()));
  });

  test('usuário logado que não é administrador também cria o aviso', async () => {
    await assertSucceeds(addMoney(collection(stranger(), 'donations'), money()));
  });

  test('recusa situação diferente de pendente', async () => {
    for (const status of ['confirmed', 'notReceived']) {
      await assertFails(addMoney(collection(visitor(), 'donations'), money({ status })));
    }
  });

  test('recusa origem manual, confirmedAt e campo extra', async () => {
    const col = collection(visitor(), 'donations');
    await assertFails(addMoney(col, money({ origin: 'manual' })));
    await assertFails(addMoney(col, money({ confirmedAt: serverTimestamp() })));
    await assertFails(addMoney(col, money({ extra: 'x' })));
  });

  test('recusa itens de materiais num aviso de dinheiro e vice-versa', async () => {
    const col = collection(visitor(), 'donations');
    await assertFails(addMoney(col, money({ itemName: 'Ração' })));
    await assertFails(addDoc(col, materials({ amountCents: 5000 })));
  });

  test('recusa valor, nome, telefone, forma e textos inválidos', async () => {
    const col = collection(visitor(), 'donations');
    await assertFails(addMoney(col, money({ amountCents: 0 })));
    await assertFails(addMoney(col, money({ amountCents: 99 })));
    await assertFails(addMoney(col, money({ amountCents: 10000001 })));
    await assertFails(addMoney(col, money({ amountCents: 50.5 })));
    await assertFails(addMoney(col, money({ donorName: 'A' })));
    await assertFails(addMoney(col, money({ donorName: 'a'.repeat(121) })));
    await assertFails(addMoney(col, money({ phone: '123456789' })));
    await assertFails(addMoney(col, money({ phone: '' })));
    await assertFails(addMoney(col, money({ phone: '(16) 90000-0000' })));
    await assertFails(addMoney(col, money({ method: '' })));
    await assertFails(addMoney(col, money({ showName: 'sim' })));
    await assertFails(addMoney(col, money({ message: 'm'.repeat(501) })));
    await assertFails(addDoc(col, materials({ quantity: '' })));
    await assertFails(addDoc(col, materials({ quantity: 'q'.repeat(201) })));
    await assertFails(addDoc(col, materials({ itemName: '' })));
    await assertFails(addDoc(col, { ...money(), type: 'outro' }));
  });

  test('aceita quantidade com exatamente 200 caracteres', async () => {
    await assertSucceeds(
      addDoc(collection(visitor(), 'donations'), materials({ quantity: 'q'.repeat(200) })),
    );
  });

  test('recusa datas que não são as do servidor', async () => {
    const col = collection(visitor(), 'donations');
    await assertFails(addMoney(col, money({ createdAt: Timestamp.fromDate(new Date('2020-01-01')) })));
    await assertFails(addMoney(col, money({ donatedAt: Timestamp.fromDate(new Date('2020-01-01')) })));
  });

  test('visitante não lê, não altera e não exclui doações', async () => {
    const id = await seedDonation();
    await assertFails(getDoc(doc(visitor(), `donations/${id}`)));
    await assertFails(getDocs(collection(visitor(), 'donations')));
    await assertFails(updateDoc(doc(visitor(), `donations/${id}`), { status: 'confirmed' }));
    await assertFails(deleteDoc(doc(visitor(), `donations/${id}`)));
  });
});

describe('CA-26: administrador', () => {
  test('lê, e logado que não é administrador não lê', async () => {
    const id = await seedDonation();
    await assertSucceeds(getDoc(doc(admin(), `donations/${id}`)));
    await assertSucceeds(getDocs(collection(admin(), 'donations')));
    await assertFails(getDoc(doc(stranger(), `donations/${id}`)));
    await assertFails(updateDoc(doc(stranger(), `donations/${id}`), { status: 'confirmed' }));
    await assertFails(deleteDoc(doc(stranger(), `donations/${id}`)));
  });

  test('confirma, marca como não recebida e corrige a situação', async () => {
    const id = await seedDonation();
    const ref = doc(admin(), `donations/${id}`);
    await assertSucceeds(updateDoc(ref, { status: 'confirmed', confirmedAt: serverTimestamp() }));
    await assertSucceeds(updateDoc(ref, { status: 'notReceived', confirmedAt: deleteField() }));
    await assertSucceeds(updateDoc(ref, { status: 'confirmed', confirmedAt: serverTimestamp() }));
    await assertSucceeds(updateDoc(ref, { status: 'pending', confirmedAt: deleteField() }));
  });

  test('confirmar exige confirmedAt do servidor; outras situações não o levam', async () => {
    const id = await seedDonation();
    const ref = doc(admin(), `donations/${id}`);
    await assertFails(updateDoc(ref, { status: 'confirmed' }));
    await assertFails(updateDoc(ref, { status: 'confirmed', confirmedAt: Timestamp.now() }));
    await assertFails(updateDoc(ref, { status: 'notReceived', confirmedAt: serverTimestamp() }));
    await assertFails(updateDoc(ref, { status: 'invalida' }));
  });

  test('só a situação muda: valor, nome e outros campos não', async () => {
    const id = await seedDonation({ ...money(), donatedAt: Timestamp.now(), createdAt: Timestamp.now() });
    const ref = doc(admin(), `donations/${id}`);
    await assertFails(updateDoc(ref, { status: 'notReceived', amountCents: 999999 }));
    await assertFails(updateDoc(ref, { status: 'notReceived', donorName: 'Outro Nome' }));
  });

  test('registra doação manual (situação à escolha, data informada) e exclui', async () => {
    const col = collection(admin(), 'donations');
    await assertSucceeds(addMoney(col, money({
      origin: 'manual', status: 'pending',
      donatedAt: Timestamp.fromDate(new Date('2026-11-01')), phone: '',
    })));
    await assertSucceeds(addDoc(col, materials({
      origin: 'manual', status: 'pending', donatedAt: Timestamp.now(),
    })));
    await assertSucceeds(addMoney(col, money({ origin: 'manual', status: 'notReceived' })));
    const snap = await getDocs(col);
    await assertSucceeds(deleteDoc(doc(admin(), `donations/${snap.docs[0].id}`)));
  });

  test('registro manual confirmado exige confirmedAt do servidor', async () => {
    const col = collection(admin(), 'donations');
    await assertFails(addMoney(col, money({ origin: 'manual', status: 'confirmed' })));
    await assertFails(addMoney(col, money({
      origin: 'manual', status: 'pending', confirmedAt: serverTimestamp(),
    })));
  });

  test('telefone vazio só vale no registro manual', async () => {
    await assertFails(addMoney(collection(admin(), 'donations'), money({ phone: '' })));
    await assertSucceeds(addMoney(collection(admin(), 'donations'), money({ origin: 'manual', phone: '' })));
  });
});

describe('CA-25: itens necessários e listas', () => {
  const need = (extra = {}) => ({
    name: 'Ração para cães adultos', status: 'urgent', featured: true,
    createdAt: serverTimestamp(), ...extra,
  });

  test('visitante lê itens e listas, mas não grava', async () => {
    await env.withSecurityRulesDisabled(async (ctx) => {
      await setDoc(doc(ctx.firestore(), 'donationNeeds/n1'), {
        name: 'Areia sanitária', status: 'low', featured: true, createdAt: Timestamp.now(),
      });
      await setDoc(doc(ctx.firestore(), 'donationOptions/main'), {
        paymentMethods: ['Pix'], deliveryOptions: ['Entrega no abrigo'],
      });
    });
    await assertSucceeds(getDocs(collection(visitor(), 'donationNeeds')));
    await assertSucceeds(getDoc(doc(visitor(), 'donationOptions/main')));
    await assertFails(addDoc(collection(visitor(), 'donationNeeds'), need()));
    await assertFails(updateDoc(doc(visitor(), 'donationNeeds/n1'), { status: 'inStock' }));
    await assertFails(deleteDoc(doc(visitor(), 'donationNeeds/n1')));
    await assertFails(setDoc(doc(visitor(), 'donationOptions/main'), {
      paymentMethods: ['Pix'], deliveryOptions: ['x'],
    }));
    await assertFails(addDoc(collection(stranger(), 'donationNeeds'), need()));
  });

  test('administrador adiciona, edita e remove itens', async () => {
    const ref = await assertSucceeds(addDoc(collection(admin(), 'donationNeeds'), need()));
    await assertSucceeds(updateDoc(doc(admin(), `donationNeeds/${ref.id}`), { status: 'inStock', featured: false }));
    await assertFails(updateDoc(doc(admin(), `donationNeeds/${ref.id}`), { name: 'Outro' }));
    await assertFails(updateDoc(doc(admin(), `donationNeeds/${ref.id}`), { status: 'xxx' }));
    await assertSucceeds(deleteDoc(doc(admin(), `donationNeeds/${ref.id}`)));
  });

  test('item com nome vazio, longo ou situação inválida é recusado', async () => {
    const col = collection(admin(), 'donationNeeds');
    await assertFails(addDoc(col, need({ name: '' })));
    await assertFails(addDoc(col, need({ name: 'n'.repeat(101) })));
    await assertFails(addDoc(col, need({ status: 'xxx' })));
    await assertFails(addDoc(col, need({ featured: 'sim' })));
    await assertFails(addDoc(col, need({ extra: 1 })));
  });

  test('administrador grava as listas (1 a 20 itens), só no documento main', async () => {
    const main = doc(admin(), 'donationOptions/main');
    await assertSucceeds(setDoc(main, { paymentMethods: ['Pix', 'Boleto'], deliveryOptions: ['Entrega no abrigo'] }));
    await assertFails(setDoc(main, { paymentMethods: [], deliveryOptions: ['x'] }));
    await assertFails(setDoc(main, { paymentMethods: ['Pix'], deliveryOptions: Array(21).fill('x') }));
    await assertFails(setDoc(doc(admin(), 'donationOptions/outro'), { paymentMethods: ['Pix'], deliveryOptions: ['x'] }));
  });
});
