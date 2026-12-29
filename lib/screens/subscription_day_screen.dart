import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:mayechi_chav/widgets/app_loader.dart';
import '../core/app_colors.dart';
import '../core/app_text_styles.dart';
import '../core/constants/api_constants.dart';
import '../core/network/api_service.dart';
import '../core/responsive.dart';
import '../core/utils/app_snackbar.dart';
import '../core/utils/date_helper.dart';
import '../core/utils/json_helper.dart';
import '../widgets/common_button.dart';
import '../widgets/panel.dart';
import '../widgets/state_views.dart';

/// Day-wise subscription meals for the mess owner and the delivery partner.
class SubscriptionDayScreen extends StatefulWidget {
  final bool isDelivery;
  const SubscriptionDayScreen({super.key, required this.isDelivery});

  @override
  State<SubscriptionDayScreen> createState() => _SubscriptionDayScreenState();
}

class _SubscriptionDayScreenState extends State<SubscriptionDayScreen> {
  final ApiService _api = Get.find<ApiService>();
  DateTime _date = DateTime.now();
  List<Map<String, dynamic>> _rows = [];
  bool _loading = true;
  String? _error;
  int _request = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final request = ++_request;
    setState(() {
      _loading = true;
      _error = null;
    });
    final res = await _api.get<List<Map<String, dynamic>>>(
      widget.isDelivery
          ? ApiConstants.deliverySubscriptions
          : ApiConstants.mavshiSubscriptions,
      query: {'date': DateHelper.api(_date)},
      parser: (d) => J.list(d),
    );
    if (!mounted || request != _request) return;
    setState(() {
      _loading = false;
      _rows = res.isSuccess ? res.data! : [];
      _error = res.isSuccess ? null : res.message;
    });
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime.now().subtract(const Duration(days: 30)),
      lastDate: DateTime.now().add(const Duration(days: 60)),
    );
    if (picked == null || !mounted) return;
    _date = picked;
    _load();
  }

  Future<void> _deliver(String id) async {
    var pin = '';
    final ok = await Get.dialog<bool>(AlertDialog(
      title: Text('डिलिव्हरी PIN'.tr),
      content: TextField(
        autofocus: true,
        maxLength: 6,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        onChanged: (v) => pin = v,
      ),
      actions: [
        TextButton(
            onPressed: () => Get.back(result: false),
            child: Text('रद्द करा'.tr)),
        FilledButton(
            onPressed: () => Get.back(result: true),
            child: Text('पुष्टी करा'.tr)),
      ],
    ));
    if (ok != true || !mounted) return;
    if (pin.length != 6) {
      AppSnackbar.error('PIN ६ अंकांचा असावा'.tr);
      return;
    }
    final res = await _api.patch<bool>(
      ApiConstants.deliverySubscriptionDeliver(id),
      body: {'pin': pin},
      parser: (_) => true,
    );
    if (!res.isSuccess) {
      AppSnackbar.error(res.message, code: res.code);
      return;
    }
    AppSnackbar.success(res.message);
    if (mounted) _load();
  }

  Widget _card(Map<String, dynamic> r) {
    final status = J.str(r['dayStatus']);
    final label = status == 'PAUSED'
        ? 'पॉज'.tr
        : (status == 'DELIVERED' ? 'डिलिव्हर'.tr : 'बाकी'.tr);
    final pauses = (r['upcomingPauses'] as List? ?? [])
        .map((d) => DateHelper.fromApi('$d'))
        .join(', ');
    final items = J
        .list(r['items'])
        .map((i) => '${i['name']} x${i['quantity']}')
        .join(', ');
    return Panel(
      margin: EdgeInsets.only(bottom: Responsive.w(10)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Expanded(
                child: Text(J.str(r['customerName']),
                    style: AppTextStyles.cardTitle)),
            Text(label,
                style: AppTextStyles.label.copyWith(
                    color: status == 'PAUSED'
                        ? AppColors.primaryOrange
                        : AppColors.primaryGreen)),
          ]),
          Text(items, style: AppTextStyles.body),
          Text(
              '${J.str(r['deliveryTime'])} • ${J.str(r['plan'])} • '
              '${DateHelper.fromApi(J.str(r['startDate']))} - '
              '${DateHelper.fromApi(J.str(r['endDate']))}',
              style: AppTextStyles.caption),
          if (widget.isDelivery)
            Text('${J.str(r['address'])} • ${J.str(r['customerMobile'])}',
                style: AppTextStyles.caption),
          if (pauses.isNotEmpty)
            Text('पुढील पॉज: @dates'.trParams({'dates': pauses}),
                style: AppTextStyles.caption),
          if (widget.isDelivery && J.boolean(r['canDeliver'])) ...[
            if ((r['cashToCollect'] as num? ?? 0) > 0)
              Text(
                  'ग्राहकाकडून ₹@total घ्या (COD)'
                      .trParams({'total': '${r['cashToCollect']}'}),
                  style: AppTextStyles.label
                      .copyWith(color: AppColors.primaryOrange)),
            SizedBox(height: Responsive.w(8)),
            CommonButton(
              text: 'डिलिव्हर झाले'.tr,
              icon: Icons.check_circle_rounded,
              onPressed: () => _deliver(J.str(r['subscriptionId'])),
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    Responsive.init(context);
    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        backgroundColor: AppColors.primaryGreen,
        foregroundColor: Colors.white,
        title: Text('${'सबस्क्रिप्शन'.tr} • '
            '${DateHelper.fromApi(DateHelper.api(_date))}'),
        actions: [
          IconButton(
              onPressed: _pickDate,
              icon: const Icon(Icons.calendar_today_rounded)),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.all(Responsive.w(16)),
          children: [
            if (_loading)
              const LoaderView()
            else if (_error != null)
              ErrorView(message: _error!, onRetry: _load)
            else if (_rows.isEmpty)
              EmptyView(emoji: '📅', text: 'या तारखेला सबस्क्रिप्शन नाही'.tr)
            else
              ..._rows.map(_card),
          ],
        ),
      ),
    );
  }
}
