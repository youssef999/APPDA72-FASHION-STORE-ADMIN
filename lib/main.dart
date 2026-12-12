import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'core/routes/app_binding.dart';
import 'core/routes/app_pages.dart';
import 'core/routes/app_routes.dart';
import 'core/theme/app_motion.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/controllers/auth_controller.dart';
import 'features/shell/controllers/shell_controller.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await GetStorage.init();
  await initializeDateFormatting('en');
  await Firebase.initializeApp(options: DefaultFirebaseOptions.web);
  AppBinding().dependencies();
  // The route guards read `isAdmin` synchronously, so the session is restored before the first frame.
  await Get.find<AuthController>().restoreSession();
  runApp(const AdminApp());
}

class AdminApp extends StatelessWidget {
  const AdminApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ShellController>(
      builder: (shell) => GetMaterialApp(
        title: 'APPDA 72 • Admin',
        debugShowCheckedModeBanner: false,
        textDirection: TextDirection.rtl,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: shell.themeMode,
        scrollBehavior: const _AdminScrollBehavior(),
        defaultTransition: AppMotion.pageTransition,
        transitionDuration: AppMotion.page,
        initialRoute: AppRoutes.dashboard,
        getPages: AppPages.pages,
        unknownRoute: AppPages.pages.first,
      ),
    );
  }
}

/// Mouse + trackpad drag on web so lists feel native and less “sticky”.
class _AdminScrollBehavior extends MaterialScrollBehavior {
  const _AdminScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.trackpad,
        PointerDeviceKind.stylus,
      };

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) {
    if (kIsWeb) return const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics());
    return super.getScrollPhysics(context);
  }
}
