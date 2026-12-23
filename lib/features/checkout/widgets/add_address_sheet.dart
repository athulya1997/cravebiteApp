import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/location_provider.dart';

/// Modal sheet to add a new saved delivery address.
class AddAddressSheet extends ConsumerStatefulWidget {
  const AddAddressSheet({super.key});

  @override
  ConsumerState<AddAddressSheet> createState() => _AddAddressSheetState();
}

class _AddAddressSheetState extends ConsumerState<AddAddressSheet> {
  final _formKey = GlobalKey<FormState>();
  String _label = 'Home';
  final _addressCtrl = TextEditingController();
  final _landmarkCtrl = TextEditingController();
  final _cityCtrl = TextEditingController(text: 'Bengaluru');
  final _pinCtrl = TextEditingController(text: '560038');

  @override
  void dispose() {
    _addressCtrl.dispose();
    _landmarkCtrl.dispose();
    _cityCtrl.dispose();
    _pinCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    await ref.read(authProvider.notifier).addAddress(
          label: _label,
          fullAddress: _addressCtrl.text.trim(),
          landmark: _landmarkCtrl.text.trim(),
          city: _cityCtrl.text.trim(),
          pincode: _pinCtrl.text.trim(),
        );
    final updatedUser = ref.read(authProvider).user;
    if (updatedUser != null && updatedUser.addresses.isNotEmpty) {
      ref
          .read(locationProvider.notifier)
          .selectAddress(updatedUser.addresses.last);
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        16,
        20,
        MediaQuery.viewInsetsOf(context).bottom + 24,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Add New Delivery Address',
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                children: ['Home', 'Work', 'Other']
                    .map(
                      (l) => ChoiceChip(
                        label: Text(l),
                        selected: _label == l,
                        onSelected: (_) => setState(() => _label = l),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 14),
              AppTextField(
                controller: _addressCtrl,
                label: 'House / Flat / Street',
                validator: (v) => Validators.requiredField(v, 'Street address'),
              ),
              const SizedBox(height: 12),
              AppTextField(
                controller: _landmarkCtrl,
                label: 'Landmark (optional)',
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: AppTextField(
                      controller: _cityCtrl,
                      label: 'City',
                      validator: (v) => Validators.requiredField(v, 'City'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: AppTextField(
                      controller: _pinCtrl,
                      label: 'Pincode',
                      keyboardType: TextInputType.number,
                      validator: (v) => Validators.requiredField(v, 'Pincode'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              AppButton(label: 'Save Address', onPressed: _save),
            ],
          ),
        ),
      ),
    );
  }
}
