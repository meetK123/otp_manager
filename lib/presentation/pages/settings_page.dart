import 'package:material_ui/material_ui.dart';

import '../controllers/digest_controller.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key, required this.controller});

  final DigestController controller;

  @override
  Widget build(BuildContext context) {
    final settings = controller.settings;
    final scheme = Theme.of(context).colorScheme;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
      children: [
        Card.filled(
          color: controller.listenerEnabled
              ? scheme.secondaryContainer
              : scheme.errorContainer,
          child: ListTile(
            leading: Icon(
              controller.listenerEnabled
                  ? Icons.verified_user_outlined
                  : Icons.warning_amber_rounded,
            ),
            title: Text(
              controller.listenerEnabled
                  ? 'Notification Access Active'
                  : 'Notification Access Disabled',
            ),
            subtitle: const Text('100% local processing · Zero internet permission'),
            trailing: FilledButton.tonal(
              onPressed: controller.openListenerSettings,
              child: Text(controller.listenerEnabled ? 'Manage' : 'Enable'),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card.filled(
          child: Column(
            children: [
              SwitchListTile(
                title: const Text('Auto-copy OTPs'),
                subtitle: const Text(
                  'Automatically copy detected OTP codes to clipboard',
                ),
                value: settings.autoCopyOtp,
                onChanged: (v) => controller.updateSettings(
                  settings.copyWith(autoCopyOtp: v),
                ),
              ),
              const Divider(height: 1),
              SwitchListTile(
                title: const Text('Auto-clean expired OTPs'),
                subtitle: const Text(
                  'Dismiss OTP notifications after they expire',
                ),
                value: settings.autoCleanExpiredOtp,
                onChanged: (v) => controller.updateSettings(
                  settings.copyWith(autoCleanExpiredOtp: v),
                ),
              ),
              const Divider(height: 1),
              SwitchListTile(
                title: const Text('Auto-clean promotional spam'),
                subtitle: const Text(
                  'Automatically dismiss sales, coupons, and promo alerts',
                ),
                value: settings.autoCleanPromo,
                onChanged: (v) => controller.updateSettings(
                  settings.copyWith(autoCleanPromo: v),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Card.filled(
          child: ListTile(
            title: const Text('OTP Expiry Window'),
            subtitle: Text('Mark OTPs expired after ${settings.otpExpiryMinutes} minutes'),
            trailing: DropdownButton<int>(
              value: settings.otpExpiryMinutes,
              underline: const SizedBox.shrink(),
              items: const [
                DropdownMenuItem(value: 3, child: Text('3 min')),
                DropdownMenuItem(value: 5, child: Text('5 min')),
                DropdownMenuItem(value: 10, child: Text('10 min')),
                DropdownMenuItem(value: 15, child: Text('15 min')),
                DropdownMenuItem(value: 30, child: Text('30 min')),
              ],
              onChanged: (v) {
                if (v != null) {
                  controller.updateSettings(
                    settings.copyWith(otpExpiryMinutes: v),
                  );
                }
              },
            ),
          ),
        ),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          onPressed: () async {
            await controller.clearAll();
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Cleared all local notification history')),
              );
            }
          },
          icon: const Icon(Icons.delete_sweep_outlined),
          label: const Text('Clear Local History'),
        ),
      ],
    );
  }
}
