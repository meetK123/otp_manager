import 'package:material_ui/material_ui.dart';

import '../../domain/entities/app_rule.dart';
import '../controllers/digest_controller.dart';

class AppRulesPage extends StatefulWidget {
  const AppRulesPage({super.key, required this.controller});

  final DigestController controller;

  @override
  State<AppRulesPage> createState() => _AppRulesPageState();
}

class _AppRulesPageState extends State<AppRulesPage> {
  String _query = '';

  @override
  void initState() {
    super.initState();
    if (widget.controller.installedApps.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          widget.controller.loadInstalledApps();
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final apps = widget.controller.installedApps.where((app) {
      if (_query.isEmpty) return true;
      final q = _query.toLowerCase();
      return app.appName.toLowerCase().contains(q) ||
          app.packageName.toLowerCase().contains(q);
    }).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: SearchBar(
            hintText: 'Search installed apps...',
            leading: const Icon(Icons.search_rounded),
            elevation: const WidgetStatePropertyAll(0),
            onChanged: (v) => setState(() => _query = v),
          ),
        ),
        Expanded(
          child: widget.controller.loadingApps
              ? const Center(child: CircularProgressIndicator())
              : apps.isEmpty
                  ? Center(
                      child: Text(
                        'No matching apps found',
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.only(bottom: 88),
                      itemCount: apps.length,
                      itemBuilder: (context, index) {
                        final app = apps[index];
                        return _AppRuleTile(
                          key: ValueKey(app.packageName),
                          app: app,
                          onChanged: (rule) => widget.controller.setAppRule(
                            app.packageName,
                            rule,
                          ),
                        );
                      },
                    ),
        ),
      ],
    );
  }
}

class _AppRuleTile extends StatelessWidget {
  const _AppRuleTile({super.key, required this.app, required this.onChanged});

  final InstalledAppInfo app;
  final ValueChanged<AppRuleMode> onChanged;

  @override
  Widget build(BuildContext context) {
    final bytes = app.iconBytes;
    return Card.filled(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: bytes != null && bytes.isNotEmpty
                      ? Image.memory(
                          bytes,
                          width: 36,
                          height: 36,
                          fit: BoxFit.cover,
                          gaplessPlayback: true,
                        )
                      : const Icon(Icons.apps_rounded, size: 36),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        app.appName,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        app.packageName,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurfaceVariant,
                            ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: SegmentedButton<AppRuleMode>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(
                    value: AppRuleMode.normal,
                    label: Text('Normal'),
                  ),
                  ButtonSegment(
                    value: AppRuleMode.digest,
                    label: Text('Digest'),
                  ),
                  ButtonSegment(
                    value: AppRuleMode.autoclean,
                    label: Text('Auto-Clean'),
                  ),
                ],
                selected: {app.rule},
                onSelectionChanged: (set) => onChanged(set.first),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
