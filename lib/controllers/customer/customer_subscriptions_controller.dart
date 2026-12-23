import 'package:get/get.dart';
import '../../core/constants/app_enums.dart';
import '../../core/services/payment_service.dart';
import '../../core/utils/app_snackbar.dart';
import '../../core/utils/storage_service.dart';
import '../../model/subscription_model.dart';
import '../../repository/customer_repository.dart';
import '../../widgets/app_loader.dart';
import 'customer_orders_controller.dart';

class CustomerSubscriptionsController extends GetxController {
  final CustomerRepository _repo = Get.find<CustomerRepository>();
  final PaymentService _payment = Get.find<PaymentService>();

  final RxList<SubscriptionModel> subscriptions = <SubscriptionModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxnString errorMessage = RxnString();
  final RxnInt errorCode = RxnInt();

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    isLoading.value = true;
    errorMessage.value = null;
    errorCode.value = null;
    final res = await _repo.subscriptions();
    if (res.isSuccess) {
      subscriptions.assignAll(res.data!);
    } else {
      subscriptions.clear();
      errorMessage.value = res.message;
      errorCode.value = res.code;
    }
    isLoading.value = false;
  }

  Future<bool> pause(SubscriptionModel subscription, String date) async {
    final id =
        subscription.id.isNotEmpty ? subscription.id : subscription.orderId;
    if (id.isEmpty) {
      AppSnackbar.error('सबस्क्रिप्शन मिळाले नाही'.tr);
      return false;
    }
    AppLoader.show();
    final res = await _repo.pauseSubscription(id, date);
    await AppLoader.hide();
    if (!res.isSuccess) {
      AppSnackbar.error(res.message, code: res.code);
      return false;
    }
    AppSnackbar.success(res.message);
    await load();
    await refreshSubscription(id);
    return true;
  }

  Future<void> renew(
    SubscriptionModel subscription, {
    required PaymentMethod paymentMethod,
  }) async {
    if (!subscription.renewalAvailable) return;
    final id =
        subscription.id.isNotEmpty ? subscription.id : subscription.orderId;
    if (id.isEmpty) {
      AppSnackbar.error('सबस्क्रिप्शन मिळाले नाही'.tr);
      return;
    }

    AppLoader.show();
    final res = await _repo.renewSubscription(
      id,
      paymentMethod: paymentMethod.value,
    );
    await AppLoader.hide();
    if (!res.isSuccess) {
      AppSnackbar.error(res.message, code: res.code);
      return;
    }

    final renewal = res.data!;
    final razorpay = renewal.razorpay;
    if (razorpay == null) {
      if (renewal.order.paymentMethod == PaymentMethod.online.value &&
          renewal.order.paymentStatus != 'PAID') {
        AppSnackbar.error('नूतनीकरण पेमेंट तपशील उपलब्ध नाहीत'.tr);
        await _refreshAfterRenewal();
        return;
      }
      AppSnackbar.success('सबस्क्रिप्शन नूतनीकरण ऑर्डर दिली'.tr);
      await _refreshAfterRenewal();
      return;
    }

    final user = StorageService.user;
    final payment = await _payment.checkout(
      info: razorpay,
      name: user?.fullName ?? '',
      contact: user?.mobile ?? '',
      email: user?.email ?? '',
      description: 'सबस्क्रिप्शन नूतनीकरण'.tr,
    );
    if (!payment.success) {
      AppSnackbar.error(payment.message);
      await _refreshAfterRenewal();
      return;
    }

    AppLoader.show(message: 'पेमेंट तपासत आहोत...'.tr);
    final verification = await _repo.verifyPayment(
      orderId: renewal.order.id,
      razorpayOrderId: payment.orderId ?? razorpay.orderId,
      razorpayPaymentId: payment.paymentId ?? '',
      razorpaySignature: payment.signature ?? '',
    );
    await AppLoader.hide();
    if (verification.isSuccess) {
      AppSnackbar.success('नूतनीकरण पेमेंट यशस्वी'.tr);
    } else {
      AppSnackbar.error(verification.message, code: verification.code);
    }
    await _refreshAfterRenewal();
  }

  Future<void> _refreshAfterRenewal() async {
    await load();
    if (Get.isRegistered<CustomerOrdersController>()) {
      await Get.find<CustomerOrdersController>().load();
    }
  }

  Future<void> refreshSubscription(String id) async {
    final res = await _repo.subscription(id);
    if (!res.isSuccess) return;
    final index =
        subscriptions.indexWhere((s) => s.id == id || s.orderId == id);
    if (index >= 0) subscriptions[index] = res.data!;
  }
}
