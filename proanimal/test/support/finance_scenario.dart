import 'package:proanimal/features/finance/models/ledger_type.dart';

import 'finance_fakes.dart';

/// "Hoje" dos cenários de finanças.
final DateTime financeToday = DateTime(2026, 11, 14, 12);

/// Cinco lançamentos fictícios: três públicos e um oculto de despesa, mais uma
/// receita pública. Receitas 1.550,00; despesas 3.330,00; saldo −1.780,00.
void seedFinanceScenario(InMemoryFinanceRepository repo) {
  repo
    ..seed(
      fakeEntry(
        'e1',
        type: LedgerType.income,
        description: 'Bazar beneficente',
        amountCents: 125000,
        category: LedgerCategory.events,
        date: DateTime(2026, 10, 25),
      ),
    )
    ..seed(
      fakeEntry(
        'e2',
        description: 'Consultas veterinárias',
        amountCents: 64000,
        category: LedgerCategory.vet,
        date: DateTime(2026, 11, 7),
      ),
    )
    ..seed(
      fakeEntry(
        'e3',
        description: 'Ração (200 kg)',
        amountCents: 89000,
        category: LedgerCategory.food,
        date: DateTime(2026, 11, 3),
      ),
    )
    ..seed(
      fakeEntry(
        'e4',
        description: 'Mutirão de castração',
        amountCents: 180000,
        category: LedgerCategory.vet,
        date: DateTime(2026, 10, 19),
        isPublic: false,
      ),
    )
    ..seed(
      fakeEntry(
        'e5',
        type: LedgerType.income,
        description: 'Rifa solidária',
        amountCents: 30000,
        category: LedgerCategory.other,
        date: DateTime(2026, 11, 9),
      ),
    );
}
