import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/animal.dart';
import 'animal_mapper.dart';
import 'animal_repository.dart';

/// Implementação do [AnimalRepository] com o Cloud Firestore (ADR 0007).
class FirestoreAnimalRepository implements AnimalRepository {
  FirestoreAnimalRepository({FirebaseFirestore? firestore})
    : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _animals =>
      _db.collection('animals');

  DocumentReference<Map<String, dynamic>> _notes(String id) =>
      _animals.doc(id).collection('private').doc('notes');

  Animal _read(
    DocumentSnapshot<Map<String, dynamic>> doc, {
    String notes = '',
  }) => AnimalMapper.fromData(
    doc.id,
    doc.data() ?? const {},
    internalNotes: notes,
    now: DateTime.now(),
  );

  @override
  Stream<List<Animal>> watchAll() => _animals.snapshots().map(
    (snap) =>
        snap.docs.map(_read).toList()
          ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt)),
  );

  /// A consulta precisa ter o filtro `status == published`: as regras só
  /// liberam leitura pública de publicados e negam consultas sem o filtro.
  /// A ordenação é feita aqui, para não exigir índice composto.
  @override
  Stream<List<Animal>> watchPublished() => _animals
      .where('status', isEqualTo: 'published')
      .snapshots()
      .map(
        (snap) =>
            snap.docs.map(_read).toList()
              ..sort((a, b) => b.publishedAt!.compareTo(a.publishedAt!)),
      );

  @override
  Future<Animal?> get(String id) async {
    final doc = await _animals.doc(id).get();
    if (!doc.exists) return null;
    final notes = await _notes(id).get();
    return _read(doc, notes: (notes.data()?['internalNotes'] as String?) ?? '');
  }

  @override
  String newId() => _animals.doc().id;

  @override
  Future<Animal> save(Animal animal) async {
    final serverTime = FieldValue.serverTimestamp();
    final batch = _db.batch()
      ..set(
        _animals.doc(animal.id),
        AnimalMapper.toData(animal, serverTime: serverTime),
      )
      ..set(
        _notes(animal.id),
        AnimalMapper.notesData(animal.internalNotes, serverTime: serverTime),
      );
    await batch.commit();
    return animal.copyWith(updatedAt: DateTime.now());
  }

  @override
  Future<void> publish(String id) => _animals.doc(id).update({
    'status': 'published',
    'publishedAt': FieldValue.serverTimestamp(),
    'updatedAt': FieldValue.serverTimestamp(),
  });

  @override
  Future<void> unpublish(String id) => _animals.doc(id).update({
    'status': 'draft',
    'publishedAt': null,
    'updatedAt': FieldValue.serverTimestamp(),
  });
}
