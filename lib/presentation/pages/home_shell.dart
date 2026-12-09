import 'package:material_ui/material_ui.dart';

import '../controllers/digest_controller.dart';
import '../widgets/permission_banner.dart';
import '../widgets/simulate_sheet.dart';
import 'app_rules_page.dart';
import 'deliveries_page.dart';
import 'digest_page.dart';
import 'otp_vault_page.dart';
import 'settings_page.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key, required this.controller});

  final DigestController controller;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> with WidgetsBindingObserver {
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      widget.controller.refreshPermission();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  void _openSimulator() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => SimulateSheet(
        onSubmit: (app, title, body) async {
          final created = await widget.controller.simulate(
            appName: app,
            title: title,
            body: body,
          );
          if (!mounted) return;
          final msg = created.extractedCode != null
              ? 'Classified as ${created.category.label} · ${created.extractedCode}'
              : 'Classified as ${created.category.label}';
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(msg)),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final pages = [
          DigestPage(controller: widget.controller),
          OtpVaultPage(controller: widget.controller),
          AppRulesPage(controller: widget.controller),
          DeliveriesPage(controller: widget.controller),
          SettingsPage(controller: widget.controller),
        ];

        return Scaffold(
          appBar: AppBar(
            title: const Text('Digest & OTP Cleaner'),
            actions: [
              IconButton(
                onPressed: widget.controller.refreshAll,
                icon: const Icon(Icons.refresh_rounded),
                tooltip: 'Refresh',
              ),
            ],
          ),
          body: widget.controller.loading
              ? const Center(child: CircularProgressIndicator())
              : Column(
                  children: [
                    if (!widget.controller.listenerEnabled)
                      PermissionBanner(
                        onEnable: widget.controller.openListenerSettings,
                      ),
                    Expanded(child: pages[_selectedIndex]),
                  ],
                ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: _openSimulator,
            icon: const Icon(Icons.science_outlined),
            label: const Text('Test Filter'),
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _selectedIndex,
            onDestinationSelected: (i) => setState(() => _selectedIndex = i),
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.summarize_outlined),
                selectedIcon: Icon(Icons.summarize),
                label: 'Digest',
              ),
              NavigationDestination(
                icon: Icon(Icons.password_outlined),
                selectedIcon: Icon(Icons.password),
                label: 'OTPs',
              ),
              NavigationDestination(
                icon: Icon(Icons.apps_outlined),
                selectedIcon: Icon(Icons.apps),
                label: 'Apps',
              ),
              NavigationDestination(
                icon: Icon(Icons.local_shipping_outlined),
                selectedIcon: Icon(Icons.local_shipping),
                label: 'Deliveries',
              ),
              NavigationDestination(
                icon: Icon(Icons.tune_outlined),
                selectedIcon: Icon(Icons.tune),
                label: 'Settings',
              ),
            ],
          ),
        );
      },
    );
  }
}
