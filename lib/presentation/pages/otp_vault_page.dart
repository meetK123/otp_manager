import 'package:material_ui/material_ui.dart';

import '../controllers/digest_controller.dart';
import '../widgets/notification_card.dart';

class OtpVaultPage extends StatelessWidget {
  const OtpVaultPage({super.key, required this.controller});

  final DigestController controller;

  @override
  Widget build(BuildContext context) {
    final otps = controller.otpItems;
    final now = controller.now;
    final expiredCount =
        otps.where((i) => !i.isCleaned && i.isExpiredAt(now)).length;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Row(
            children: [
              Text(
                'OTP Auto-Vault',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
              const Spacer(),
              FilledButton.tonalIcon(
                onPressed: expiredCount == 0
                    ? null
                    : () async {
                        final count = await controller.cleanExpiredOtps();
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Cleaned $count expired OTP(s)'),
                            ),
                          );
                        }
                      },
                icon: const Icon(Icons.cleaning_services_outlined, size: 18),
                label: Text('Clean Expired ($expiredCount)'),
              ),
            ],
          ),
        ),
        Expanded(
          child: otps.isEmpty
              ? Center(
                  child: Text(
                    'No OTPs captured yet',
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.only(bottom: 88),
                  itemCount: otps.length,
                  itemBuilder: (context, index) {
                    final item = otps[index];
                    return NotificationCard(
                      item: item,
                      now: now,
                      onCopy: item.extractedCode == null
                          ? null
                          : () {
                              controller.copyCode(item.extractedCode!);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Copied OTP ${item.extractedCode}',
                                  ),
                                ),
                              );
                            },
                      onDelete: () => controller.deleteItem(item.id),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
