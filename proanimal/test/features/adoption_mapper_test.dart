import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:proanimal/features/adoptions/data/adoption_mapper.dart';
import 'package:proanimal/features/adoptions/models/adoption_application.dart';
import 'package:proanimal/features/adoptions/models/adoption_request_status.dart';

void main() {
  const application = AdoptionApplication(
    animalId: 'a1',
    name: 'Ana Teste',
    phone: '16900000000',
    email: 'ana@exemplo.test',
    message: 'Quero muito.',
  );

  group('normalização (CA-16, CA-20)', () {
    test('e-mail sem espaços nas pontas e em minúsculas', () {
      expect(normalizeEmail('  ${'ANA'}@exemplo.test '), 'ana@exemplo.test');
    });

    test('telefone só com dígitos', () {
      expect(normalizePhone('(16) 90000-0000'), '16900000000');
    });

    test('e-mail válido e inválido', () {
      expect(isValidEmail('ana@exemplo.test'), isTrue);
      expect(isValidEmail(' ${'ANA'}@exemplo.test '), isTrue);
      for (final bad in ['', 'ana', 'ana@', 'ana@exemplo', 'a b@c.d', '@c.d']) {
        expect(isValidEmail(bad), isFalse, reason: bad);
      }
    });

    test('telefone com 10 ou 11 dígitos', () {
      expect(isValidPhone('(16) 3333-4444'), isTrue);
      expect(isValidPhone('(16) 90000-0000'), isTrue);
      expect(isValidPhone('3333-4444'), isFalse);
      expect(isValidPhone('(16) 90000-00000'), isFalse);
      expect(isValidPhone(''), isFalse);
    });

    test('o identificador do pedido é animal_email', () {
      expect(application.requestId, 'a1_ana@exemplo.test');
    });
  });

  group('mapper (CA-17)', () {
    test('documento do pedido tem exatamente os campos das regras', () {
      final data = AdoptionMapper.toRequestData(
        application,
        serverTime: 'agora',
      );
      expect(data.keys.toSet(), {
        'animalId',
        'name',
        'phone',
        'email',
        'message',
        'status',
        'createdAt',
      });
      expect(data['status'], 'new');
      expect(data['createdAt'], 'agora');
      expect(data['email'], 'ana@exemplo.test');
    });

    test('contador', () {
      expect(AdoptionMapper.toCounterData(count: 2, lastRequestId: 'a1_x'), {
        'count': 2,
        'lastRequestId': 'a1_x',
      });
    });

    test('lê um documento', () {
      final created = DateTime(2026, 11, 8, 9, 30);
      final request = AdoptionMapper.fromData('a1_ana@exemplo.test', {
        'animalId': 'a1',
        'name': 'Ana Teste',
        'phone': '16900000000',
        'email': 'ana@exemplo.test',
        'message': 'Quero muito.',
        'status': 'contacted',
        'createdAt': Timestamp.fromDate(created),
      }, now: DateTime(2000));
      expect(request.status, AdoptionRequestStatus.contacted);
      expect(request.createdAt, created);
      expect(request.animalId, 'a1');
    });

    test('pedido recém-gravado sem horário usa o relógio local', () {
      final now = DateTime(2026, 11, 8);
      final request = AdoptionMapper.fromData('x', {'status': 'zzz'}, now: now);
      expect(request.createdAt, now);
      expect(request.status, AdoptionRequestStatus.newRequest);
    });
  });
}
