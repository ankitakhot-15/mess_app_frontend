import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:get/get.dart';
import 'app/app_pages.dart';
import 'app/app_routes.dart';
import 'app/initial_binding.dart';
import 'core/app_colors.dart';
import 'core/localization/app_translations.dart';
import 'core/utils/storage_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await StorageService.init();
  runApp(const MayechiChavApp());
}

class MayechiChavApp extends StatelessWidget {
  const MayechiChavApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'मायेची चव'.tr,
      debugShowCheckedModeBanner: false,
      translations: AppTranslations(),
      locale: Locale(
        StorageService.languageCode,
        StorageService.languageCode == 'mr' ? 'IN' : 'US',
      ),
      fallbackLocale: const Locale('en', 'US'),
      supportedLocales: const [Locale('en', 'US'), Locale('mr', 'IN')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      initialBinding: InitialBinding(),
      initialRoute: AppRoutes.splash,
      getPages: AppPages.pages,
      defaultTransition: Transition.fadeIn,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: AppColors.cream,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primaryGreen,
          primary: AppColors.primaryGreen,
          secondary: AppColors.primaryOrange,
        ),
      ),
    );
  }
}
