// Testes das regras do Firestore (emulador). Cobrem CA-08, CA-09, CA-10, CA-24,
// CA-26 e CA-30 da demanda 002. Usam o projeto de demonstração "demo-proanimal".
import { before, after, beforeEach, describe, test } from 'node:test';
import { readFileSync } from 'node:fs';
import {
  initializeTestEnvironment,
  assertFails,
  assertSucceeds,
} from '@firebase/rules-unit-testing';
import {
  Bytes, collection, deleteDoc, doc, getDoc, getDocs, query, serverTimestamp,
  setDoc, Timestamp, updateDoc, where,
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

const photo = (n = 1000) => Bytes.fromUint8Array(new Uint8Array(n));

/** Animal completo (publicável). */
const complete = (extra = {}) => ({
  name: 'Thor', species: 'dog', sex: 'male', size: 'large', ageGroup: 'adult',
  ageYears: 4, breed: 'SRD', description: 'Encontrado na rodoviária.',
  care: 'Passeios diários.', publicLocation: 'São Carlos',
  availability: 'available', photo: photo(), photoName: 'thor.jpg',
  ...extra,
});

const draft = (extra = {}) => ({
  ...complete(), status: 'draft', publishedAt: null, updatedAt: serverTimestamp(), ...extra,
});
const published = (extra = {}) => ({
  ...complete(), status: 'published', publishedAt: serverTimestamp(),
  updatedAt: serverTimestamp(), ...extra,
});

const REQUIRED = [
  'species', 'sex', 'size', 'ageGroup', 'ageYears', 'breed', 'description',
  'care', 'publicLocation', 'availability', 'photo', 'photoName',
];

const admin = () => env.authenticatedContext('admin1').firestore();
const stranger = () => env.authenticatedContext('stranger1').firestore();
const visitor = () => env.unauthenticatedContext().firestore();

beforeEach(async () => {
  await env.clearFirestore();
  await env.withSecurityRulesDisabled(async (ctx) => {
    const db = ctx.firestore();
    await setDoc(doc(db, 'admins/admin1'), { nome: 'conta de teste' });
    await setDoc(doc(db, 'animals/pub1'), {
      ...complete(), status: 'published',
      publishedAt: Timestamp.now(), updatedAt: Timestamp.now(),
    });
    await setDoc(doc(db, 'animals/draft1'), {
      name: 'Rascunho', status: 'draft', publishedAt: null, updatedAt: Timestamp.now(),
    });
    await setDoc(doc(db, 'animals/pub1/private/notes'), {
      internalNotes: 'contato do resgatante', updatedAt: Timestamp.now(),
    });
  });
});

describe('visitante (sem login) — CA-08, CA-09, CA-26, CA-30', () => {
  test('lê um animal publicado', async () => {
    await assertSucceeds(getDoc(doc(visitor(), 'animals/pub1')));
  });

  test('não lê rascunho', async () => {
    await assertFails(getDoc(doc(visitor(), 'animals/draft1')));
  });

  test('consulta com filtro status == published funciona e só traz publicados', async () => {
    const snap = await assertSucceeds(
      getDocs(query(collection(visitor(), 'animals'), where('status', '==', 'published'))),
    );
    if (snap.docs.length !== 1 || snap.docs[0].id !== 'pub1') {
      throw new Error('deveria trazer só pub1, trouxe ' + snap.docs.map((d) => d.id));
    }
  });

  test('consulta sem filtro é negada', async () => {
    await assertFails(getDocs(collection(visitor(), 'animals')));
  });

  test('consulta de rascunhos é negada', async () => {
    await assertFails(
      getDocs(query(collection(visitor(), 'animals'), where('status', '==', 'draft'))),
    );
  });

  test('não lê observações internas (nem de animal publicado)', async () => {
    await assertFails(getDoc(doc(visitor(), 'animals/pub1/private/notes')));
    await assertFails(getDocs(collection(visitor(), 'animals/pub1/private')));
  });

  test('o documento público não carrega observações internas', async () => {
    const snap = await getDoc(doc(visitor(), 'animals/pub1'));
    if ('internalNotes' in snap.data()) throw new Error('vazou internalNotes');
  });

  test('não lê a lista de administradores', async () => {
    await assertFails(getDoc(doc(visitor(), 'admins/admin1')));
    await assertFails(getDocs(collection(visitor(), 'admins')));
  });

  test('não grava nada', async () => {
    await assertFails(setDoc(doc(visitor(), 'animals/novo'), draft()));
    await assertFails(updateDoc(doc(visitor(), 'animals/pub1'), { name: 'X' }));
    await assertFails(deleteDoc(doc(visitor(), 'animals/pub1')));
    await assertFails(
      setDoc(doc(visitor(), 'animals/pub1/private/notes'), {
        internalNotes: 'x', updatedAt: serverTimestamp(),
      }),
    );
    await assertFails(setDoc(doc(visitor(), 'admins/eu'), { x: 1 }));
  });

  test('coleções desconhecidas são negadas', async () => {
    await assertFails(getDoc(doc(visitor(), 'outra/x')));
  });
});

describe('conta autenticada que NÃO é administradora — CA-10', () => {
  test('não lê rascunho nem observações internas', async () => {
    await assertFails(getDoc(doc(stranger(), 'animals/draft1')));
    await assertFails(getDoc(doc(stranger(), 'animals/pub1/private/notes')));
  });

  test('lê publicados, como qualquer visitante', async () => {
    await assertSucceeds(getDoc(doc(stranger(), 'animals/pub1')));
  });

  test('não grava', async () => {
    await assertFails(setDoc(doc(stranger(), 'animals/novo'), draft()));
    await assertFails(updateDoc(doc(stranger(), 'animals/pub1'), { name: 'X' }));
    await assertFails(setDoc(doc(stranger(), 'admins/stranger1'), { x: 1 }));
  });

  test('só lê o próprio documento em admins (e ele não existe)', async () => {
    const own = await assertSucceeds(getDoc(doc(stranger(), 'admins/stranger1')));
    if (own.exists()) throw new Error('não deveria existir');
    await assertFails(getDoc(doc(stranger(), 'admins/admin1')));
  });
});

describe('administrador', () => {
  test('lê rascunhos, publicados e observações internas', async () => {
    await assertSucceeds(getDoc(doc(admin(), 'animals/draft1')));
    await assertSucceeds(getDoc(doc(admin(), 'animals/pub1/private/notes')));
    const snap = await assertSucceeds(getDocs(collection(admin(), 'animals')));
    if (snap.docs.length !== 2) throw new Error('deveria ler os 2 animais');
  });

  test('lê o próprio documento em admins, mas não o de outros', async () => {
    const own = await assertSucceeds(getDoc(doc(admin(), 'admins/admin1')));
    if (!own.exists()) throw new Error('deveria existir');
    await assertFails(getDoc(doc(admin(), 'admins/stranger1')));
    await assertFails(getDocs(collection(admin(), 'admins')));
  });

  test('cria rascunho só com o nome', async () => {
    await assertSucceeds(
      setDoc(doc(admin(), 'animals/a1'), {
        name: 'Mel', status: 'draft', publishedAt: null, updatedAt: serverTimestamp(),
      }),
    );
  });

  test('cria rascunho sem nome: negado', async () => {
    await assertFails(
      setDoc(doc(admin(), 'animals/a1'), {
        name: '', status: 'draft', publishedAt: null, updatedAt: serverTimestamp(),
      }),
    );
  });

  test('cria animal já publicado com tudo preenchido', async () => {
    await assertSucceeds(setDoc(doc(admin(), 'animals/a1'), published()));
  });

  for (const field of REQUIRED) {
    test(`publicar sem "${field}" é negado — CA-24`, async () => {
      const data = published();
      delete data[field];
      await assertFails(setDoc(doc(admin(), 'animals/a1'), data));
    });
  }

  test('publicar com campo de texto vazio é negado', async () => {
    await assertFails(setDoc(doc(admin(), 'animals/a1'), published({ care: '' })));
  });

  test('foto acima do limite de 900 KB é negada', async () => {
    await assertFails(
      setDoc(doc(admin(), 'animals/a1'), published({ photo: photo(900001) })),
    );
    await assertSucceeds(
      setDoc(doc(admin(), 'animals/a2'), published({ photo: photo(900000) })),
    );
  });

  test('publishedAt tem que ser o horário do servidor', async () => {
    await assertFails(
      setDoc(doc(admin(), 'animals/a1'), published({ publishedAt: Timestamp.now() })),
    );
  });

  test('rascunho não pode ter publishedAt', async () => {
    await assertFails(
      setDoc(doc(admin(), 'animals/a1'), draft({ publishedAt: serverTimestamp() })),
    );
  });

  test('rascunho completo → publicado', async () => {
    await assertSucceeds(setDoc(doc(admin(), 'animals/a1'), draft()));
    await assertSucceeds(setDoc(doc(admin(), 'animals/a1'), published()));
  });

  test('rascunho incompleto não vira publicado', async () => {
    const incomplete = { name: 'Rascunho', status: 'published', publishedAt: serverTimestamp(), updatedAt: serverTimestamp() };
    await assertFails(setDoc(doc(admin(), 'animals/draft1'), incomplete));
  });

  test('editar publicado mantém publishedAt (sem republicar) — CA-23', async () => {
    const ref = doc(admin(), 'animals/pub1');
    const before = (await getDoc(ref)).data().publishedAt;
    await assertSucceeds(
      setDoc(ref, { ...complete({ name: 'Thor Jr.' }), status: 'published', publishedAt: before, updatedAt: serverTimestamp() }),
    );
  });

  test('editar publicado não pode mudar publishedAt', async () => {
    await assertFails(
      setDoc(doc(admin(), 'animals/pub1'), published()),
    );
    await assertFails(
      setDoc(doc(admin(), 'animals/pub1'), {
        ...complete(), status: 'published', publishedAt: Timestamp.fromMillis(1000),
        updatedAt: serverTimestamp(),
      }),
    );
  });

  test('editar publicado apagando campo obrigatório é negado — CA-24', async () => {
    const ref = doc(admin(), 'animals/pub1');
    const before = (await getDoc(ref)).data().publishedAt;
    await assertFails(
      setDoc(ref, { ...complete({ description: '' }), status: 'published', publishedAt: before, updatedAt: serverTimestamp() }),
    );
  });

  test('retirar publicação: publicado → rascunho com publishedAt vazio', async () => {
    const ref = doc(admin(), 'animals/pub1');
    await assertSucceeds(setDoc(ref, draft()));
  });

  test('republicar recebe um novo publishedAt do servidor', async () => {
    const ref = doc(admin(), 'animals/pub1');
    await assertSucceeds(setDoc(ref, draft()));
    await assertSucceeds(setDoc(ref, published()));
  });

  test('status inválido e campos desconhecidos são negados', async () => {
    await assertFails(setDoc(doc(admin(), 'animals/a1'), draft({ status: 'arquivado' })));
    await assertFails(setDoc(doc(admin(), 'animals/a1'), draft({ qualquerCoisa: 1 })));
  });

  test('observações internas nunca ficam no documento público', async () => {
    await assertFails(
      setDoc(doc(admin(), 'animals/a1'), draft({ internalNotes: 'segredo' })),
    );
  });

  test('opções fora da lista são negadas', async () => {
    await assertFails(setDoc(doc(admin(), 'animals/a1'), draft({ species: 'passaro' })));
    await assertFails(setDoc(doc(admin(), 'animals/a1'), draft({ availability: 'vendido' })));
    await assertFails(setDoc(doc(admin(), 'animals/a1'), draft({ ageYears: -1 })));
  });

  test('não exclui animais', async () => {
    await assertFails(deleteDoc(doc(admin(), 'animals/draft1')));
  });

  test('grava e lê observações internas', async () => {
    const ref = doc(admin(), 'animals/draft1/private/notes');
    await assertSucceeds(setDoc(ref, { internalNotes: 'cuidar do desmame', updatedAt: serverTimestamp() }));
    await assertSucceeds(getDoc(ref));
  });

  test('observações internas só no documento "notes" e só com os campos esperados', async () => {
    await assertFails(
      setDoc(doc(admin(), 'animals/draft1/private/outro'), { internalNotes: 'x', updatedAt: serverTimestamp() }),
    );
    await assertFails(
      setDoc(doc(admin(), 'animals/draft1/private/notes'), { internalNotes: 'x', extra: 1, updatedAt: serverTimestamp() }),
    );
  });

  test('não grava na lista de administradores', async () => {
    await assertFails(setDoc(doc(admin(), 'admins/outra-conta'), { x: 1 }));
  });
});
