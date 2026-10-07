import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/automation/test_id.dart';
import '../../core/routing/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/common_widgets.dart';

enum Gender { female, male, other }

const _countries = [
  'Argentina',
  'Chile',
  'Colombia',
  'Mexico',
  'Peru',
  'Spain',
  'United States',
  'Uruguay',
];
const _interests = ['Testing', 'Mobile', 'Web', 'API', 'DevOps', 'Security'];

/// Long registration-style form covering every common input type,
/// keyboard type, picker and validation message.
class FormsScreen extends StatefulWidget {
  const FormsScreen({super.key});

  @override
  State<FormsScreen> createState() => _FormsScreenState();
}

class _FormsScreenState extends State<FormsScreen> {
  static const _bioMaxLength = 120;

  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _ageController = TextEditingController();
  final _websiteController = TextEditingController();
  final _bioController = TextEditingController();
  final _birthDateController = TextEditingController();
  final _timeController = TextEditingController();

  Gender? _gender;
  String? _country;
  final Set<String> _selectedInterests = {};
  bool _newsletter = false;
  bool _acceptedTerms = false;
  bool _submitted = false;
  // Bumped on reset so every FormField rebuilds with its initial state.
  int _formVersion = 0;

  @override
  void dispose() {
    for (final controller in [
      _nameController,
      _emailController,
      _phoneController,
      _ageController,
      _websiteController,
      _bioController,
      _birthDateController,
      _timeController,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _pickBirthDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(now.year - 25),
      firstDate: DateTime(1920),
      lastDate: now,
      helpText: 'Select birth date',
    );
    if (picked != null) _birthDateController.text = formatDate(picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 9, minute: 0),
      helpText: 'Preferred contact time',
    );
    if (picked != null && mounted) {
      _timeController.text = picked.format(context);
    }
  }

  void _reset() {
    for (final controller in [
      _nameController,
      _emailController,
      _phoneController,
      _ageController,
      _websiteController,
      _bioController,
      _birthDateController,
      _timeController,
    ]) {
      controller.clear();
    }
    setState(() {
      _gender = null;
      _country = null;
      _selectedInterests.clear();
      _newsletter = false;
      _acceptedTerms = false;
      _submitted = false;
      _formVersion++;
    });
    context.showSnack('Form cleared', id: 'form_reset_message');
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    setState(() => _submitted = true);
    final valid = _formKey.currentState!.validate();
    if (!valid || _gender == null || !_acceptedTerms) {
      context.showSnack(
        'Please fix the errors in the form',
        id: 'form_error_snackbar',
      );
      return;
    }
    Navigator.of(context).pushNamed(
      AppRoutes.formResult,
      arguments: {
        'Full name': _nameController.text.trim(),
        'Email': _emailController.text.trim(),
        'Phone': _phoneController.text.trim(),
        'Age': _ageController.text.trim(),
        'Website': _websiteController.text.trim(),
        'Bio': _bioController.text.trim(),
        'Gender': _gender!.name,
        'Country': _country ?? '',
        'Birth date': _birthDateController.text,
        'Contact time': _timeController.text,
        'Interests': _selectedInterests.join(', '),
        'Newsletter': _newsletter ? 'yes' : 'no',
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final errorColor = Theme.of(context).colorScheme.error;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Forms'),
        actions: [
          IconButton(
            tooltip: 'Clear form',
            onPressed: _reset,
            icon: const Icon(Icons.restart_alt),
          ).actionId('form_reset_button'),
        ],
      ),
      body: SafeArea(
        child: KeyedSubtree(
          key: ValueKey(_formVersion),
          child: Form(
            key: _formKey,
            autovalidateMode: _submitted
                ? AutovalidateMode.onUserInteraction
                : AutovalidateMode.disabled,
            child: SingleChildScrollView(
              padding: Gaps.pagePadding,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SectionCard(
                    title: 'Personal information',
                    subtitle: 'Text inputs with different keyboards',
                    child: Column(
                      children: [
                        TextFormField(
                          controller: _nameController,
                          textCapitalization: TextCapitalization.words,
                          textInputAction: TextInputAction.next,
                          validator: (v) =>
                              Validators.required(v, field: 'Full name'),
                          decoration: const InputDecoration(
                            labelText: 'Full name *',
                          ),
                        ).testId('form_name_input'),
                        const SizedBox(height: Gaps.md),
                        TextFormField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          validator: Validators.email,
                          decoration: const InputDecoration(
                            labelText: 'Email *',
                          ),
                        ).testId('form_email_input'),
                        const SizedBox(height: Gaps.md),
                        TextFormField(
                          controller: _phoneController,
                          keyboardType: TextInputType.phone,
                          textInputAction: TextInputAction.next,
                          validator: Validators.phone,
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                              RegExp(r'[0-9+]'),
                            ),
                          ],
                          decoration: const InputDecoration(
                            labelText: 'Phone *',
                            prefixText: '+ ',
                          ),
                        ).testId('form_phone_input'),
                        const SizedBox(height: Gaps.md),
                        TextFormField(
                          controller: _ageController,
                          keyboardType: TextInputType.number,
                          textInputAction: TextInputAction.next,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(3),
                          ],
                          validator: (v) =>
                              Validators.intInRange(v, 18, 120, 'Age'),
                          decoration: const InputDecoration(
                            labelText: 'Age *',
                            helperText: 'Must be between 18 and 120',
                          ),
                        ).testId('form_age_input'),
                        const SizedBox(height: Gaps.md),
                        TextFormField(
                          controller: _websiteController,
                          keyboardType: TextInputType.url,
                          textInputAction: TextInputAction.next,
                          validator: Validators.optionalUrl,
                          decoration: const InputDecoration(
                            labelText: 'Website (optional)',
                            hintText: 'https://',
                          ),
                        ).testId('form_website_input'),
                        const SizedBox(height: Gaps.md),
                        TextFormField(
                          controller: _bioController,
                          maxLines: 4,
                          minLines: 3,
                          maxLength: _bioMaxLength,
                          keyboardType: TextInputType.multiline,
                          decoration: const InputDecoration(
                            labelText: 'Short bio (multiline)',
                            alignLabelWithHint: true,
                          ),
                        ).testId('form_bio_input'),
                      ],
                    ),
                  ),
                  const SizedBox(height: Gaps.md),
                  SectionCard(
                    title: 'Gender *',
                    subtitle: 'Radio group',
                    child: RadioGroup<Gender>(
                      groupValue: _gender,
                      onChanged: (value) => setState(() => _gender = value),
                      child: Column(
                        children: [
                          for (final gender in Gender.values)
                            RadioListTile<Gender>(
                              value: gender,
                              contentPadding: EdgeInsets.zero,
                              title: Text(
                                gender.name[0].toUpperCase() +
                                    gender.name.substring(1),
                              ),
                            ).actionId('form_gender_${gender.name}_radio'),
                          if (_submitted && _gender == null)
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                'Select a gender',
                                style: TextStyle(color: errorColor),
                              ).testId('form_gender_error'),
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: Gaps.md),
                  SectionCard(
                    title: 'Location & dates',
                    subtitle: 'Dropdown, date picker and time picker',
                    child: Column(
                      children: [
                        DropdownButtonFormField<String>(
                          isExpanded: true,
                          initialValue: _country,
                          decoration: const InputDecoration(
                            labelText: 'Country *',
                          ),
                          validator: (v) =>
                              v == null ? 'Select a country' : null,
                          items: [
                            for (final country in _countries)
                              DropdownMenuItem(
                                value: country,
                                child: Text(country),
                              ),
                          ],
                          onChanged: (v) => setState(() => _country = v),
                        ).actionId('form_country_dropdown'),
                        const SizedBox(height: Gaps.md),
                        TextFormField(
                          controller: _birthDateController,
                          readOnly: true,
                          onTap: _pickBirthDate,
                          validator: (v) =>
                              Validators.required(v, field: 'Birth date'),
                          decoration: const InputDecoration(
                            labelText: 'Birth date *',
                            hintText: 'YYYY-MM-DD',
                            suffixIcon: Icon(Icons.calendar_today),
                          ),
                        ).testId('form_birthdate_input'),
                        const SizedBox(height: Gaps.md),
                        TextFormField(
                          controller: _timeController,
                          readOnly: true,
                          onTap: _pickTime,
                          decoration: const InputDecoration(
                            labelText: 'Preferred contact time',
                            suffixIcon: Icon(Icons.access_time),
                          ),
                        ).testId('form_time_input'),
                      ],
                    ),
                  ),
                  const SizedBox(height: Gaps.md),
                  SectionCard(
                    title: 'Preferences',
                    subtitle: 'Filter chips, switch and checkbox',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: Gaps.sm,
                          runSpacing: Gaps.xs,
                          children: [
                            for (final interest in _interests)
                              FilterChip(
                                label: Text(interest),
                                selected: _selectedInterests.contains(interest),
                                onSelected: (selected) => setState(() {
                                  selected
                                      ? _selectedInterests.add(interest)
                                      : _selectedInterests.remove(interest);
                                }),
                              ).actionId(
                                'form_interest_${interest.toLowerCase()}_chip',
                              ),
                          ],
                        ),
                        SwitchListTile(
                          value: _newsletter,
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Subscribe to newsletter'),
                          onChanged: (v) => setState(() => _newsletter = v),
                        ).actionId('form_newsletter_switch'),
                        CheckboxListTile(
                          value: _acceptedTerms,
                          contentPadding: EdgeInsets.zero,
                          controlAffinity: ListTileControlAffinity.leading,
                          title: const Text('I agree to the terms *'),
                          subtitle: _submitted && !_acceptedTerms
                              ? Text(
                                  'You must accept the terms',
                                  style: TextStyle(color: errorColor),
                                )
                              : null,
                          onChanged: (v) =>
                              setState(() => _acceptedTerms = v ?? false),
                        ).actionId('form_terms_checkbox'),
                      ],
                    ),
                  ),
                  const SizedBox(height: Gaps.lg),
                  FilledButton(
                    onPressed: _submit,
                    child: const Text('Submit'),
                  ).actionId('form_submit_button'),
                  const SizedBox(height: Gaps.sm),
                  OutlinedButton(
                    onPressed: _reset,
                    child: const Text('Reset'),
                  ).actionId('form_clear_button'),
                  const SizedBox(height: Gaps.lg),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
