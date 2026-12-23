import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/language_controller.dart';

class LanguageSwitcher extends StatelessWidget {
  const LanguageSwitcher({super.key, this.color});

  final Color? color;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      tooltip: 'भाषा बदला'.tr,
      icon: Icon(Icons.language_rounded, color: color),
      onSelected: Get.find<LanguageController>().setLanguage,
      itemBuilder: (context) => const [
        PopupMenuItem(value: 'en', child: Text('English')),
        PopupMenuItem(value: 'mr', child: Text('मराठी')),
      ],
    );
  }
}
