import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/automation/test_id.dart';
import '../../core/di/app_scope.dart';
import '../../core/routing/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/common_widgets.dart';
import '../../data/models/models.dart';
import 'widgets/shop_widgets.dart';

class ShippingScreen extends StatefulWidget {
  const ShippingScreen({super.key});

  @override
  State<ShippingScreen> createState() => _ShippingScreenState();
}

class _ShippingScreenState extends State<ShippingScreen> {
  static const _countries = ['Mexico', 'Colombia', 'Spain', 'United States'];

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _streetController;
  late final TextEditingController _cityController;
  late final TextEditingController _zipController;
  late final TextEditingController _phoneController;
  String? _country;
  late ShippingMethod _method;

  @override
  void initState() {
    super.initState();
    final services = context.services;
    final saved = services.cart.shippingAddress;
    _nameController = TextEditingController(
      text: saved?.fullName ?? services.auth.currentUser?.name ?? '',
    );
    _streetController = TextEditingController(text: saved?.street);
    _cityController = TextEditingController(text: saved?.city);
    _zipController = TextEditingController(text: saved?.zipCode);
    _phoneController = TextEditingController(text: saved?.phone);
    _country = saved?.country;
    _method = services.cart.shippingMethod;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _streetController.dispose();
    _cityController.dispose();
    _zipController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _continue() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    context.services.cart.updateShipping(
      ShippingAddress(
        fullName: _nameController.text.trim(),
        street: _streetController.text.trim(),
        city: _cityController.text.trim(),
        zipCode: _zipController.text.trim(),
        country: _country!,
        phone: _phoneController.text.trim(),
      ),
      _method,
    );
    Navigator.of(context).pushNamed(AppRoutes.payment);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Shipping')),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: Gaps.pagePadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const CheckoutProgress(step: 0),
              const SizedBox(height: Gaps.md),
              SectionCard(
                title: 'Delivery address',
                child: Column(
                  children: [
                    _field(
                      _nameController,
                      'shipping_name_input',
                      'Full name',
                      validator: (v) =>
                          Validators.required(v, field: 'Full name'),
                    ),
                    _field(
                      _streetController,
                      'shipping_street_input',
                      'Street and number',
                      validator: (v) => Validators.required(v, field: 'Street'),
                    ),
                    _field(
                      _cityController,
                      'shipping_city_input',
                      'City',
                      validator: (v) => Validators.required(v, field: 'City'),
                    ),
                    _field(
                      _zipController,
                      'shipping_zip_input',
                      'ZIP code',
                      keyboardType: TextInputType.number,
                      formatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(5),
                      ],
                      validator: (v) => v == null || v.length != 5
                          ? 'ZIP code must have 5 digits'
                          : null,
                    ),
                    Padding(
                      padding: const EdgeInsets.only(bottom: Gaps.md),
                      child: DropdownButtonFormField<String>(
                        isExpanded: true,
                        initialValue: _country,
                        decoration: const InputDecoration(labelText: 'Country'),
                        validator: (v) => v == null ? 'Select a country' : null,
                        items: [
                          for (final country in _countries)
                            DropdownMenuItem(
                              value: country,
                              child: Text(country),
                            ),
                        ],
                        onChanged: (v) => setState(() => _country = v),
                      ).actionId('shipping_country_dropdown'),
                    ),
                    _field(
                      _phoneController,
                      'shipping_phone_input',
                      'Phone',
                      keyboardType: TextInputType.phone,
                      validator: Validators.phone,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: Gaps.md),
              SectionCard(
                title: 'Shipping method',
                child: RadioGroup<ShippingMethod>(
                  groupValue: _method,
                  onChanged: (value) => setState(() => _method = value!),
                  child: Column(
                    children: [
                      for (final method in ShippingMethod.values)
                        RadioListTile<ShippingMethod>(
                          value: method,
                          contentPadding: EdgeInsets.zero,
                          title: Text(method.label),
                          subtitle: Text(method.eta),
                          secondary: Text(formatMoney(method.cost)),
                        ).actionId('shipping_method_${method.name}'),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: Gaps.lg),
              FilledButton(
                onPressed: _continue,
                child: const Text('Continue to payment'),
              ).actionId('shipping_continue_button'),
              const SizedBox(height: Gaps.lg),
            ],
          ),
        ),
      ),
    );
  }

  Widget _field(
    TextEditingController controller,
    String id,
    String label, {
    FormFieldValidator<String>? validator,
    TextInputType? keyboardType,
    List<TextInputFormatter>? formatters,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: Gaps.md),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        inputFormatters: formatters,
        textInputAction: TextInputAction.next,
        validator: validator,
        decoration: InputDecoration(labelText: label),
      ).testId(id),
    );
  }
}
