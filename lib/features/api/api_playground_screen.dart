import 'dart:convert';

import 'package:flutter/material.dart';

import '../../core/automation/test_id.dart';
import '../../core/di/app_scope.dart';
import '../../core/routing/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/common_widgets.dart';
import '../../data/network/api_models.dart';
import '../../data/network/mock_backend.dart';

class _Preset {
  const _Preset(this.id, this.label, this.method, this.path, {this.body});

  final String id;
  final String label;
  final HttpMethod method;
  final String path;
  final Map<String, dynamic>? body;

  ApiRequest toRequest(Map<String, dynamic>? overrideBody) {
    final uri = Uri.parse(path);
    return ApiRequest(
      method,
      uri.path,
      query: uri.queryParameters,
      body: method == HttpMethod.get ? null : overrideBody ?? body,
    );
  }
}

const _presets = [
  _Preset(
    'list_users',
    'List users (paged)',
    HttpMethod.get,
    '/users?page=1&limit=5',
  ),
  _Preset('get_user', 'Get user #1', HttpMethod.get, '/users/1'),
  _Preset(
    'user_not_found',
    'Get user #999 (404)',
    HttpMethod.get,
    '/users/999',
  ),
  _Preset('products', 'List products', HttpMethod.get, '/products'),
  _Preset(
    'login_ok',
    'Login (valid)',
    HttpMethod.post,
    '/auth/login',
    body: {
      'email': 'tester@automation.com',
      'password': MockBackend.defaultPassword,
    },
  ),
  _Preset(
    'login_bad',
    'Login (invalid)',
    HttpMethod.post,
    '/auth/login',
    body: {'email': 'tester@automation.com', 'password': 'wrong'},
  ),
  _Preset(
    'echo',
    'Echo body',
    HttpMethod.post,
    '/echo',
    body: {'message': 'Hello Appium', 'count': 3},
  ),
  _Preset('status_201', 'Status 201', HttpMethod.get, '/status/201'),
  _Preset('status_401', 'Status 401', HttpMethod.get, '/status/401'),
  _Preset('status_429', 'Status 429', HttpMethod.get, '/status/429'),
  _Preset('status_503', 'Status 503', HttpMethod.get, '/status/503'),
  _Preset('slow', 'Slow endpoint (+5 s)', HttpMethod.get, '/delay/5'),
];

/// Send mocked HTTP requests and inspect status, latency and JSON body.
class ApiPlaygroundScreen extends StatefulWidget {
  const ApiPlaygroundScreen({super.key});

  @override
  State<ApiPlaygroundScreen> createState() => _ApiPlaygroundScreenState();
}

class _ApiPlaygroundScreenState extends State<ApiPlaygroundScreen> {
  final _bodyController = TextEditingController();
  _Preset _preset = _presets.first;
  bool _isSending = false;
  ApiResponse? _response;
  String? _bodyError;

  @override
  void dispose() {
    _bodyController.dispose();
    super.dispose();
  }

  void _selectPreset(_Preset preset) {
    setState(() {
      _preset = preset;
      _bodyError = null;
      _bodyController.text = preset.body == null
          ? ''
          : const JsonEncoder.withIndent('  ').convert(preset.body);
    });
  }

  Future<void> _send() async {
    FocusScope.of(context).unfocus();
    Map<String, dynamic>? body;
    if (_preset.method != HttpMethod.get && _bodyController.text.isNotEmpty) {
      try {
        body = jsonDecode(_bodyController.text) as Map<String, dynamic>;
      } on FormatException catch (e) {
        setState(() => _bodyError = 'Invalid JSON: ${e.message}');
        return;
      } on TypeError {
        setState(() => _bodyError = 'Body must be a JSON object');
        return;
      }
    }
    setState(() {
      _isSending = true;
      _bodyError = null;
      _response = null;
    });
    final response = await context.services.backend.send(
      _preset.toRequest(body),
    );
    if (!mounted) return;
    setState(() {
      _isSending = false;
      _response = response;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('API Requests'),
        actions: [
          IconButton(
            tooltip: 'Request log',
            icon: const Icon(Icons.history),
            onPressed: () => showModalBottomSheet<void>(
              context: context,
              isScrollControlled: true,
              showDragHandle: true,
              builder: (_) => const _RequestLogSheet(),
            ),
          ).actionId('api_log_button'),
        ],
      ),
      body: SingleChildScrollView(
        padding: Gaps.pagePadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const _NetworkSettings(),
            const SizedBox(height: Gaps.md),
            _requestCard(),
            const SizedBox(height: Gaps.md),
            _responseCard(),
            const SizedBox(height: Gaps.md),
            OutlinedButton.icon(
              onPressed: () => Navigator.of(context).pushNamed(AppRoutes.users),
              icon: const Icon(Icons.people_outline),
              label: const Text('Open users directory (CRUD demo)'),
            ).actionId('api_users_screen_button'),
            const SizedBox(height: Gaps.xl),
          ],
        ),
      ),
    );
  }

  Widget _requestCard() {
    final hasBody = _preset.method != HttpMethod.get;
    return SectionCard(
      title: 'Request',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DropdownButtonFormField<_Preset>(
            initialValue: _preset,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Endpoint'),
            items: [
              for (final preset in _presets)
                DropdownMenuItem(
                  value: preset,
                  child: Text(preset.label)
                      .testId('api_endpoint_option_${preset.id}'),
                ),
            ],
            selectedItemBuilder: (context) => [
              for (final preset in _presets) Text(preset.label),
            ],
            onChanged: (preset) => _selectPreset(preset!),
          ).actionId('api_endpoint_dropdown'),
          const SizedBox(height: Gaps.sm),
          Text(
            '${_preset.method.label} ${_preset.path}',
            style: const TextStyle(fontFamily: 'monospace'),
          ).testId('api_request_line'),
          if (hasBody) ...[
            const SizedBox(height: Gaps.md),
            TextField(
              controller: _bodyController,
              minLines: 3,
              maxLines: 8,
              style: const TextStyle(fontFamily: 'monospace', fontSize: 13),
              decoration: InputDecoration(
                labelText: 'JSON body',
                alignLabelWithHint: true,
                errorText: _bodyError,
              ),
            ).testId('api_body_input'),
          ],
          const SizedBox(height: Gaps.md),
          LoadingButton(
            id: 'api_send_button',
            label: 'Send request',
            icon: Icons.send,
            isLoading: _isSending,
            onPressed: _send,
          ),
        ],
      ),
    );
  }

  Widget _responseCard() {
    final response = _response;
    final scheme = Theme.of(context).colorScheme;
    return SectionCard(
      title: 'Response',
      id: 'api_response_card',
      child: switch ((response, _isSending)) {
        (_, true) => const Padding(
          padding: EdgeInsets.all(Gaps.md),
          child: Center(
            child: CircularProgressIndicator(semanticsLabel: 'Waiting'),
          ),
        ).testId('api_response_loading'),
        (null, _) => const Text(
          'Send a request to see the response',
        ).testId('api_response_placeholder'),
        (final ApiResponse r, _) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Chip(
                  backgroundColor: r.isSuccess
                      ? context.palette.successContainer
                      : scheme.errorContainer,
                  label: Text(r.statusLine).testId('api_response_status'),
                ),
                const Spacer(),
                Text('${r.latency.inMilliseconds} ms')
                    .testId('api_response_time'),
              ],
            ),
            const SizedBox(height: Gaps.sm),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                r.prettyBody,
                style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
              ).testId('api_response_body'),
            ),
          ],
        ),
      },
    );
  }
}

class _NetworkSettings extends StatelessWidget {
  const _NetworkSettings();

  @override
  Widget build(BuildContext context) {
    final backend = context.services.backend;
    return ListenableBuilder(
      listenable: backend,
      builder: (context, _) => Card(
        clipBehavior: Clip.antiAlias,
        child: ExpansionTile(
          leading: const Icon(Icons.tune),
          title: const Text('Network conditions'),
          subtitle: Text(
            backend.offline
                ? 'Offline'
                : backend.randomLatency
                ? 'Random latency 0.5-5 s'
                : 'Latency ${backend.baseLatencyMs} ms',
          ).testId('api_network_summary'),
          childrenPadding: const EdgeInsets.symmetric(horizontal: Gaps.md),
          children: [
            const Text('Applies to every request in the app.'),
            Slider(
              value: backend.baseLatencyMs.toDouble(),
              max: 5000,
              divisions: 20,
              label: '${backend.baseLatencyMs} ms',
              onChanged: backend.randomLatency
                  ? null
                  : (v) => backend.baseLatencyMs = v.round(),
            ).testId('api_latency_slider'),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Random latency'),
              value: backend.randomLatency,
              onChanged: (v) => backend.randomLatency = v,
            ).actionId('api_random_latency_switch'),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Force server error (500)'),
              value: backend.forceServerError,
              onChanged: (v) => backend.forceServerError = v,
            ).actionId('api_force_error_switch'),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Offline mode'),
              value: backend.offline,
              onChanged: (v) => backend.offline = v,
            ).actionId('api_offline_switch'),
          ],
        ),
      ),
    );
  }
}

class _RequestLogSheet extends StatelessWidget {
  const _RequestLogSheet();

  @override
  Widget build(BuildContext context) {
    final backend = context.services.backend;
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.6,
      maxChildSize: 0.95,
      builder: (context, scrollController) => ListenableBuilder(
        listenable: backend,
        builder: (context, _) {
          final log = backend.log;
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: Gaps.md),
                child: Row(
                  children: [
                    Text(
                      'Request log (${log.length})',
                      style: Theme.of(context).textTheme.titleMedium,
                    ).testId('api_log_title'),
                    const Spacer(),
                    TextButton(
                      onPressed: log.isEmpty ? null : backend.clearLog,
                      child: const Text('Clear'),
                    ).actionId('api_log_clear_button'),
                  ],
                ),
              ),
              Expanded(
                child: log.isEmpty
                    ? Center(
                        child: const Text('No requests yet')
                            .testId('api_log_empty'),
                      )
                    : ListView.builder(
                        controller: scrollController,
                        itemCount: log.length,
                        itemBuilder: (context, index) {
                          final entry = log[index];
                          return ListTile(
                            dense: true,
                            leading: Icon(
                              entry.response.isSuccess
                                  ? Icons.check_circle_outline
                                  : Icons.error_outline,
                              color: entry.response.isSuccess
                                  ? context.palette.success
                                  : Theme.of(context).colorScheme.error,
                            ),
                            title: Text(entry.request.toString()),
                            subtitle: Text(
                              '${entry.response.statusLine} · '
                              '${entry.response.latency.inMilliseconds} ms · '
                              '${formatTime(entry.timestamp)}',
                            ),
                          ).actionId('api_log_item_$index');
                        },
                      ).testId('api_log_list'),
              ),
            ],
          );
        },
      ),
    );
  }
}
