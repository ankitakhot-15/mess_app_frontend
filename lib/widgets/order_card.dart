import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mayechi_chav/controllers/customer/order_tracking_screen.dart';
import '../core/app_colors.dart';
import '../core/app_text_styles.dart';
import '../core/constants/app_enums.dart';
import '../core/responsive.dart';
import '../core/utils/date_helper.dart';
import '../model/order_model.dart';
import 'common_button.dart';
import 'panel.dart';
import 'status_chip.dart';

/// One order summary – used by customer, mavshi and delivery screens.
class OrderCard extends StatelessWidget {
  final OrderModel order;
  final VoidCallback? onTap;

  /// show customer name + address (mavshi / delivery view)
  final bool showCustomer;

  /// show the mess name (customer / delivery view)
  final bool showMess;

  /// show the "track order" button when the order is out for delivery.
  /// Defaults to true for the customer view (showCustomer == false).
  final bool? showTrack;

  /// buttons under the card (role specific actions)
  final List<Widget> actions;

  const OrderCard({
    super.key,
    required this.order,
    this.onTap,
    this.showCustomer = false,
    this.showMess = false,
    this.showTrack,
    this.actions = const [],
  });

  Widget _line(IconData icon, String text) => Padding(
        padding: EdgeInsets.only(top: Responsive.w(4)),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: Responsive.w(16), color: AppColors.primaryOrange),
            SizedBox(width: Responsive.w(6)),
            Expanded(
              child: Text(
                text,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.bodyGrey,
              ),
            ),
          ],
        ),
      );

  Widget _customerCard({
    required String itemsText,
    required String address,
    required bool canTrack,
  }) {
    final showDeliveryPin = const {
      OrderStatus.accepted,
      OrderStatus.preparing,
      OrderStatus.ready,
      OrderStatus.outForDelivery,
    }.contains(order.status);
    final planText = [
      if (order.plan.isNotEmpty) OrderPlan.labelFor(order.plan),
      if (order.startDate.isNotEmpty)
        'सुरुवात @date'.trParams({
          'date': DateHelper.fromApi(order.startDate),
        }),
    ].join(' • ');
    final paymentLabel = switch (order.paymentMethod) {
      'COD' => PaymentMethod.cod.label,
      'ONLINE' => PaymentMethod.online.label,
      _ => order.paymentMethod,
    };

    return Panel(
      onTap: onTap,
      margin: EdgeInsets.only(bottom: Responsive.w(12)),
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(
              Responsive.w(16),
              Responsive.w(14),
              Responsive.w(16),
              Responsive.w(12),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'ऑर्डर #@id'.trParams({'id': order.shortId}),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.cardTitle,
                  ),
                ),
                SizedBox(width: Responsive.w(8)),
                StatusChip(order.status),
              ],
            ),
          ),
          if (order.messName.isNotEmpty)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: Responsive.w(16)),
              child: _line(Icons.storefront_rounded, order.messName),
            ),
          if (itemsText.isNotEmpty)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: Responsive.w(16)),
              child: _line(Icons.restaurant_menu_rounded, itemsText),
            ),
          if (planText.isNotEmpty)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: Responsive.w(16)),
              child: _line(Icons.event_rounded, planText),
            ),
          if (address.isNotEmpty)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: Responsive.w(16)),
              child: _line(Icons.location_on_outlined, address),
            ),
          if (showDeliveryPin)
            Padding(
              padding: EdgeInsets.fromLTRB(
                Responsive.w(16),
                Responsive.w(10),
                Responsive.w(16),
                0,
              ),
              child: Container(
                width: double.infinity,
                padding: EdgeInsets.all(Responsive.w(12)),
                decoration: BoxDecoration(
                  color: AppColors.cream,
                  borderRadius: BorderRadius.circular(Responsive.w(12)),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.lock_outline_rounded,
                      color: AppColors.primaryGreen,
                    ),
                    SizedBox(width: Responsive.w(8)),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'डिलिव्हरी PIN'.tr,
                            style: AppTextStyles.caption,
                          ),
                          if (!order.hasValidDeliveryPin)
                            Text(
                              'ऑर्डर स्वीकारल्यावर PIN येथे दिसेल.'.tr,
                              style: AppTextStyles.bodyGrey,
                            )
                          else
                            SelectableText(
                              order.deliveryPin,
                              style: AppTextStyles.subHeading.copyWith(
                                color: AppColors.primaryGreen,
                                letterSpacing: 4,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          Padding(
            padding: EdgeInsets.only(top: Responsive.w(12)),
            child: const Divider(height: 1, color: AppColors.lightGrey),
          ),
          Padding(
            padding: EdgeInsets.all(Responsive.w(16)),
            child: Row(
              children: [
                Icon(
                  order.isCod ? Icons.payments_outlined : Icons.credit_card,
                  color: AppColors.primaryOrange,
                  size: Responsive.w(20),
                ),
                SizedBox(width: Responsive.w(8)),
                Expanded(
                  child: Text(
                    paymentLabel.isEmpty ? 'पेमेंट'.tr : paymentLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.caption,
                  ),
                ),
                SizedBox(width: Responsive.w(8)),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('एकूण'.tr, style: AppTextStyles.caption),
                    Text(
                      '₹${order.total}',
                      style: AppTextStyles.subHeading.copyWith(
                        color: AppColors.primaryGreen,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (canTrack)
            Padding(
              padding: EdgeInsets.fromLTRB(
                Responsive.w(16),
                0,
                Responsive.w(16),
                Responsive.w(14),
              ),
              child: CommonButton(
                text: 'ऑर्डर ट्रॅक करा'.tr,
                icon: Icons.location_on_rounded,
                onPressed: () => Get.to(
                  () => OrderTrackingScreen(
                    orderId: order.id,
                    dropAddress: address,
                  ),
                ),
              ),
            ),
          if (actions.isNotEmpty) ...[
            Padding(
              padding: EdgeInsets.fromLTRB(
                Responsive.w(16),
                0,
                Responsive.w(16),
                Responsive.w(14),
              ),
              child: Column(
                children: actions
                    .map(
                      (action) => Padding(
                        padding: EdgeInsets.only(top: Responsive.w(8)),
                        child: action,
                      ),
                    )
                    .toList(),
              ),
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final itemsText =
        order.items.map((i) => '${i.name} × ${i.quantity}').join(', ');
    final address = [order.address, order.areaName, order.pincode]
        .where((s) => s.isNotEmpty)
        .join(', ');

    final canTrack = (showTrack ?? !showCustomer) &&
        order.status == OrderStatus.outForDelivery;

    if (showMess && !showCustomer) {
      return _customerCard(
        itemsText: itemsText,
        address: address,
        canTrack: canTrack,
      );
    }

    return Panel(
      onTap: onTap,
      margin: EdgeInsets.only(bottom: Responsive.w(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                  child: Text('ऑर्डर #@id'.trParams({'id': order.shortId}),
                      style: AppTextStyles.cardTitle)),
              StatusChip(order.status),
            ],
          ),
          if (showMess && order.messName.isNotEmpty)
            _line(Icons.storefront_rounded, order.messName),
          if (showCustomer && order.customerName.isNotEmpty)
            _line(Icons.person_outline_rounded,
                '${order.customerName}${order.customerMobile.isEmpty ? '' : '  •  ${order.customerMobile}'}'),
          if (itemsText.isNotEmpty)
            _line(Icons.restaurant_menu_rounded, itemsText),
          if (order.plan.isNotEmpty || order.startDate.isNotEmpty)
            _line(
                Icons.event_rounded,
                '${OrderPlan.labelFor(order.plan)}${order.startDate.isEmpty ? '' : '  •  ${'सुरुवात @date'.trParams({
                        'date': DateHelper.fromApi(order.startDate)
                      })}'}'),
          if (showCustomer && address.isNotEmpty)
            _line(Icons.location_on_outlined, address),
          SizedBox(height: Responsive.w(8)),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                  order.paymentMethod == 'COD'
                      ? PaymentMethod.cod.label
                      : (order.paymentMethod.isEmpty
                          ? ''
                          : PaymentMethod.online.label),
                  style: AppTextStyles.caption),
              Text('₹${order.total}',
                  style: AppTextStyles.subHeading
                      .copyWith(color: AppColors.primaryGreen)),
            ],
          ),
          if (canTrack) ...[
            SizedBox(height: Responsive.w(10)),
            CommonButton(
              text: 'ऑर्डर ट्रॅक करा'.tr,
              icon: Icons.location_on_rounded,
              onPressed: () => Get.to(() => OrderTrackingScreen(
                    orderId: order.id,
                    dropAddress: address,
                  )),
            ),
          ],
          if (actions.isNotEmpty) ...[
            SizedBox(height: Responsive.w(10)),
            ...actions,
          ],
        ],
      ),
    );
  }
}
