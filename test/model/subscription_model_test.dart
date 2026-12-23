import 'package:flutter_test/flutter_test.dart';
import 'package:mayechi_chav/model/subscription_model.dart';

void main() {
  test('reads renewal availability from the subscription API', () {
    final subscription = SubscriptionModel.fromJson({
      'id': 'subscription-1',
      'orderId': 'order-1',
      'status': 'ACTIVE',
      'renewalAvailable': true,
    });

    expect(subscription.id, 'subscription-1');
    expect(subscription.orderId, 'order-1');
    expect(subscription.renewalAvailable, isTrue);
  });

  test('defaults renewal availability to false when omitted', () {
    final subscription = SubscriptionModel.fromJson({
      'id': 'subscription-1',
      'status': 'ACTIVE',
    });

    expect(subscription.renewalAvailable, isFalse);
  });
}
