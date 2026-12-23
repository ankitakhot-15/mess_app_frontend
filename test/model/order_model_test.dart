import 'package:flutter_test/flutter_test.dart';
import 'package:mayechi_chav/model/misc_models.dart';
import 'package:mayechi_chav/model/order_model.dart';

void main() {
  group('OrderPreview.fromJson', () {
    test('reads prices from the API pricing object', () {
      final preview = OrderPreview.fromJson({
        'items': [],
        'pricing': {'subtotal': 80, 'deliveryCharge': 20, 'total': 100},
      });

      expect(preview.subtotal, 80);
      expect(preview.deliveryCharge, 20);
      expect(preview.total, 100);
    });
  });

  group('OrderModel.fromJson', () {
    test('reads prices from the order pricing object', () {
      final order = OrderModel.fromJson({
        'id': 'order-id',
        'pricing': {'subtotal': 80, 'deliveryCharge': 20, 'total': 100},
      });

      expect(order.subtotal, 80);
      expect(order.deliveryCharge, 20);
      expect(order.total, 100);
    });

    test('continues reading legacy top-level price fields', () {
      final order = OrderModel.fromJson({
        'subtotal': 80,
        'deliveryCharge': 20,
        'total': 100,
      });

      expect(order.subtotal, 80);
      expect(order.deliveryCharge, 20);
      expect(order.total, 100);
    });

    test('reads renewal payment fields from nested payment', () {
      final order = OrderModel.fromJson({
        'id': 'renewal-order',
        'payment': {'method': 'ONLINE', 'status': 'PENDING'},
      });

      expect(order.paymentMethod, 'ONLINE');
      expect(order.paymentStatus, 'PENDING');
    });

    test('reads the delivery PIN returned on active order details', () {
      final order = OrderModel.fromJson({
        'status': 'ACCEPTED',
        'deliveryPin': '004271',
      });

      expect(order.deliveryPin, '004271');
      expect(order.hasValidDeliveryPin, isTrue);
    });

    test('defaults to no delivery PIN when the API omits it', () {
      final order = OrderModel.fromJson({'status': 'PLACED'});

      expect(order.deliveryPin, isEmpty);
      expect(order.hasValidDeliveryPin, isFalse);
    });

    test('reads delivery PIN from the customer detail response envelope', () {
      final order = OrderModel.fromApiData({
        'deliveryPin': '483201',
        'order': {'id': 'order-id', 'status': 'ACCEPTED'},
      });

      expect(order.id, 'order-id');
      expect(order.deliveryPin, '483201');
      expect(order.hasValidDeliveryPin, isTrue);
    });

    test('uses the nested PIN when both response levels include it', () {
      final order = OrderModel.fromApiData({
        'deliveryPin': '111111',
        'order': {
          'id': 'order-id',
          'status': 'ACCEPTED',
          'deliveryPin': '483201',
        },
      });

      expect(order.deliveryPin, '483201');
    });
  });

  test('reads the accepted-order PIN from notification data', () {
    final notification = NotificationModel.fromJson({
      'id': 'notification-id',
      'data': {
        'orderId': 'order-id',
        'status': 'ACCEPTED',
        'deliveryPin': '483201',
      },
    });

    expect(notification.orderId, 'order-id');
    expect(notification.deliveryPin, '483201');
    expect(notification.hasAcceptedDeliveryPin, isTrue);
    expect(notification.copyWith(isRead: true).deliveryPin, '483201');
  });

  test('includes delivery time in the order request body', () {
    const request = OrderRequest(
      mavshiId: 'mess-id',
      plan: 'DAY',
      startDate: '2026-12-15',
      deliveryTime: '12:30',
      items: {'menu-id': 1},
      address: 'Home',
      pincode: '416005',
      areaName: 'Unchgaon',
      paymentMethod: 'COD',
      notes: '',
    );

    expect(request.toJson()['deliveryTime'], '12:30');
  });
}
