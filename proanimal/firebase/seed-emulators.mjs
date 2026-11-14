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

const DOCS = `${FIRESTORE}/v1/projects/${PROJECT}/databases/(default)/documents`;

async function put(path, fields) {
  await json(
    await fetch(`${DOCS}/${path}`, {
      method: 'PATCH',
      headers: { 'content-type': 'application/json', authorization: 'Bearer owner' },
      body: JSON.stringify({ fields }),
    }),
  );
}

const str = (stringValue) => ({ stringValue });
const bool = (booleanValue) => ({ booleanValue });
const int = (n) => ({ integerValue: String(n) });
const time = (iso) => ({ timestampValue: new Date(iso).toISOString() });
const bytes = (base64) => ({ bytesValue: base64 });

/** PDF mínimo fictício (só os bytes de "%PDF-1.4"), usado como comprovante de exemplo. */
const SAMPLE_PDF = 'JVBERi0xLjQKJSVFT0YK';

async function putReceipt(path, name) {
  await put(path, { bytes: bytes(SAMPLE_PDF), contentType: str('application/pdf'), name: str(name) });
}

/** Itens necessários (lista sugerida, ADR 0011) e doações de exemplo, tudo fictício. */
export async function seedDonations() {
  const needs = [
    ['Ração para cães adultos', 'urgent', true],
    ['Ração para filhotes', 'low', true],
    ['Areia sanitária', 'low', true],
    ['Cobertores e mantas', 'needed', true],
    ['Vermífugo', 'inStock', false],
    ['Ração para gatos', 'needed', false],
    ['Remédios e antipulgas', 'needed', false],
    ['Tapetes higiênicos', 'needed', false],
    ['Produtos de limpeza', 'needed', false],
    ['Caixas de transporte', 'needed', false],
    ['Coleiras e guias', 'needed', false],
    ['Comedouros e bebedouros', 'needed', false],
  ];
  const start = Date.now();
  for (const [i, [name, status, featured]] of needs.entries()) {
    await put(`donationNeeds/seed-${String(i + 1).padStart(2, '0')}`, {
      name: str(name), status: str(status), featured: bool(featured),
      createdAt: time(start + i),
    });
  }

  const day = 24 * 60 * 60 * 1000;
  const ago = (days) => new Date(start - days * day).toISOString();
  const donations = [
    ['a', 'money', 'Marcos Exemplo', 'pending', 'Pix', 0, { amountCents: 15000, message: 'Para a castração dos próximos animais.' }],
    ['b', 'materials', 'Padaria Exemplo', 'pending', 'Entrega no abrigo', 1, { itemName: 'Ração para cães adultos', quantity: '30 kg' }],
    ['c', 'money', 'Luciana Teste', 'confirmed', 'Pix', 5, { amountCents: 8000 }],
    ['d', 'materials', 'Clínica Exemplo', 'confirmed', 'Retirada pela equipe', 8, { itemName: 'Vermífugo', quantity: '12 caixas' }],
    ['e', 'money', 'Pessoa Anônima', 'confirmed', 'Transferência', 14, { amountCents: 30000, showName: false }],
    ['f', 'money', 'Sérgio Teste', 'notReceived', 'Boleto', 18, { amountCents: 5000 }],
  ];
  for (const [id, type, name, status, method, daysAgo, extra] of donations) {
    const when = ago(daysAgo);
    const fields = {
      type: str(type), donorName: str(name), phone: str('16900000000'),
      showName: bool(extra.showName ?? true), status: str(status), method: str(method),
      origin: str('public'), donatedAt: time(when), createdAt: time(when),
    };
    if (extra.amountCents) fields.amountCents = int(extra.amountCents);
    if (extra.itemName) fields.itemName = str(extra.itemName);
    if (extra.quantity) fields.quantity = str(extra.quantity);
    if (extra.message) fields.message = str(extra.message);
    if (status === 'confirmed') fields.confirmedAt = time(when);
    if (type === 'money') fields.receiptName = str('comprovante-pix.pdf');
    await put(`donations/seed-${id}`, fields);
    if (type !== 'money') continue;
    await putReceipt(`donationReceipts/seed-${id}`, 'comprovante-pix.pdf');
    if (status !== 'confirmed') continue;
    // Doação financeira confirmada: a receita nasce junto (ADR 0012).
    const showName = extra.showName ?? true;
    await put(`ledger/seed-${id}`, {
      type: str('income'),
      description: str(showName ? `Doação · ${name}` : 'Doação anônima'),
      amountCents: int(extra.amountCents), category: str('donations'),
      date: time(when), isPublic: bool(true), source: str('donation'),
      receiptName: str('comprovante-pix.pdf'), receiptType: str('application/pdf'),
      createdAt: time(when), updatedAt: time(when),
    });
    await put(`ledgerPrivate/seed-${id}`, {
      donorName: str(name), showName: bool(showName), authorized: bool(showName),
    });
    await putReceipt(`ledgerReceipts/seed-${id}`, 'comprovante-pix.pdf');
  }
  console.log('Itens necessários e doações de exemplo criados (dados fictícios).');
}

/** Lançamentos manuais de exemplo (ADR 0012), tudo fictício. */
export async function seedFinance() {
  const day = 24 * 60 * 60 * 1000;
  const start = Date.now();
  const ago = (days) => new Date(start - days * day).toISOString();
  const entries = [
    ['l1', 'income', 'Bazar beneficente', 125000, 'events', 20, true],
    ['l2', 'expense', 'Consultas e exames veterinários', 64000, 'vet', 7, true],
    ['l3', 'expense', 'Ração (200 kg)', 89000, 'food', 11, true],
    ['l4', 'expense', 'Mutirão de castração', 180000, 'vet', 26, false],
    ['l5', 'expense', 'Aluguel do espaço', 70000, 'structure', 29, false],
  ];
  for (const [id, type, description, cents, category, daysAgo, isPublic] of entries) {
    const when = ago(daysAgo);
    await put(`ledger/seed-${id}`, {
      type: str(type), description: str(description), amountCents: int(cents),
      category: str(category), date: time(when), isPublic: bool(isPublic),
      source: str('manual'), receiptName: str('nota-fiscal.pdf'),
      receiptType: str('application/pdf'), createdAt: time(when), updatedAt: time(when),
    });
    await putReceipt(`ledgerReceipts/seed-${id}`, 'nota-fiscal.pdf');
  }
  console.log('Lançamentos de exemplo criados (dados fictícios).');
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
  await seedDonations();
  await seedFinance();
}

if (import.meta.url === `file://${process.argv[1]}`) {
  await seed();
}
