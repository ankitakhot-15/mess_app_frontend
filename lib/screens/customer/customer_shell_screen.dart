import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mayechi_chav/widgets/page_bar.dart';
import '../../app/app_routes.dart';
import '../../controllers/customer/customer_home_controller.dart';
import '../../controllers/customer/customer_orders_controller.dart';
import '../../controllers/customer/customer_profile_controller.dart';
import '../../controllers/customer/customer_subscriptions_controller.dart';
import '../../controllers/customer/customer_shell_controller.dart';
import '../../core/app_colors.dart';
import '../../core/app_text_styles.dart';
import '../../core/constants/app_enums.dart';
import '../../core/responsive.dart';
import '../../core/utils/validators.dart';
import '../../core/utils/date_helper.dart';
import '../../model/mess_model.dart';
import '../../model/subscription_model.dart';
import '../../widgets/app_loader.dart';
import '../../widgets/app_logo.dart';
import '../../widgets/common_button.dart';
import '../../widgets/common_text_field.dart';
import '../../widgets/order_card.dart';
import '../../widgets/panel.dart';
import '../../widgets/state_views.dart';
import '../../widgets/language_switcher.dart';

/// CUSTOMER dashboard – bottom navigation: messes | my orders | profile.
class CustomerShellScreen extends GetView<CustomerShellController> {
  const CustomerShellScreen({super.key});

  @override
  Widget build(BuildContext context) {
    Responsive.init(context);
    return Scaffold(
      backgroundColor: AppColors.cream,
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.bgGradient),
        child: SafeArea(
          child: Obx(() => IndexedStack(
                index: controller.tab.value,
                children: const [
                  _MessesTab(),
                  _OrdersTab(),
                  _SubscriptionsTab(),
                  _ProfileTab(),
                ],
              )),
        ),
      ),
      bottomNavigationBar: Obx(() => NavigationBar(
            selectedIndex: controller.tab.value,
            backgroundColor: AppColors.white,
            indicatorColor: AppColors.primaryGreen.withValues(alpha: 0.15),
            onDestinationSelected: (i) {
              controller.tab.value = i;
              if (i == 1) Get.find<CustomerOrdersController>().load();
              if (i == 2) Get.find<CustomerSubscriptionsController>().load();
            },
            destinations: [
              NavigationDestination(
                  icon: const Icon(Icons.storefront_outlined),
                  selectedIcon: const Icon(Icons.storefront_rounded),
                  label: 'मेस'.tr),
              NavigationDestination(
                  icon: const Icon(Icons.receipt_long_outlined),
                  selectedIcon: const Icon(Icons.receipt_long_rounded),
                  label: 'ऑर्डर'.tr),
              NavigationDestination(
                  icon: const Icon(Icons.pause_circle_outline_rounded),
                  selectedIcon: const Icon(Icons.pause_circle_rounded),
                  label: 'पॉज'.tr),
              NavigationDestination(
                  icon: const Icon(Icons.person_outline_rounded),
                  selectedIcon: const Icon(Icons.person_rounded),
                  label: 'प्रोफाइल'.tr),
            ],
          )),
    );
  }
}

// =====================================================================
//  TAB 1 – messes in my area
// =====================================================================
class _MessesTab extends GetView<CustomerHomeController> {
  const _MessesTab();

  Widget _header() => Container(
        padding: EdgeInsets.all(Responsive.w(16)),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.primaryGreen, Color(0xFF267A33)],
          ),
          borderRadius: BorderRadius.circular(Responsive.w(22)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: Responsive.w(52),
                  height: Responsive.w(52),
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: AppColors.cream,
                    shape: BoxShape.circle,
                  ),
                  child: AppLogo(size: Responsive.w(42)),
                ),
                SizedBox(width: Responsive.w(10)),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        controller.userName.isEmpty
                            ? 'नमस्कार 🙏'.tr
                            : 'नमस्कार, @name 🙏'
                                .trParams({'name': controller.userName}),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.subHeading.copyWith(
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        'तुमच्या भागातील मेस'.tr,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.caption.copyWith(
                          color: Colors.white.withValues(alpha: 0.82),
                        ),
                      ),
                    ],
                  ),
                ),
                const LanguageSwitcher(color: Colors.white),
                IconButton(
                  tooltip: 'सूचना'.tr,
                  onPressed: () => Get.toNamed(AppRoutes.notifications),
                  icon: const Icon(Icons.notifications_none_rounded),
                  color: Colors.white,
                ),
              ],
            ),
            SizedBox(height: Responsive.w(14)),
            Text(
              'घरगुती जेवण, तुमच्या जवळच्या मेसमधून'.tr,
              style: AppTextStyles.body.copyWith(color: Colors.white),
            ),
          ],
        ),
      );

  Widget _pincodeBar() => Panel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('मेस शोधा'.tr, style: AppTextStyles.cardTitle),
            SizedBox(height: Responsive.w(2)),
            Text(
              'पिनकोड टाकून तुमच्या भागातील मेस शोधा.'.tr,
              style: AppTextStyles.caption,
            ),
            SizedBox(height: Responsive.w(12)),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: controller.pincodeController,
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.search,
                    maxLength: 6,
                    style: AppTextStyles.body,
                    onSubmitted: (_) => controller.load(),
                    decoration: InputDecoration(
                      counterText: '',
                      hintText: 'पिनकोड'.tr,
                      prefixIcon: const Icon(
                        Icons.pin_drop_outlined,
                        color: AppColors.primaryOrange,
                      ),
                      filled: true,
                      fillColor: AppColors.cream,
                      contentPadding: EdgeInsets.symmetric(
                        vertical: Responsive.w(12),
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(Responsive.w(14)),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: Responsive.w(10)),
                SizedBox(
                  height: Responsive.w(50),
                  child: ElevatedButton(
                    onPressed: controller.load,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryGreen,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(Responsive.w(14)),
                      ),
                    ),
                    child: const Icon(Icons.search_rounded),
                  ),
                ),
              ],
            ),
          ],
        ),
      );

  Widget _messCard(MessModel m) {
    final location =
        [m.areaName, m.pincode].where((value) => value.isNotEmpty).join(' • ');
    final locationText = location.isNotEmpty ? location : m.address;

    return Panel(
      padding: EdgeInsets.all(Responsive.w(14)),
      margin: EdgeInsets.only(bottom: Responsive.w(12)),
      onTap: () => Get.toNamed(AppRoutes.messDetail, arguments: m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: Responsive.w(58),
                height: Responsive.w(58),
                decoration: BoxDecoration(
                  color: AppColors.cream,
                  borderRadius: BorderRadius.circular(Responsive.w(16)),
                ),
                child: const Icon(
                  Icons.restaurant_menu_rounded,
                  color: AppColors.primaryOrange,
                  size: 29,
                ),
              ),
              SizedBox(width: Responsive.w(12)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      m.messName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.cardTitle,
                    ),
                    if (m.ownerName.isNotEmpty) ...[
                      SizedBox(height: Responsive.w(3)),
                      Text(
                        'मावशी: @name'.trParams({'name': m.ownerName}),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.caption,
                      ),
                    ],
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: Responsive.w(16),
                color: AppColors.grey,
              ),
            ],
          ),
          if (locationText.isNotEmpty) ...[
            SizedBox(height: Responsive.w(12)),
            Row(
              children: [
                Icon(
                  Icons.location_on_outlined,
                  size: Responsive.w(17),
                  color: AppColors.primaryOrange,
                ),
                SizedBox(width: Responsive.w(5)),
                Expanded(
                  child: Text(
                    locationText,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.caption,
                  ),
                ),
              ],
            ),
          ],
          if (m.experienceYears > 0) ...[
            SizedBox(height: Responsive.w(10)),
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: Responsive.w(9),
                vertical: Responsive.w(4),
              ),
              decoration: BoxDecoration(
                color: AppColors.primaryGreen.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(Responsive.w(20)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.workspace_premium_outlined,
                    size: Responsive.w(15),
                    color: AppColors.primaryGreen,
                  ),
                  SizedBox(width: Responsive.w(5)),
                  Text(
                    '@years वर्षांचा अनुभव'.trParams({
                      'years': '${m.experienceYears}',
                    }),
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.primaryGreen,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ],
          SizedBox(height: Responsive.w(12)),
          const Divider(height: 1, color: AppColors.lightGrey),
          SizedBox(height: Responsive.w(10)),
          Row(
            children: [
              Text(
                'मेनू आणि प्लॅन पहा'.tr,
                style: AppTextStyles.link.copyWith(
                  color: AppColors.primaryGreen,
                ),
              ),
              const Spacer(),
              Icon(
                Icons.arrow_forward_rounded,
                size: Responsive.w(18),
                color: AppColors.primaryGreen,
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: AppColors.primaryGreen,
      onRefresh: controller.load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.symmetric(
            horizontal: Responsive.w(16), vertical: Responsive.w(12)),
        children: [
          _header(),
          SizedBox(height: Responsive.w(14)),
          _pincodeBar(),
          SizedBox(height: Responsive.w(18)),
          Row(
            children: [
              Expanded(
                child: Text('उपलब्ध मेस'.tr, style: AppTextStyles.subHeading),
              ),
              Obx(
                () => controller.isLoading.value
                    ? const SizedBox.shrink()
                    : Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: Responsive.w(10),
                          vertical: Responsive.w(5),
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primaryGreen.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(Responsive.w(20)),
                        ),
                        child: Text(
                          '@count पर्याय उपलब्ध'.trParams({
                            'count': '${controller.messes.length}',
                          }),
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.primaryGreen,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
              ),
            ],
          ),
          SizedBox(height: Responsive.w(10)),
          Obx(() {
            if (controller.isLoading.value) return const LoaderView();
            if (controller.errorMessage.value != null) {
              return ErrorView(
                  message: controller.errorMessage.value!,
                  code: controller.errorCode.value,
                  onRetry: controller.load);
            }
            if (controller.messes.isEmpty) {
              return EmptyView(text: 'या पिनकोडमध्ये अजून मेस उपलब्ध नाही'.tr);
            }
            return Column(children: controller.messes.map(_messCard).toList());
          }),
        ],
      ),
    );
  }
}

// =====================================================================
//  TAB 2 – my orders
// =====================================================================
class _OrdersTab extends GetView<CustomerOrdersController> {
  const _OrdersTab();

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: AppColors.primaryGreen,
      onRefresh: controller.load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.symmetric(
            horizontal: Responsive.w(16), vertical: Responsive.w(12)),
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Text('माझ्या ऑर्डर'.tr, style: AppTextStyles.heading),
              ),
              Obx(
                () => Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: Responsive.w(12),
                    vertical: Responsive.w(6),
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primaryGreen.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(Responsive.w(20)),
                  ),
                  child: Text(
                    '@count ऑर्डर दाखवत आहे'.trParams({
                      'count': '${controller.orders.length}',
                    }),
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.primaryGreen,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: Responsive.w(2)),
          Text(
            'सध्याच्या आणि आधीच्या ऑर्डर येथे पहा.'.tr,
            style: AppTextStyles.bodyGrey,
          ),
          SizedBox(height: Responsive.w(14)),
          SizedBox(
            height: Responsive.w(40),
            child: Obx(() => ListView(
                  scrollDirection: Axis.horizontal,
                  children: CustomerOrdersController.filters
                      .map((f) => Padding(
                            padding: EdgeInsets.only(right: Responsive.w(8)),
                            child: ChoiceChip(
                              label: Text(
                                  f == null ? 'सर्व'.tr : OrderStatus.label(f)),
                              selected: controller.filter.value == f,
                              selectedColor: AppColors.primaryGreen,
                              labelStyle: AppTextStyles.caption.copyWith(
                                  color: controller.filter.value == f
                                      ? Colors.white
                                      : AppColors.brown,
                                  fontWeight: FontWeight.w700),
                              onSelected: (_) => controller.setFilter(f),
                            ),
                          ))
                      .toList(),
                )),
          ),
          SizedBox(height: Responsive.w(12)),
          Obx(() {
            if (controller.isLoading.value) return const LoaderView();
            if (controller.errorMessage.value != null) {
              return ErrorView(
                  message: controller.errorMessage.value!,
                  code: controller.errorCode.value,
                  onRetry: controller.load);
            }
            if (controller.orders.isEmpty) {
              return EmptyView(emoji: '🧾', text: 'ऑर्डर सापडल्या नाहीत'.tr);
            }
            // return Column(
            //   children: controller.orders
            //       .map((o) => OrderCard(
            //             order: o,
            //             showMess: true,
            //             onTap: () =>
            //                 Get.toNamed(AppRoutes.orderDetail, arguments: o.id),
            //           ))
            //       .toList(),
            // );
            return Column(
              children: [
                ...controller.orders.map((o) => OrderCard(
                      order: o,
                      showMess: true,
                      onTap: () =>
                          Get.toNamed(AppRoutes.orderDetail, arguments: o.id),
                    )),
                PageBar(
                  page: controller.page.value,
                  totalPages: controller.totalPages.value,
                  onChanged: controller.setPage,
                ),
              ],
            );
          }),
        ],
      ),
    );
  }
}

// =====================================================================
//  TAB 3 – meal-plan subscriptions and pause history
// =====================================================================
class _SubscriptionsTab extends GetView<CustomerSubscriptionsController> {
  const _SubscriptionsTab();

  Future<void> _pickPauseDate(
      BuildContext context, SubscriptionModel subscription) async {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day + 1);
    final end = DateTime.tryParse(subscription.endDate);
    if (end == null || !end.isAfter(start)) return;

    final selected = await showDatePicker(
      context: context,
      initialDate: start,
      firstDate: start,
      lastDate: end,
      helpText: 'पॉजची तारीख निवडा'.tr,
      confirmText: 'पॉज करा'.tr,
      cancelText: 'रद्द करा'.tr,
    );
    if (selected == null) return;
    await controller.pause(subscription, DateHelper.api(selected));
  }

  Future<void> _chooseRenewalPayment(SubscriptionModel subscription) async {
    final paymentMethod = await Get.dialog<PaymentMethod>(
      AlertDialog(
        title: Text('नूतनीकरण पेमेंट प्रकार निवडा'.tr,
            style: AppTextStyles.subHeading),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CommonButton(
              text: PaymentMethod.online.label,
              icon: Icons.credit_card_rounded,
              onPressed: () =>
                  Get.back<PaymentMethod>(result: PaymentMethod.online),
            ),
            SizedBox(height: Responsive.w(8)),
            CommonButton(
              text: PaymentMethod.cod.label,
              icon: Icons.payments_outlined,
              isOutlined: true,
              onPressed: () =>
                  Get.back<PaymentMethod>(result: PaymentMethod.cod),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('रद्द करा'.tr),
          ),
        ],
      ),
    );
    if (paymentMethod != null) {
      await controller.renew(
        subscription,
        paymentMethod: paymentMethod,
      );
    }
  }

  void _showHistory(SubscriptionModel subscription) {
    Get.bottomSheet(
      SafeArea(
        child: Container(
          constraints: BoxConstraints(
              maxHeight: MediaQuery.of(Get.context!).size.height * 0.75),
          padding: EdgeInsets.all(Responsive.w(16)),
          decoration: const BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('पॉज इतिहास'.tr, style: AppTextStyles.heading),
                SizedBox(height: Responsive.w(10)),
                if (subscription.pauses.isEmpty)
                  EmptyView(text: 'अजून कोणतीही पॉज नाही'.tr)
                else
                  ...subscription.pauses.map((pause) => Panel(
                        margin: EdgeInsets.only(bottom: Responsive.w(8)),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(DateHelper.fromApi(pause.pauseStartDate),
                                style: AppTextStyles.cardTitle),
                            Text(
                              '@days दिवस • @status'.trParams({
                                'days': '${pause.pausedDays}',
                                'status': pause.status,
                              }),
                              style: AppTextStyles.caption,
                            ),
                          ],
                        ),
                      )),
              ],
            ),
          ),
        ),
      ),
      isScrollControlled: true,
    );
  }

  Widget _subscriptionCard(
      BuildContext context, SubscriptionModel subscription) {
    final messName =
        subscription.messName.isEmpty ? 'मेस'.tr : subscription.messName;
    final plan =
        subscription.plan.isEmpty ? '' : OrderPlan.labelFor(subscription.plan);
    final end = DateTime.tryParse(subscription.endDate);
    final daysUntilExpiry = subscription.daysUntilExpiry;
    final canSelectDate = subscription.canPause &&
        end != null &&
        end.isAfter(DateTime.now().add(const Duration(days: 1)));

    return Panel(
      margin: EdgeInsets.only(bottom: Responsive.w(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(messName, style: AppTextStyles.cardTitle)),
              Container(
                padding: EdgeInsets.symmetric(
                    horizontal: Responsive.w(8), vertical: Responsive.w(4)),
                decoration: BoxDecoration(
                  color: subscription.isActive
                      ? AppColors.primaryGreen.withValues(alpha: 0.10)
                      : AppColors.grey.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(Responsive.w(20)),
                ),
                child: Text(subscription.status,
                    style: AppTextStyles.caption.copyWith(
                        color: subscription.isActive
                            ? AppColors.primaryGreen
                            : AppColors.brown,
                        fontWeight: FontWeight.w700)),
              ),
            ],
          ),
          if (plan.isNotEmpty) ...[
            SizedBox(height: Responsive.w(6)),
            Text(plan, style: AppTextStyles.body),
          ],
          if (subscription.startDate.isNotEmpty &&
              subscription.endDate.isNotEmpty) ...[
            SizedBox(height: Responsive.w(4)),
            Text(
              '@start ते @end'.trParams({
                'start': DateHelper.fromApi(subscription.startDate),
                'end': DateHelper.fromApi(subscription.endDate),
              }),
              style: AppTextStyles.caption,
            ),
          ],
          if (daysUntilExpiry != null &&
              daysUntilExpiry >= 0 &&
              daysUntilExpiry <= 3) ...[
            SizedBox(height: Responsive.w(6)),
            Text(
              daysUntilExpiry == 0
                  ? 'ही सबस्क्रिप्शन आज संपेल.'.tr
                  : 'ही सबस्क्रिप्शन @days दिवसांत संपेल.'
                      .trParams({'days': '$daysUntilExpiry'}),
              style: AppTextStyles.caption.copyWith(
                color: AppColors.primaryOrange,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
          SizedBox(height: Responsive.w(10)),
          Column(
            children: [
              CommonButton(
                text: 'पॉज इतिहास'.tr,
                icon: Icons.history_rounded,
                isOutlined: true,
                onPressed: () => _showHistory(subscription),
              ),
              if (canSelectDate) ...[
                SizedBox(height: Responsive.w(8)),
                CommonButton(
                  text: 'एका दिवसासाठी पॉज'.tr,
                  icon: Icons.pause_rounded,
                  onPressed: () => _pickPauseDate(context, subscription),
                ),
              ],
            ],
          ),
          if (subscription.renewalAvailable) ...[
            SizedBox(height: Responsive.w(8)),
            CommonButton(
              text: 'नूतनीकरण करा'.tr,
              icon: Icons.autorenew_rounded,
              onPressed: () => _chooseRenewalPayment(subscription),
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: AppColors.primaryGreen,
      onRefresh: controller.load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.all(Responsive.w(16)),
        children: [
          Text('माझी सबस्क्रिप्शन'.tr, style: AppTextStyles.heading),
          SizedBox(height: Responsive.w(4)),
          Text('भोजन योजना आणि पॉज केलेल्या दिवसांचा इतिहास पहा.'.tr,
              style: AppTextStyles.bodyGrey),
          SizedBox(height: Responsive.w(14)),
          Obx(() {
            if (controller.isLoading.value) return const LoaderView();
            if (controller.errorMessage.value != null) {
              return ErrorView(
                  message: controller.errorMessage.value!,
                  code: controller.errorCode.value,
                  onRetry: controller.load);
            }
            if (controller.subscriptions.isEmpty) {
              return const EmptyView(
                  emoji: '🍱', text: 'सक्रिय सबस्क्रिप्शन नाही');
            }
            return Column(
              children: controller.subscriptions
                  .map((s) => _subscriptionCard(context, s))
                  .toList(),
            );
          }),
        ],
      ),
    );
  }
}

// =====================================================================
//  TAB 3 – profile
// =====================================================================
class _ProfileTab extends GetView<CustomerProfileController> {
  const _ProfileTab();

  Widget _profileHeader() => Container(
        width: double.infinity,
        padding: EdgeInsets.all(Responsive.w(18)),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.primaryGreen, Color(0xFF267A33)],
          ),
          borderRadius: BorderRadius.circular(Responsive.w(22)),
          boxShadow: [
            BoxShadow(
              color: AppColors.primaryGreen.withValues(alpha: 0.18),
              blurRadius: 16,
              offset: const Offset(0, 7),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: Responsive.w(58),
                  height: Responsive.w(58),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.16),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.5),
                    ),
                  ),
                  child: Icon(
                    Icons.person_rounded,
                    size: Responsive.w(34),
                    color: Colors.white,
                  ),
                ),
                const Spacer(),
                const LanguageSwitcher(color: Colors.white),
              ],
            ),
            SizedBox(height: Responsive.w(14)),
            ValueListenableBuilder<TextEditingValue>(
              valueListenable: controller.fullNameController,
              builder: (context, value, _) => Text(
                value.text.trim().isEmpty
                    ? 'माझी प्रोफाइल'.tr
                    : value.text.trim(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.subHeading.copyWith(
                  color: Colors.white,
                  fontSize: Responsive.sp(23),
                ),
              ),
            ),
            SizedBox(height: Responsive.w(2)),
            Text(
              'ग्राहक खाते'.tr,
              style: AppTextStyles.bodyGrey.copyWith(
                color: Colors.white.withValues(alpha: 0.82),
              ),
            ),
            SizedBox(height: Responsive.w(14)),
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: Responsive.w(12),
                vertical: Responsive.w(9),
              ),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(Responsive.w(12)),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.phone_rounded,
                    color: Colors.white,
                    size: 18,
                  ),
                  SizedBox(width: Responsive.w(8)),
                  Expanded(
                    child: Text(
                      'मोबाईल: @mobile'.trParams({'mobile': controller.mobile}),
                      style: AppTextStyles.body.copyWith(color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );

  Widget _formSection({
    required IconData icon,
    required String title,
    required List<Widget> children,
  }) =>
      Panel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: Responsive.w(38),
                  height: Responsive.w(38),
                  decoration: BoxDecoration(
                    color: AppColors.primaryGreen.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(Responsive.w(12)),
                  ),
                  child: Icon(
                    icon,
                    color: AppColors.primaryGreen,
                    size: Responsive.w(21),
                  ),
                ),
                SizedBox(width: Responsive.w(10)),
                Text(title, style: AppTextStyles.cardTitle),
              ],
            ),
            SizedBox(height: Responsive.w(14)),
            ...children,
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    final fieldGap = SizedBox(height: Responsive.w(12));
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(
          horizontal: Responsive.w(20), vertical: Responsive.w(12)),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: Responsive.contentWidth),
          child: Form(
            key: controller.formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _profileHeader(),
                SizedBox(height: Responsive.w(18)),
                Text(
                  'तुमची प्रोफाइल माहिती अद्ययावत ठेवा.'.tr,
                  style: AppTextStyles.bodyGrey,
                ),
                SizedBox(height: Responsive.w(14)),
                _formSection(
                  icon: Icons.person_outline_rounded,
                  title: 'वैयक्तिक माहिती'.tr,
                  children: [
                    CommonTextField(
                      label: 'पूर्ण नाव'.tr,
                      hint: 'पूर्ण नाव'.tr,
                      controller: controller.fullNameController,
                      prefixIcon: Icons.person_outline_rounded,
                      validator: (v) =>
                          Validators.minLength(v, 'पूर्ण नाव'.tr, 2),
                    ),
                    fieldGap,
                    CommonTextField(
                      label: 'ईमेल (ऐच्छिक)'.tr,
                      hint: 'name@example.com',
                      controller: controller.emailController,
                      prefixIcon: Icons.email_outlined,
                      keyboardType: TextInputType.emailAddress,
                      validator: Validators.optionalEmail,
                    ),
                  ],
                ),
                SizedBox(height: Responsive.w(14)),
                _formSection(
                  icon: Icons.location_on_outlined,
                  title: 'डिलिव्हरी पत्ता'.tr,
                  children: [
                    CommonTextField(
                      label: 'पत्ता'.tr,
                      hint: 'पत्ता'.tr,
                      controller: controller.addressController,
                      prefixIcon: Icons.home_outlined,
                      maxLines: 2,
                      validator: (v) => Validators.required(v, 'पत्ता'.tr),
                    ),
                    fieldGap,
                    CommonTextField(
                      label: 'परिसर / एरिया'.tr,
                      hint: 'परिसर'.tr,
                      controller: controller.areaNameController,
                      prefixIcon: Icons.map_outlined,
                      validator: (v) => Validators.required(v, 'परिसर'.tr),
                    ),
                    fieldGap,
                    CommonTextField(
                      label: 'पिनकोड'.tr,
                      hint: '४१६००१'.tr,
                      controller: controller.pincodeController,
                      prefixIcon: Icons.pin_drop_outlined,
                      keyboardType: TextInputType.number,
                      maxLength: 6,
                      textInputAction: TextInputAction.done,
                      validator: Validators.pincode,
                    ),
                  ],
                ),
                SizedBox(height: Responsive.w(20)),
                CommonButton(
                    text: 'सेव्ह करा'.tr,
                    icon: Icons.check_rounded,
                    onPressed: controller.save),
                SizedBox(height: Responsive.w(10)),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: controller.logout,
                    icon: const Icon(Icons.logout_rounded),
                    label: Text('लॉगआउट'.tr),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.error,
                      side: BorderSide(
                        color: AppColors.error.withValues(alpha: 0.45),
                      ),
                      padding: EdgeInsets.symmetric(
                        vertical: Responsive.w(13),
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(Responsive.w(14)),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
