import 'package:flutter/material.dart';

import '../../../core/automation/test_id.dart';
import '../../../core/theme/app_theme.dart';

class SearchTab extends StatefulWidget {
  const SearchTab({super.key});

  @override
  State<SearchTab> createState() => _SearchTabState();
}

class _SearchTabState extends State<SearchTab> {
  static const _countries = [
    'Argentina',
    'Australia',
    'Austria',
    'Belgium',
    'Bolivia',
    'Brazil',
    'Canada',
    'Chile',
    'China',
    'Colombia',
    'Costa Rica',
    'Cuba',
    'Denmark',
    'Ecuador',
    'Egypt',
    'Finland',
    'France',
    'Germany',
    'Greece',
    'Guatemala',
    'Honduras',
    'India',
    'Ireland',
    'Italy',
    'Japan',
    'Kenya',
    'Mexico',
    'Morocco',
    'Netherlands',
    'New Zealand',
    'Nicaragua',
    'Norway',
    'Panama',
    'Paraguay',
    'Peru',
    'Poland',
    'Portugal',
    'Puerto Rico',
    'Spain',
    'Sweden',
    'Switzerland',
    'United Kingdom',
    'United States',
    'Uruguay',
    'Venezuela',
  ];

  final _controller = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final results = _countries
        .where((c) => c.toLowerCase().contains(_query.toLowerCase()))
        .toList();
    return Column(
      children: [
        Padding(
          padding: Gaps.pagePadding,
          child: TextField(
            controller: _controller,
            textInputAction: TextInputAction.search,
            onChanged: (value) => setState(() => _query = value.trim()),
            decoration: InputDecoration(
              hintText: 'Search countries',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _query.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Clear search',
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _controller.clear();
                        setState(() => _query = '');
                      },
                    ).actionId('lists_search_clear_button'),
            ),
          ).testId('lists_search_input'),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Gaps.md),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text('${results.length} results')
                .testId('lists_search_count'),
          ),
        ),
        Expanded(
          child: results.isEmpty
              ? Center(
                  child: Text('No countries match "$_query"')
                      .testId('lists_search_empty'),
                )
              : ListView.builder(
                  itemCount: results.length,
                  itemBuilder: (context, index) {
                    final country = results[index];
                    return ListTile(
                      leading: const Icon(Icons.flag_outlined),
                      title: Text(country),
                    ).actionId(
                      'lists_search_item_'
                      '${country.toLowerCase().replaceAll(' ', '_')}',
                    );
                  },
                ).testId('lists_search_results'),
        ),
      ],
    );
  }
}
