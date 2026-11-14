import 'dart:async';
import 'dart:typed_data';

import 'package:proanimal/features/finance/data/finance_repository.dart';
import 'package:proanimal/features/finance/models/finance_failure.dart';
import 'package:proanimal/features/finance/models/ledger_entry.dart';
import 'package:proanimal/features/finance/models/ledger_type.dart';
import 'package:proanimal/features/finance/models/receipt.dart';
import 'package:proanimal/features/finance/state/receipt_opener.dart';
import 'package:proanimal/features/finance/state/receipt_picker.dart';

/// Comprovante de teste (PDF mínimo, dados fictícios).
Receipt fakeReceipt([String name = 'comprovante.pdf']) => Receipt(
  name: name,
  contentType: 'application/pdf',
  bytes: Uint8List.fromList([0x25, 0x50, 0x44, 0x46, 0x2d]),
);

/// Arquivo de comprovante para o seletor falso.
PickedReceiptFile fakeReceiptFile(
  String name, {
  int size = 1000,
  Uint8List? bytes,
}) => PickedReceiptFile(
  name: name,
  sizeInBytes: size,
  readBytes: () async =>
      bytes ?? Uint8List.fromList([0x25, 0x50, 0x44, 0x46, 0x2d]),
);

/// Seletor de comprovante falso: devolve o arquivo configurado.
class FakeReceiptPicker extends ReceiptPicker {
  FakeReceiptPicker([this.file]);

  PickedReceiptFile? file;
  int calls = 0;

  @override
  Future<PickedReceiptFile?> pick() async {
    calls++;
    return file;
  }
}

/// Abridor de comprovante falso: só registra o que foi aberto.
class FakeReceiptOpener extends ReceiptOpener {
  FakeReceiptOpener();

  final List<Receipt> opened = [];

  @override
  Future<void> open(Receipt receipt) async => opened.add(receipt);
}

/// Lançamento de teste (dados fictícios).
LedgerEntry fakeEntry(
  String id, {
  LedgerType type = LedgerType.expense,
  String description = 'Ração do mês',
  int amountCents = 8900,
  LedgerCategory category = LedgerCategory.food,
  required DateTime date,
  bool isPublic = true,
  LedgerSource source = LedgerSource.manual,
  String receiptName = 'nota.pdf',
  String? donorName,
  bool? donorShowName,
  bool? donorAuthorized,
}) => LedgerEntry(
  id: id,
  type: type,
  description: description,
  amountCents: amountCents,
  category: category,
  date: date,
  isPublic: isPublic,
  source: source,
  receiptName: receiptName,
  receiptType: 'application/pdf',
  createdAt: date,
  updatedAt: date,
  donorName: donorName,
  donorShowName: donorShowName,
  donorAuthorized: donorAuthorized,
);

/// Lançamentos em memória. Emite em tempo real, como o Firestore, e permite
/// injetar falhas. O fake das doações usa [syncFromDonation] e
/// [removeByDonation] para manter a regra "doação confirmada ⇔ receita".
class InMemoryFinanceRepository implements FinanceRepository {
  InMemoryFinanceRepository({DateTime Function()? clock})
    : clock = clock ?? DateTime.now;

  DateTime Function() clock;
  final Map<String, LedgerEntry> _entries = {};
  final Map<String, Receipt> _receipts = {};
  final StreamController<void> _changes = StreamController<void>.broadcast();
  int _sequence = 0;

  /// Chamado quando a receita de uma doação é excluída (a doação volta a
  /// Pendente). Ligado pelo fake das doações.
  void Function(String donationId)? onDonationLedgerDeleted;

  /// Faz `watchAll` e `watchPublic` emitirem erro.
  bool failWatch = false;

  /// Faz as gravações falharem como falha de rede.
  bool failWrites = false;

  /// Faz a próxima gravação ser recusada pelas regras.
  bool rejectNextWrite = false;

  /// Segura `create` (para testar o estado "salvando" e toques repetidos).
  Completer<void>? createGate;

  /// Segura a primeira emissão (para testar "carregando").
  Completer<void>? watchGate;

  int createCalls = 0;
  final List<NewLedgerEntry> created = [];

  List<LedgerEntry> get all =>
      _entries.values.toList()..sort((a, b) => b.date.compareTo(a.date));

  List<LedgerEntry> get publicEntries => all.where((e) => e.isPublic).toList();

  LedgerEntry? byId(String id) => _entries[id];
  Receipt? receiptOf(String id) => _receipts[id];

  @override
  Stream<List<LedgerEntry>> watchAll() => _watch(() => all);

  @override
  Stream<List<LedgerEntry>> watchPublic() => _watch(() => publicEntries);

  Stream<List<LedgerEntry>> _watch(List<LedgerEntry> Function() read) async* {
    final gate = watchGate;
    if (gate != null) await gate.future;
    if (failWatch) throw StateError('sem permissão');
    yield read();
    await for (final _ in _changes.stream) {
      if (failWatch) throw StateError('sem permissão');
      yield read();
    }
  }

  void _checkWrite() {
    if (failWrites) throw const FinanceFailure(FinanceFailureKind.unavailable);
    if (rejectNextWrite) {
      rejectNextWrite = false;
      throw const FinanceFailure(FinanceFailureKind.notAccepted);
    }
  }

  @override
  Future<void> create(NewLedgerEntry entry) async {
    createCalls++;
    final gate = createGate;
    if (gate != null) await gate.future;
    _checkWrite();
    created.add(entry);
    final now = clock();
    final id = 'l${++_sequence}';
    _entries[id] = LedgerEntry(
      id: id,
      type: entry.type,
      description: entry.description,
      amountCents: entry.amountCents,
      category: entry.category,
      date: entry.date,
      isPublic: entry.isPublic,
      source: LedgerSource.manual,
      receiptName: entry.receipt!.name,
      receiptType: entry.receipt!.contentType,
      createdAt: now,
      updatedAt: now,
    );
    _receipts[id] = entry.receipt!;
    _changes.add(null);
  }

  @override
  Future<void> update(LedgerEntry current, NewLedgerEntry entry) async {
    _checkWrite();
    final receipt = entry.receipt;
    if (receipt != null) _receipts[current.id] = receipt;
    _entries[current.id] = current.copyWith(
      type: current.fromDonation ? current.type : entry.type,
      description: current.fromDonation
          ? current.description
          : entry.description,
      amountCents: current.fromDonation
          ? current.amountCents
          : entry.amountCents,
      date: current.fromDonation ? current.date : entry.date,
      category: entry.category,
      isPublic: entry.isPublic,
      receiptName: receipt?.name ?? current.receiptName,
      receiptType: receipt?.contentType ?? current.receiptType,
      updatedAt: clock(),
    );
    _changes.add(null);
  }

  @override
  Future<void> setPublic(LedgerEntry entry, bool isPublic) async {
    _checkWrite();
    _entries[entry.id] = _entries[entry.id]!.copyWith(
      isPublic: isPublic,
      updatedAt: clock(),
    );
    _changes.add(null);
  }

  @override
  Future<void> setNameDisclosed(LedgerEntry entry, bool disclosed) async {
    _checkWrite();
    final current = _entries[entry.id]!;
    if (disclosed && current.donorAuthorized != true) {
      throw const FinanceFailure(FinanceFailureKind.notAccepted);
    }
    _entries[entry.id] = current.copyWith(
      description: disclosed
          ? 'Doação · ${current.donorName}'
          : 'Doação anônima',
      donorShowName: disclosed,
      updatedAt: clock(),
    );
    _changes.add(null);
  }

  @override
  Future<void> delete(LedgerEntry entry) async {
    _checkWrite();
    final removed = _entries.remove(entry.id);
    _receipts.remove(entry.id);
    if (removed != null && removed.fromDonation) {
      onDonationLedgerDeleted?.call(entry.id);
    }
    _changes.add(null);
  }

  @override
  Future<Receipt?> receipt(String id) async {
    if (failWrites) throw const FinanceFailure(FinanceFailureKind.unavailable);
    return _receipts[id];
  }

  /// Coloca um lançamento direto (monta cenários).
  LedgerEntry seed(LedgerEntry entry, {Receipt? receipt}) {
    _entries[entry.id] = entry;
    _receipts[entry.id] = receipt ?? fakeReceipt(entry.receiptName);
    _changes.add(null);
    return entry;
  }

  /// Cria a receita de uma doação financeira confirmada (mesmo id).
  void syncFromDonation({
    required String id,
    required String donorName,
    required bool showName,
    required int amountCents,
    required DateTime date,
    required Receipt receipt,
  }) {
    final now = clock();
    _entries[id] = LedgerEntry(
      id: id,
      type: LedgerType.income,
      description: showName ? 'Doação · $donorName' : 'Doação anônima',
      amountCents: amountCents,
      category: LedgerCategory.donations,
      date: date,
      isPublic: true,
      source: LedgerSource.donation,
      receiptName: receipt.name,
      receiptType: receipt.contentType,
      createdAt: now,
      updatedAt: now,
      donorName: donorName,
      donorShowName: showName,
      donorAuthorized: showName,
    );
    _receipts[id] = receipt;
    _changes.add(null);
  }

  /// Remove a receita de uma doação (ao deixar de estar confirmada).
  void removeByDonation(String id) {
    _entries.remove(id);
    _receipts.remove(id);
    _changes.add(null);
  }
}
