import 'package:flutter/material.dart';

import '../../../core/automation/test_id.dart';
import '../../../core/di/app_scope.dart';
import '../../../core/widgets/common_widgets.dart';
import '../../../data/models/models.dart';
import '../../../data/network/api_models.dart';

/// Paginated list backed by the mock API (`GET /users?page=&limit=`).
/// Reaching the bottom loads the next page until the server says no more.
class InfiniteTab extends StatefulWidget {
  const InfiniteTab({super.key});

  @override
  State<InfiniteTab> createState() => _InfiniteTabState();
}

class _InfiniteTabState extends State<InfiniteTab> {
  final _scrollController = ScrollController();
  final List<User> _users = [];
  int _page = 0;
  int _total = 0;
  bool _hasMore = true;
  bool _isLoading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _loadNextPage();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 200) _loadNextPage();
  }

  Future<void> _loadNextPage() async {
    if (_isLoading || !_hasMore) return;
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final page = await context.services.users.fetchUsers(page: _page + 1);
      if (!mounted) return;
      setState(() {
        _page++;
        _users.addAll(page.users);
        _hasMore = page.hasMore;
        _total = page.total;
      });
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_users.isEmpty && _error != null) {
      return ErrorView(
        idPrefix: 'lists_infinite',
        message: _error!,
        onRetry: _loadNextPage,
      );
    }
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: ValueReadout(
            id: 'lists_infinite_count',
            label: 'Loaded',
            value:
                '${_users.length} of ${_total == 0 ? '?' : _total} '
                '(page $_page)',
          ),
        ),
        Expanded(
          child: ListView.builder(
            controller: _scrollController,
            itemCount: _users.length + 1,
            itemBuilder: (context, index) {
              if (index == _users.length) return _footer();
              final user = _users[index];
              return ListTile(
                leading: CircleAvatar(child: Text(user.initials)),
                title: Text(user.name),
                subtitle: Text(user.email),
              ).actionId('lists_infinite_item_${user.id}');
            },
          ).testId('lists_infinite_list'),
        ),
      ],
    );
  }

  Widget _footer() {
    if (_isLoading) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Center(
          child: CircularProgressIndicator(semanticsLabel: 'Loading more'),
        ),
      ).testId('lists_infinite_loading');
    }
    if (_error != null) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: TextButton(
          onPressed: _loadNextPage,
          child: Text('$_error. Tap to retry'),
        ).actionId('lists_infinite_retry_button'),
      );
    }
    if (!_hasMore) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Center(child: Text('You reached the end')),
      ).testId('lists_infinite_end');
    }
    return const SizedBox(height: 80);
  }
}
