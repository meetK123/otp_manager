import 'package:material_ui/material_ui.dart';

import 'core/theme/app_theme.dart';
import 'data/datasources/android_notification_source.dart';
import 'data/repositories/local_notification_repository.dart';
import 'presentation/controllers/digest_controller.dart';
import 'presentation/pages/home_shell.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final source = AndroidNotificationSource();
  final repo = LocalNotificationRepository(source);
  final controller = DigestController(repo)..init();

  runApp(OtpManagerApp(controller: controller));
}

class OtpManagerApp extends StatelessWidget {
  const OtpManagerApp({super.key, required this.controller});

  final DigestController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final scale = controller.settings.textScale;
        return MaterialApp(
          title: 'Digest & OTP Cleaner',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: ThemeMode.system,
          builder: (context, child) {
            final mq = MediaQuery.of(context);
            return MediaQuery(
              data: mq.copyWith(textScaler: TextScaler.linear(scale)),
              child: child ?? const SizedBox.shrink(),
            );
          },
          home: HomeShell(controller: controller),
        );
      },
    );
  }
}
