import 'package:flutter/material.dart';

import '../../core/automation/test_id.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/common_widgets.dart';

/// Catalog of the native-looking controls an app usually has. Every section
/// shows a readout with the current value so tests can assert state changes.
class ControlsScreen extends StatelessWidget {
  const ControlsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Controls')),
      body: SingleChildScrollView(
        padding: Gaps.pagePadding,
        child: const Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _CheckboxSection(),
            SizedBox(height: Gaps.md),
            _RadioSection(),
            SizedBox(height: Gaps.md),
            _SwitchSection(),
            SizedBox(height: Gaps.md),
            _DropdownSection(),
            SizedBox(height: Gaps.md),
            _DependentDropdownSection(),
            SizedBox(height: Gaps.md),
            _PopupMenuSection(),
            SizedBox(height: Gaps.md),
            _ChipsSection(),
            SizedBox(height: Gaps.md),
            _SegmentedSection(),
            SizedBox(height: Gaps.md),
            _SliderSection(),
            SizedBox(height: Gaps.md),
            _QuantitySection(),
            SizedBox(height: Gaps.md),
            _RatingSection(),
            SizedBox(height: Gaps.xl),
          ],
        ),
      ).testId('controls_list'),
    );
  }
}

String _slug(String value) => value.toLowerCase().replaceAll(' ', '_');

// ------------------------------------------------------------- checkboxes

class _CheckboxSection extends StatefulWidget {
  const _CheckboxSection();

  @override
  State<_CheckboxSection> createState() => _CheckboxSectionState();
}

class _CheckboxSectionState extends State<_CheckboxSection> {
  static const _options = ['Email', 'SMS', 'Push'];
  final Set<String> _checked = {'Email'};

  bool? get _allState {
    if (_checked.isEmpty) return false;
    if (_checked.length == _options.length) return true;
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: 'Checkboxes',
      subtitle: 'Multi-select with a tri-state "select all"',
      id: 'controls_checkbox_section',
      child: Column(
        children: [
          CheckboxListTile(
            tristate: true,
            value: _allState,
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            title: const Text('Select all notifications'),
            onChanged: (_) => setState(() {
              _allState == true ? _checked.clear() : _checked.addAll(_options);
            }),
          ).actionId('controls_checkbox_all'),
          const Divider(),
          for (final option in _options)
            CheckboxListTile(
              value: _checked.contains(option),
              contentPadding: const EdgeInsets.only(left: Gaps.lg),
              controlAffinity: ListTileControlAffinity.leading,
              title: Text(option),
              onChanged: (value) => setState(() {
                value == true ? _checked.add(option) : _checked.remove(option);
              }),
            ).actionId('controls_checkbox_${_slug(option)}'),
          const CheckboxListTile(
            value: true,
            onChanged: null,
            contentPadding: EdgeInsets.only(left: Gaps.lg),
            controlAffinity: ListTileControlAffinity.leading,
            title: Text('Security alerts (always on)'),
          ).actionId('controls_checkbox_disabled'),
          ValueReadout(
            id: 'controls_checkbox_value',
            label: 'Selected',
            value: _checked.isEmpty
                ? 'none'
                : _options.where(_checked.contains).join(', '),
          ),
        ],
      ),
    );
  }
}

// ----------------------------------------------------------------- radios

class _RadioSection extends StatefulWidget {
  const _RadioSection();

  @override
  State<_RadioSection> createState() => _RadioSectionState();
}

class _RadioSectionState extends State<_RadioSection> {
  String _plan = 'Monthly';

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: 'Radio buttons',
      subtitle: 'Single choice, one option disabled',
      id: 'controls_radio_section',
      child: RadioGroup<String>(
        groupValue: _plan,
        onChanged: (value) => setState(() => _plan = value!),
        child: Column(
          children: [
            for (final plan in ['Monthly', 'Yearly', 'Lifetime'])
              RadioListTile<String>(
                value: plan,
                enabled: plan != 'Lifetime',
                contentPadding: EdgeInsets.zero,
                title: Text(plan),
                subtitle: plan == 'Lifetime'
                    ? const Text('Not available')
                    : null,
              ).actionId('controls_radio_${_slug(plan)}'),
            ValueReadout(
              id: 'controls_radio_value',
              label: 'Plan',
              value: _plan,
            ),
          ],
        ),
      ),
    );
  }
}

// --------------------------------------------------------------- switches

class _SwitchSection extends StatefulWidget {
  const _SwitchSection();

  @override
  State<_SwitchSection> createState() => _SwitchSectionState();
}

class _SwitchSectionState extends State<_SwitchSection> {
  final Map<String, bool> _values = {
    'Wi-Fi': true,
    'Bluetooth': false,
    'Location': false,
  };

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: 'Switches',
      subtitle: 'Toggle on/off; Location requires Wi-Fi',
      id: 'controls_switch_section',
      child: Column(
        children: [
          for (final entry in _values.entries)
            SwitchListTile(
              value: entry.value,
              contentPadding: EdgeInsets.zero,
              title: Text(entry.key),
              onChanged: entry.key == 'Location' && !_values['Wi-Fi']!
                  ? null
                  : (value) => setState(() {
                      _values[entry.key] = value;
                      if (entry.key == 'Wi-Fi' && !value) {
                        _values['Location'] = false;
                      }
                    }),
            ).actionId(
              'controls_switch_${_slug(entry.key).replaceAll('-', '')}',
            ),
          ValueReadout(
            id: 'controls_switch_value',
            label: 'Enabled',
            value: _values.entries
                .where((e) => e.value)
                .map((e) => e.key)
                .join(', ')
                .ifEmpty('none'),
          ),
        ],
      ),
    );
  }
}

extension on String {
  String ifEmpty(String fallback) => isEmpty ? fallback : this;
}

// -------------------------------------------------------------- dropdowns

class _DropdownSection extends StatefulWidget {
  const _DropdownSection();

  @override
  State<_DropdownSection> createState() => _DropdownSectionState();
}

class _DropdownSectionState extends State<_DropdownSection> {
  static const _languages = [
    'Dart',
    'Java',
    'Kotlin',
    'Python',
    'JavaScript',
    'TypeScript',
    'Swift',
    'Go',
    'Rust',
    'C#',
    'Ruby',
    'PHP',
  ];
  static const _frameworks = [
    'Appium',
    'Espresso',
    'UiAutomator',
    'Maestro',
    'Detox',
    'XCUITest',
    'Flutter Driver',
    'Selenium',
    'Playwright',
  ];

  String? _language;
  String? _framework;
  final _menuController = TextEditingController();

  @override
  void dispose() {
    _menuController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: 'Dropdowns',
      subtitle: 'Classic dropdown and a searchable dropdown menu',
      id: 'controls_dropdown_section',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InputDecorator(
            decoration: const InputDecoration(labelText: 'Language'),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _language,
                isDense: true,
                isExpanded: true,
                hint: const Text('Select a language'),
                // The selected value is rendered without ids so only the
                // open menu exposes `controls_language_option_*`.
                selectedItemBuilder: (context) => [
                  for (final language in _languages) Text(language),
                ],
                items: [
                  for (final language in _languages)
                    DropdownMenuItem(
                      value: language,
                      child: Text(
                        language,
                      ).testId('controls_language_option_${_slug(language)}'),
                    ),
                ],
                onChanged: (value) => setState(() => _language = value),
              ),
            ),
          ).actionId('controls_language_dropdown'),
          ValueReadout(
            id: 'controls_language_value',
            label: 'Language',
            value: _language ?? 'none',
          ),
          const SizedBox(height: Gaps.lg),
          LayoutBuilder(
            builder: (context, constraints) => DropdownMenu<String>(
              controller: _menuController,
              width: constraints.maxWidth,
              enableFilter: true,
              requestFocusOnTap: true,
              label: const Text('Framework (type to filter)'),
              leadingIcon: const Icon(Icons.search),
              menuHeight: 260,
              dropdownMenuEntries: [
                for (final framework in _frameworks)
                  DropdownMenuEntry(
                    value: framework,
                    label: framework,
                    labelWidget: Text(
                      framework,
                    ).testId('controls_framework_option_${_slug(framework)}'),
                  ),
              ],
              onSelected: (value) => setState(() => _framework = value),
            ).testId('controls_framework_dropdown'),
          ),
          ValueReadout(
            id: 'controls_framework_value',
            label: 'Framework',
            value: _framework ?? 'none',
          ),
        ],
      ),
    );
  }
}

class _DependentDropdownSection extends StatefulWidget {
  const _DependentDropdownSection();

  @override
  State<_DependentDropdownSection> createState() =>
      _DependentDropdownSectionState();
}

class _DependentDropdownSectionState extends State<_DependentDropdownSection> {
  static const _cities = {
    'Mexico': ['CDMX', 'Guadalajara', 'Monterrey'],
    'Colombia': ['Bogota', 'Medellin', 'Cali'],
    'Spain': ['Madrid', 'Barcelona', 'Valencia'],
  };

  String? _country;
  String? _city;

  @override
  Widget build(BuildContext context) {
    final cities = _country == null ? const <String>[] : _cities[_country]!;
    return SectionCard(
      title: 'Dependent dropdowns',
      subtitle: 'City is disabled until a country is selected',
      id: 'controls_dependent_section',
      child: Column(
        children: [
          DropdownButtonFormField<String>(
            isExpanded: true,
            initialValue: _country,
            decoration: const InputDecoration(labelText: 'Country'),
            items: [
              for (final country in _cities.keys)
                DropdownMenuItem(value: country, child: Text(country)),
            ],
            onChanged: (value) => setState(() {
              _country = value;
              _city = null;
            }),
          ).actionId('controls_country_dropdown'),
          const SizedBox(height: Gaps.md),
          DropdownButtonFormField<String>(
            isExpanded: true,
            // Rebuild with a fresh state whenever the country changes.
            key: ValueKey(_country),
            initialValue: _city,
            decoration: const InputDecoration(labelText: 'City'),
            disabledHint: const Text('Select a country first'),
            items: [
              for (final city in cities)
                DropdownMenuItem(value: city, child: Text(city)),
            ],
            onChanged: cities.isEmpty
                ? null
                : (value) => setState(() => _city = value),
          ).actionId('controls_city_dropdown'),
          ValueReadout(
            id: 'controls_location_value',
            label: 'Location',
            value: _city == null ? 'none' : '$_city, $_country',
          ),
        ],
      ),
    );
  }
}

class _PopupMenuSection extends StatefulWidget {
  const _PopupMenuSection();

  @override
  State<_PopupMenuSection> createState() => _PopupMenuSectionState();
}

class _PopupMenuSectionState extends State<_PopupMenuSection> {
  String _action = 'none';

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: 'Overflow / popup menu',
      subtitle: 'Three-dot menu with a destructive action',
      id: 'controls_popup_section',
      child: Row(
        children: [
          Expanded(
            child: ValueReadout(
              id: 'controls_popup_value',
              label: 'Last action',
              value: _action,
            ),
          ),
          PopupMenuButton<String>(
            tooltip: 'More options',
            onSelected: (value) => setState(() => _action = value),
            itemBuilder: (context) => [
              for (final (value, icon) in [
                ('Edit', Icons.edit),
                ('Share', Icons.share),
                ('Archive', Icons.archive),
                ('Delete', Icons.delete),
              ])
                PopupMenuItem(
                  value: value,
                  child: ListTile(
                    leading: Icon(icon),
                    title: Text(value),
                    contentPadding: EdgeInsets.zero,
                  ).actionId('controls_popup_item_${_slug(value)}'),
                ),
            ],
          ).actionId('controls_popup_button'),
        ],
      ),
    );
  }
}

// ------------------------------------------------------------------ chips

class _ChipsSection extends StatefulWidget {
  const _ChipsSection();

  @override
  State<_ChipsSection> createState() => _ChipsSectionState();
}

class _ChipsSectionState extends State<_ChipsSection> {
  static const _sizes = ['XS', 'S', 'M', 'L', 'XL'];
  String _size = 'M';
  final List<String> _tags = ['flutter', 'appium', 'android'];

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: 'Chips',
      subtitle: 'Choice chips (single) and removable input chips',
      id: 'controls_chips_section',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: Gaps.sm,
            children: [
              for (final size in _sizes)
                ChoiceChip(
                  label: Text(size),
                  selected: _size == size,
                  onSelected: (_) => setState(() => _size = size),
                ).actionId('controls_size_${_slug(size)}_chip'),
            ],
          ),
          ValueReadout(id: 'controls_size_value', label: 'Size', value: _size),
          const SizedBox(height: Gaps.md),
          Wrap(
            spacing: Gaps.sm,
            children: [
              for (final tag in _tags)
                InputChip(
                  label: Text(tag),
                  onDeleted: () => setState(() => _tags.remove(tag)),
                  deleteButtonTooltipMessage: 'Remove $tag',
                ).testId('controls_tag_${_slug(tag)}_chip'),
            ],
          ),
          ValueReadout(
            id: 'controls_tags_value',
            label: 'Tags',
            value: _tags.isEmpty ? 'none' : _tags.join(', '),
          ),
        ],
      ),
    );
  }
}

class _SegmentedSection extends StatefulWidget {
  const _SegmentedSection();

  @override
  State<_SegmentedSection> createState() => _SegmentedSectionState();
}

class _SegmentedSectionState extends State<_SegmentedSection> {
  String _view = 'Week';

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: 'Segmented button',
      id: 'controls_segmented_section',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SegmentedButton<String>(
            showSelectedIcon: false,
            segments: [
              for (final view in ['Day', 'Week', 'Month'])
                ButtonSegment(
                  value: view,
                  tooltip: view,
                  label: Text(view).testId('controls_segment_${_slug(view)}'),
                ),
            ],
            selected: {_view},
            onSelectionChanged: (selection) =>
                setState(() => _view = selection.first),
          ),
          ValueReadout(
            id: 'controls_segment_value',
            label: 'View',
            value: _view,
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------- sliders

class _SliderSection extends StatefulWidget {
  const _SliderSection();

  @override
  State<_SliderSection> createState() => _SliderSectionState();
}

class _SliderSectionState extends State<_SliderSection> {
  double _volume = 30;
  RangeValues _price = const RangeValues(20, 80);

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: 'Sliders',
      subtitle: 'Discrete slider (step 10) and range slider',
      id: 'controls_slider_section',
      child: Column(
        children: [
          Slider(
            value: _volume,
            max: 100,
            divisions: 10,
            label: '${_volume.round()}',
            onChanged: (value) => setState(() => _volume = value),
          ).testId('controls_volume_slider'),
          ValueReadout(
            id: 'controls_volume_value',
            label: 'Volume',
            value: '${_volume.round()}',
          ),
          const SizedBox(height: Gaps.md),
          RangeSlider(
            values: _price,
            max: 100,
            divisions: 20,
            labels: RangeLabels(
              '\$${_price.start.round()}',
              '\$${_price.end.round()}',
            ),
            onChanged: (values) => setState(() => _price = values),
          ).testId('controls_price_range_slider'),
          ValueReadout(
            id: 'controls_price_range_value',
            label: 'Price',
            value: '\$${_price.start.round()} - \$${_price.end.round()}',
          ),
        ],
      ),
    );
  }
}

class _QuantitySection extends StatefulWidget {
  const _QuantitySection();

  @override
  State<_QuantitySection> createState() => _QuantitySectionState();
}

class _QuantitySectionState extends State<_QuantitySection> {
  static const _max = 10;
  int _quantity = 1;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: 'Stepper',
      subtitle: 'Buttons get disabled at the limits (0 and $_max)',
      id: 'controls_quantity_section',
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          IconButton.filledTonal(
            tooltip: 'Decrease',
            onPressed: _quantity > 0 ? () => setState(() => _quantity--) : null,
            icon: const Icon(Icons.remove),
          ).actionId('controls_quantity_decrement'),
          SizedBox(
            width: 64,
            child: Text(
              '$_quantity',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall,
            ).testId('controls_quantity_value'),
          ),
          IconButton.filledTonal(
            tooltip: 'Increase',
            onPressed: _quantity < _max
                ? () => setState(() => _quantity++)
                : null,
            icon: const Icon(Icons.add),
          ).actionId('controls_quantity_increment'),
        ],
      ),
    );
  }
}

class _RatingSection extends StatefulWidget {
  const _RatingSection();

  @override
  State<_RatingSection> createState() => _RatingSectionState();
}

class _RatingSectionState extends State<_RatingSection> {
  int _rating = 0;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: 'Rating',
      subtitle: 'Custom widget built from icon buttons',
      id: 'controls_rating_section',
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var star = 1; star <= 5; star++)
                IconButton(
                  tooltip: '$star stars',
                  onPressed: () => setState(() => _rating = star),
                  icon: Icon(
                    star <= _rating ? Icons.star : Icons.star_border,
                    color: Colors.amber.shade700,
                    size: 32,
                  ),
                ).actionId('controls_rating_star_$star'),
            ],
          ),
          ValueReadout(
            id: 'controls_rating_value',
            label: 'Rating',
            value: '$_rating/5',
          ),
        ],
      ),
    );
  }
}
