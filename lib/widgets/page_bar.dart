import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../core/app_text_styles.dart';

/// Previous / Next buttons: each tap loads another 5 orders.
class PageBar extends StatelessWidget {
  final int page;
  final int totalPages;
  final ValueChanged<int> onChanged;

  const PageBar(
      {super.key,
      required this.page,
      required this.totalPages,
      required this.onChanged});

  @override
  Widget build(BuildContext context) {
    if (totalPages <= 1 && page <= 1) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          OutlinedButton(
            onPressed: page > 1 ? () => onChanged(page - 1) : null,
            child: Text('मागे'.tr),
          ),
          Text('$page / $totalPages', style: AppTextStyles.body),
          FilledButton(
            onPressed: page < totalPages ? () => onChanged(page + 1) : null,
            child: Text('पुढे'.tr),
          ),
        ],
      ),
    );
  }
}
