import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:proanimal/features/donations/data/donation_mapper.dart';
import 'package:proanimal/features/donations/models/donation.dart';
import 'package:proanimal/features/donations/models/donation_need.dart';
import 'package:proanimal/features/donations/models/donation_options.dart';
import 'package:proanimal/features/donations/models/donation_status.dart';
import 'package:proanimal/features/donations/models/donation_type.dart';

void main() {
  const server = 'SERVER_TIME';
  final now = DateTime(2026, 11, 10);

  group('doação', () {
    test('aviso público de dinheiro: pendente, sem confirmedAt', () {
      final data = DonationMapper.toDonationData(
        const NewDonation(
          type: DonationType.money,
          donorName: 'Doador Teste',
          phone: '16900000000',
          showName: false,
          method: 'Pix',
          origin: DonationOrigin.public,
          amountCents: 5000,
        ),
        serverTime: server,
      );
      expect(data['status'], 'pending');
      expect(data['origin'], 'public');
      expect(data['donatedAt'], server);
      expect(data['createdAt'], server);
      expect(data['amountCents'], 5000);
      expect(data.containsKey('confirmedAt'), isFalse);
      expect(data.containsKey('itemName'), isFalse);
      expect(data.containsKey('message'), isFalse);
    });

    test('materiais levam item e quantidade, não valor', () {
      final data = DonationMapper.toDonationData(
        const NewDonation(
          type: DonationType.materials,
          donorName: 'Doador Teste',
          phone: '16900000000',
          showName: true,
          method: 'Entrega no abrigo',
          origin: DonationOrigin.public,
          itemName: 'Areia sanitária',
          quantity: '3 caixas',
        ),
        serverTime: server,
      );
      expect(data['itemName'], 'Areia sanitária');
      expect(data['quantity'], '3 caixas');
      expect(data.containsKey('amountCents'), isFalse);
    });

    test('registro manual confirmado leva data informada e confirmedAt', () {
      final data = DonationMapper.toDonationData(
        NewDonation(
          type: DonationType.money,
          donorName: 'Doador Teste',
          phone: '',
          showName: false,
          method: 'Transferência',
          origin: DonationOrigin.manual,
          status: DonationStatus.confirmed,
          donatedAt: DateTime(2026, 11, 1),
          amountCents: 12000,
          message: 'Em mãos',
        ),
        serverTime: server,
      );
      expect(data['donatedAt'], Timestamp.fromDate(DateTime(2026, 11, 1)));
      expect(data['confirmedAt'], server);
      expect(data['message'], 'Em mãos');
    });

    test('lê o documento; campos ausentes viram valores seguros', () {
      final donation = DonationMapper.fromDonationData('d1', {
        'type': 'materials',
        'donorName': 'Doador Teste',
        'status': 'confirmed',
        'itemName': 'Vermífugo',
        'quantity': '12 caixas',
        'confirmedAt': Timestamp.fromDate(DateTime(2026, 11, 2)),
      }, now: now);
      expect(donation.type, DonationType.materials);
      expect(donation.status, DonationStatus.confirmed);
      expect(donation.phone, '');
      expect(donation.showName, isFalse);
      expect(donation.donatedAt, now);
      expect(donation.confirmedAt, DateTime(2026, 11, 2));
      expect(donation.amountCents, isNull);
    });

    test('situação: confirmedAt só nas confirmadas', () {
      final confirmed = DonationMapper.statusUpdate(
        DonationStatus.confirmed,
        serverTime: server,
        remove: 'REMOVE',
      );
      final notReceived = DonationMapper.statusUpdate(
        DonationStatus.notReceived,
        serverTime: server,
        remove: 'REMOVE',
      );
      expect(confirmed, {'status': 'confirmed', 'confirmedAt': server});
      expect(notReceived, {'status': 'notReceived', 'confirmedAt': 'REMOVE'});
    });

    test('código desconhecido cai em pendente e financeira', () {
      expect(DonationStatus.fromCode('xxx'), DonationStatus.pending);
      expect(DonationType.fromCode(null), DonationType.money);
    });
  });

  group('itens e listas', () {
    test('item vira documento e volta', () {
      final data = DonationMapper.toNeedData(
        const NewDonationNeed(
          name: 'Areia sanitária',
          status: NeedStatus.low,
          featured: true,
        ),
        serverTime: server,
      );
      expect(data, {
        'name': 'Areia sanitária',
        'status': 'low',
        'featured': true,
        'createdAt': server,
      });
      final need = DonationMapper.fromNeedData('n1', {
        'name': 'Areia sanitária',
        'status': 'low',
        'featured': true,
      });
      expect(need.status, NeedStatus.low);
      expect(need.featured, isTrue);
    });

    test('listas ausentes ou vazias usam os valores iniciais', () {
      expect(DonationMapper.fromOptionsData(null), DonationDefaults.options);
      expect(
        DonationMapper.fromOptionsData({
          'paymentMethods': <String>[],
          'deliveryOptions': ['Retirada pela equipe'],
        }),
        const DonationOptions(
          paymentMethods: ['Pix', 'Transferência', 'Boleto'],
          deliveryOptions: ['Retirada pela equipe'],
        ),
      );
    });

    test('a lista sugerida tem 12 itens, 4 na lista inicial', () {
      expect(DonationDefaults.suggestedNeeds, hasLength(12));
      expect(
        DonationDefaults.suggestedNeeds
            .where((n) => n.featured)
            .map((n) => n.name),
        [
          'Ração para cães adultos',
          'Ração para filhotes',
          'Areia sanitária',
          'Cobertores e mantas',
        ],
      );
      final names = DonationDefaults.suggestedNeeds.map((n) => n.name).toSet();
      expect(names, hasLength(12));
    });
  });
}
