import 'package:flutter/material.dart';

import '../core/config/api_config.dart';
import '../core/config/api_connection_service.dart';
import '../core/theme/app_theme.dart';

class ApiConfigScreen extends StatefulWidget {
  const ApiConfigScreen({super.key});

  @override
  State<ApiConfigScreen> createState() => _ApiConfigScreenState();
}

class _ApiConfigScreenState extends State<ApiConfigScreen> {
  final TextEditingController _urlController = TextEditingController(
    text: ApiConfig.backendBaseUrl,
  );

  late List<IntegrationStatus> _statuses;
  bool _checking = false;

  @override
  void initState() {
    super.initState();
    _statuses = ApiConnectionService.buildStaticStatuses();
  }

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  Future<void> _runChecks() async {
    setState(() => _checking = true);
    final results = await ApiConnectionService.checkAllConnections(
      backendOverride: _urlController.text.trim(),
    );
    if (!mounted) return;
    setState(() {
      _statuses = results;
      _checking = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final status = context.statusColors;

    return Scaffold(
      appBar: AppBar(title: const Text('API & Integrations')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
          children: <Widget>[
            Card(
              color: colors.primaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Icon(
                      Icons.shield_outlined,
                      color: colors.onPrimaryContainer,
                      size: 22,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            'Security-first configuration',
                            style: theme.textTheme.titleSmall?.copyWith(
                              color: colors.onPrimaryContainer,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            'Only public identifiers belong in this app. MongoDB URIs, AI provider keys, and Cloudinary/Firebase admin secrets stay strictly on your backend.',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.onPrimaryContainer,
                              height: 1.35,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Text(
                      'Test Backend URL (Optional)',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Production builds pass API_BASE_URL via --dart-define-from-file. You can also enter an HTTPS URL here to test /api/health.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _urlController,
                      keyboardType: TextInputType.url,
                      autocorrect: false,
                      decoration: const InputDecoration(
                        labelText: 'Backend HTTPS URL',
                        hintText: 'https://api.your-domain.com',
                        prefixIcon: Icon(Icons.link_rounded),
                      ),
                    ),
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      onPressed: _checking ? null : _runChecks,
                      icon: _checking
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.network_check_rounded),
                      label: Text(
                        _checking ? 'Checking...' : 'Check Connections',
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Integration Status',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 10),
            ..._statuses.map((item) {
              final (Color fg, Color bg, IconData icon) = switch (item.state) {
                IntegrationState.reachable => (
                    status.normal,
                    status.normalContainer,
                    Icons.check_circle_outline_rounded,
                  ),
                IntegrationState.configured => (
                    colors.primary,
                    colors.primaryContainer,
                    Icons.settings_ethernet_rounded,
                  ),
                IntegrationState.unreachable => (
                    status.urgent,
                    status.urgentContainer,
                    Icons.error_outline_rounded,
                  ),
                IntegrationState.notConfigured => (
                    status.watch,
                    status.watchContainer,
                    Icons.cloud_off_outlined,
                  ),
              };

              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Expanded(
                              child: Text(
                                item.title,
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: bg,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  Icon(icon, size: 13, color: fg),
                                  const SizedBox(width: 4),
                                  Text(
                                    item.state.label,
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: fg,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          item.description,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          item.detail,
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w600,
                            height: 1.35,
                          ),
                        ),
                        if (item.endpointPreview != null) ...<Widget>[
                          const SizedBox(height: 6),
                          SelectableText(
                            item.endpointPreview!,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: colors.primary,
                              fontFamily: 'monospace',
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              );
            }),
            const SizedBox(height: 8),
            Text(
              'Note: All existing CatChat features (Decode guides, Daily Tracker, Wellness Alerts, and DIY Enrichment) work completely offline even when cloud integrations are not configured.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
                height: 1.4,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
