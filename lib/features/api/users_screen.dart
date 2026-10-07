import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/automation/test_id.dart';
import '../../core/di/app_scope.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/common_widgets.dart';
import '../../data/models/models.dart';
import '../../data/network/api_models.dart';

/// Classic remote-data screen: loading, data, empty and error states,
/// server-side search (debounced) and delete with confirmation.
class UsersScreen extends StatefulWidget {
  const UsersScreen({super.key});

  @override
  State<UsersScreen> createState() => _UsersScreenState();
}

class _UsersScreenState extends State<UsersScreen> {
  final _searchController = TextEditingController();
  Timer? _debounce;
  List<User>? _users;
  String? _error;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final page = await context.services.users.fetchUsers(
        limit: 100,
        query: _searchController.text.trim(),
      );
      if (mounted) setState(() => _users = page.users);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _onSearchChanged(String _) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), _load);
  }

  Future<void> _delete(User user) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete user?').testId('users_delete_dialog_title'),
        content: Text('${user.name} will be permanently removed.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ).actionId('users_delete_cancel_button'),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ).actionId('users_delete_confirm_button'),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    try {
      await context.services.users.deleteUser(user.id);
      if (!mounted) return;
      setState(() => _users!.removeWhere((u) => u.id == user.id));
      context.showSnack('${user.name} deleted', id: 'users_snackbar_message');
    } on ApiException catch (e) {
      if (mounted) context.showSnack(e.message, id: 'users_snackbar_message');
    }
  }

  void _showDetails(User user) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => Padding(
        padding: const EdgeInsets.fromLTRB(Gaps.lg, 0, Gaps.lg, Gaps.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              user.name,
              style: Theme.of(context).textTheme.titleLarge,
            ).testId('users_detail_name'),
            ValueReadout(
              id: 'users_detail_email',
              label: 'Email',
              value: user.email,
            ),
            ValueReadout(
              id: 'users_detail_role',
              label: 'Role',
              value: user.role,
            ),
            ValueReadout(
              id: 'users_detail_status',
              label: 'Status',
              value: user.active ? 'active' : 'inactive',
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Users directory')),
      body: Column(
        children: [
          Padding(
            padding: Gaps.pagePadding,
            child: TextField(
              controller: _searchController,
              onChanged: _onSearchChanged,
              textInputAction: TextInputAction.search,
              decoration: const InputDecoration(
                hintText: 'Search by name (server-side)',
                prefixIcon: Icon(Icons.search),
              ),
            ).testId('users_search_input'),
          ),
          if (_isLoading && _users != null)
            const LinearProgressIndicator().testId('users_refreshing'),
          Expanded(child: _buildContent()),
        ],
      ),
    );
  }

  Widget _buildContent() {
    if (_error != null) {
      return ErrorView(idPrefix: 'users', message: _error!, onRetry: _load);
    }
    final users = _users;
    if (users == null) {
      return const Center(
        child: CircularProgressIndicator(semanticsLabel: 'Loading users'),
      ).testId('users_loading');
    }
    if (users.isEmpty) {
      return Center(child: const Text('No users found').testId('users_empty'));
    }
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.builder(
        itemCount: users.length,
        itemBuilder: (context, index) {
          final user = users[index];
          return ListTile(
            leading: CircleAvatar(child: Text(user.initials)),
            title: Text(user.name),
            subtitle: Text(
              '${user.role} · ${user.active ? 'active' : 'inactive'}',
            ),
            onTap: () => _showDetails(user),
            trailing: IconButton(
              tooltip: 'Delete ${user.name}',
              icon: const Icon(Icons.delete_outline),
              onPressed: () => _delete(user),
            ).actionId('users_delete_${user.id}'),
          ).testId('users_item_${user.id}');
        },
      ).testId('users_list'),
    );
  }
}
