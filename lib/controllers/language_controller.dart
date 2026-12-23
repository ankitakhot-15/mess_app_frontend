import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../core/utils/storage_service.dart';

class LanguageController extends GetxController {
  Future<void> setLanguage(String languageCode) async {
    if (languageCode != 'en' && languageCode != 'mr') {
      throw ArgumentError.value(
          languageCode, 'languageCode', 'Unsupported language');
    }

    await Get.updateLocale(
      Locale(languageCode, languageCode == 'mr' ? 'IN' : 'US'),
    );
    await StorageService.saveLanguageCode(languageCode);
  }
}
