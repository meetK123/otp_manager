import 'package:material_ui/material_ui.dart';

import '../controllers/digest_controller.dart';
import '../widgets/settings_chips_card.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key, required this.controller});

  final DigestController controller;

  @override
  Widget build(BuildContext context) {
    final settings = controller.settings;
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final enabled = controller.listenerEnabled;
    final statusFg =
        enabled ? scheme.onSecondaryContainer : scheme.onErrorContainer;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
      children: [
        Card.filled(
          color: enabled ? scheme.secondaryContainer : scheme.errorContainer,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Icon(
                  enabled
                      ? Icons.verified_user_outlined
                      : Icons.warning_amber_rounded,
                  color: statusFg,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        enabled
                            ? 'Notification Access Active'
                            : 'Notification Access Disabled',
                        style: textTheme.titleSmall?.copyWith(
                          color: statusFg,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '100% local · Zero internet permission',
                        style: textTheme.bodySmall?.copyWith(
                          color: statusFg.withValues(alpha: 0.85),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                FilledButton.tonal(
                  onPressed: controller.openListenerSettings,
                  child: Text(enabled ? 'Manage' : 'Enable'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card.filled(
          child: Column(
            children: [
              SwitchListTile(
                secondary: const Icon(Icons.content_copy_rounded),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                title: const Text('Auto-copy OTPs'),
                subtitle: const Text(
                  'Copy detected OTP codes to clipboard automatically',
                ),
                value: settings.autoCopyOtp,
                onChanged: (v) => controller.updateSettings(
                  settings.copyWith(autoCopyOtp: v),
                ),
              ),
              const Divider(height: 1, indent: 16, endIndent: 16),
              SwitchListTile(
                secondary: const Icon(Icons.timer_off_outlined),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                title: const Text('Auto-clean expired OTPs'),
                subtitle: const Text('Dismiss OTP notifications after expiry'),
                value: settings.autoCleanExpiredOtp,
                onChanged: (v) => controller.updateSettings(
                  settings.copyWith(autoCleanExpiredOtp: v),
                ),
              ),
              const Divider(height: 1, indent: 16, endIndent: 16),
              SwitchListTile(
                secondary: const Icon(Icons.cleaning_services_outlined),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                title: const Text('Auto-clean promotional spam'),
                subtitle: const Text('Dismiss sales, coupons, and promo alerts'),
                value: settings.autoCleanPromo,
                onChanged: (v) => controller.updateSettings(
                  settings.copyWith(autoCleanPromo: v),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SettingsChipsCard<int>(
          icon: Icons.schedule_outlined,
          title: 'OTP Expiry Window',
          subtitle: 'Auto-dismiss OTPs after ${settings.otpExpiryMinutes} minutes',
          options: const [3, 5, 10, 15, 30],
          selected: settings.otpExpiryMinutes,
          labelBuilder: (m) => '${m}m',
          onSelected: (m) => controller.updateSettings(
            settings.copyWith(otpExpiryMinutes: m),
          ),
        ),
        const SizedBox(height: 12),
        SettingsChipsCard<double>(
          icon: Icons.text_fields_rounded,
          title: 'Text Size',
          subtitle: 'App text scale: ${(settings.textScale * 100).round()}%',
          options: const [0.85, 1.0, 1.15, 1.3],
          selected: settings.textScale,
          labelBuilder: (s) => switch (s) {
            0.85 => 'Small',
            1.0 => 'Default',
            1.15 => 'Large',
            _ => 'XL',
          },
          onSelected: (s) => controller.updateSettings(
            settings.copyWith(textScale: s),
          ),
        ),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          onPressed: () async {
            await controller.clearAll();
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Cleared all local notification history'),
                ),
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
