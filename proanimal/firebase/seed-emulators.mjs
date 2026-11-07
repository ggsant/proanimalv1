// Cria, nos emuladores locais, uma conta de administrador de TESTE e a coloca
// na lista de administradores (admins/{uid}). Só para desenvolvimento: dados
// fictícios, nenhuma credencial real.
const AUTH = 'http://localhost:9099';
const FIRESTORE = 'http://localhost:8080';
const PROJECT = 'demo-proanimal';

export const TEST_ADMIN = { email: 'ana@exemplo.test', password: 'senha-de-teste-123' };

async function json(response) {
  const body = await response.json();
  if (!response.ok) throw new Error(JSON.stringify(body));
  return body;
}

export async function seed() {
  const created = await json(
    await fetch(`${AUTH}/identitytoolkit.googleapis.com/v1/accounts:signUp?key=demo`, {
      method: 'POST',
      headers: { 'content-type': 'application/json' },
      body: JSON.stringify({ ...TEST_ADMIN, returnSecureToken: true }),
    }),
  ).catch(async (error) => {
    if (String(error).includes('EMAIL_EXISTS')) {
      return json(
        await fetch(`${AUTH}/identitytoolkit.googleapis.com/v1/accounts:signInWithPassword?key=demo`, {
          method: 'POST',
          headers: { 'content-type': 'application/json' },
          body: JSON.stringify({ ...TEST_ADMIN, returnSecureToken: true }),
        }),
      );
    }
    throw error;
  });

  // "Bearer owner" ignora as regras no emulador (equivale a criar pelo console).
  await json(
    await fetch(`${FIRESTORE}/v1/projects/${PROJECT}/databases/(default)/documents/admins/${created.localId}`, {
      method: 'PATCH',
      headers: { 'content-type': 'application/json', authorization: 'Bearer owner' },
      body: JSON.stringify({ fields: { nome: { stringValue: 'conta de teste' } } }),
    }),
  );
  console.log(`Administrador de teste criado: ${TEST_ADMIN.email} / ${TEST_ADMIN.password}`);
}

if (import.meta.url === `file://${process.argv[1]}`) {
  await seed();
}
