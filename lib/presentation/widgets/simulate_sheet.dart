import 'package:material_ui/material_ui.dart';

class SimulateSheet extends StatefulWidget {
  const SimulateSheet({super.key, required this.onSubmit});

  final Future<void> Function(String appName, String title, String body) onSubmit;

  @override
  State<SimulateSheet> createState() => _SimulateSheetState();
}

class _SimulateSheetState extends State<SimulateSheet> {
  final _appCtrl = TextEditingController(text: 'HDFC Bank');
  final _titleCtrl = TextEditingController(text: 'Login OTP');
  final _bodyCtrl = TextEditingController(
    text: 'Your one-time verification code is 482910. Valid for 10 mins.',
  );
  bool _sending = false;

  void _applyPreset(String app, String title, String body) {
    _appCtrl.text = app;
    _titleCtrl.text = title;
    _bodyCtrl.text = body;
  }

  @override
  void dispose() {
    _appCtrl.dispose();
    _titleCtrl.dispose();
    _bodyCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Local Notification Simulator',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              ActionChip(
                label: const Text('Bank OTP'),
                onPressed: () => _applyPreset(
                  'HDFC Bank',
                  'Verification OTP',
                  'Your OTP is 739104. Do not share with anyone.',
                ),
              ),
              ActionChip(
                label: const Text('Amazon Delivery'),
                onPressed: () => _applyPreset(
                  'Amazon',
                  'Out for delivery',
                  'Your package is arriving today. Tracking ID: TBA994812004123',
                ),
              ),
              ActionChip(
                label: const Text('Promo Spam'),
                onPressed: () => _applyPreset(
                  'MegaShop',
                  'FLASH SALE 70% OFF',
                  'Hurry! Limited time cashback coupon. Shop now!',
                ),
              ),
              ActionChip(
                label: const Text('Bank Alert'),
                onPressed: () => _applyPreset(
                  'ICICI Bank',
                  'UPI Payment',
                  'Rs. 450.00 debited from your account via UPI.',
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _appCtrl,
            decoration: const InputDecoration(
              labelText: 'App Name',
              border: OutlineInputBorder(),
              isDense: true,
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _titleCtrl,
            decoration: const InputDecoration(
              labelText: 'Notification Title',
              border: OutlineInputBorder(),
              isDense: true,
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _bodyCtrl,
            maxLines: 2,
            decoration: const InputDecoration(
              labelText: 'Notification Body',
              border: OutlineInputBorder(),
              isDense: true,
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: _sending
                  ? null
                  : () async {
                      setState(() => _sending = true);
                      await widget.onSubmit(
                        _appCtrl.text.trim(),
                        _titleCtrl.text.trim(),
                        _bodyCtrl.text.trim(),
                      );
                      if (context.mounted) Navigator.pop(context);
                    },
              icon: const Icon(Icons.bolt_rounded),
              label: const Text('Run Local Filter'),
            ),
          ),
        ],
      ),
    );
  }
}
