// Dropdown state is intentionally retained across onboarding steps.
// ignore_for_file: deprecated_member_use, curly_braces_in_flow_control_structures

import '../../../app/theme/glass.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/app_providers.dart';
import '../../../core/errors/app_failure.dart';
import '../../../core/validation/validators.dart';
import '../domain/workspace.dart';

class WorkspaceOnboardingScreen extends ConsumerStatefulWidget {
  const WorkspaceOnboardingScreen({super.key});
  @override
  ConsumerState<WorkspaceOnboardingScreen> createState() =>
      _WorkspaceOnboardingScreenState();
}

class _WorkspaceOnboardingScreenState
    extends ConsumerState<WorkspaceOnboardingScreen> {
  final _form = GlobalKey<FormState>();
  int _step = 0;
  bool _busy = false;
  final _name = TextEditingController(),
      _trading = TextEditingController(),
      _description = TextEditingController(),
      _region = TextEditingController(),
      _city = TextEditingController(),
      _email = TextEditingController(),
      _phone = TextEditingController(),
      _website = TextEditingController(),
      _registration = TextEditingController(),
      _vat = TextEditingController(),
      _tax = TextEditingController(),
      _csd = TextEditingController();
  String? _type, _industry, _country = 'ZA';
  @override
  void dispose() {
    for (final controller in [
      _name,
      _trading,
      _description,
      _region,
      _city,
      _email,
      _phone,
      _website,
      _registration,
      _vat,
      _tax,
      _csd,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  bool _validStep() {
    if (_step == 0)
      return _name.text.trim().isNotEmpty &&
          _type != null &&
          _industry != null &&
          _description.text.trim().isNotEmpty;
    return _country != null &&
        _region.text.trim().isNotEmpty &&
        _city.text.trim().isNotEmpty &&
        Validators.email(_email.text) == null &&
        _phone.text.trim().isNotEmpty;
  }

  Future<void> _create() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      await ref
          .read(workspaceControllerProvider.notifier)
          .create(
            WorkspaceDraft(
              businessName: _name.text,
              tradingName: _trading.text,
              businessType: _type!,
              industry: _industry!,
              description: _description.text,
              countryCode: _country == 'OTHER' ? 'ZZ' : _country!,
              region: _region.text,
              city: _city.text,
              email: _email.text,
              phone: _phone.text,
              website: _website.text,
              registrationNumber: _registration.text,
              vatNumber: _vat.text,
              taxNumber: _tax.text,
              csdNumber: _csd.text,
            ),
          );
    } on AppFailure catch (e) {
      if (mounted)
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.message)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => GlassPage(
    body: Align(
      alignment: Alignment.topCenter,
      child: SingleChildScrollView(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Form(
              key: _form,
              child: GlassPanel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: GlassMark(icon: Icons.business_outlined),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Create your business workspace',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Start with the essentials. You can complete your Business Brain later.',
                    ),
                    const SizedBox(height: 24),
                    LinearProgressIndicator(value: (_step + 1) / 3),
                    const SizedBox(height: 20),
                    _body(),
                    const SizedBox(height: 16),
                    Wrap(
                      alignment: WrapAlignment.end,
                      spacing: 12,
                      runSpacing: 8,
                      children: [
                        if (_step > 0)
                          OutlinedButton(
                            onPressed: _busy
                                ? null
                                : () => setState(() => _step--),
                            child: const Text('Back'),
                          ),
                        FilledButton(
                          onPressed: _busy
                              ? null
                              : (_step == 2
                                    ? _create
                                    : () {
                                        if (_validStep())
                                          setState(() => _step++);
                                        else
                                          ScaffoldMessenger.of(
                                            context,
                                          ).showSnackBar(
                                            const SnackBar(
                                              content: Text(
                                                'Complete the required fields to continue.',
                                              ),
                                            ),
                                          );
                                      }),
                          child: _busy
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(),
                                )
                              : Text(
                                  _step == 2 ? 'Create workspace' : 'Continue',
                                ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  Widget _body() => switch (_step) {
    0 => _identity(),
    1 => _contact(),
    _ => _review(),
  };
  Widget _identity() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text('Business details', style: Theme.of(context).textTheme.titleLarge),
      const SizedBox(height: 16),
      TextFormField(
        controller: _name,
        validator: (v) => Validators.required(v, label: 'Business name'),
        decoration: const InputDecoration(
          labelText: 'Business / organisation name',
        ),
      ),
      const SizedBox(height: 14),
      TextFormField(
        controller: _trading,
        decoration: const InputDecoration(labelText: 'Trading name (optional)'),
      ),
      const SizedBox(height: 14),
      DropdownButtonFormField(
        isExpanded: true,
        value: _type,
        items: businessTypes
            .map((x) => DropdownMenuItem(value: x, child: Text(x)))
            .toList(),
        onChanged: (v) => setState(() => _type = v),
        validator: (v) => Validators.required(v, label: 'Business type'),
        decoration: const InputDecoration(labelText: 'Business type'),
      ),
      const SizedBox(height: 14),
      DropdownButtonFormField(
        isExpanded: true,
        value: _industry,
        items: industries
            .map((x) => DropdownMenuItem(value: x, child: Text(x)))
            .toList(),
        onChanged: (v) => setState(() => _industry = v),
        validator: (v) => Validators.required(v, label: 'Industry'),
        decoration: const InputDecoration(labelText: 'Industry'),
      ),
      const SizedBox(height: 14),
      TextFormField(
        controller: _description,
        validator: (v) => Validators.required(v, label: 'Short description'),
        minLines: 3,
        maxLines: 5,
        decoration: const InputDecoration(
          labelText: 'Short business description',
        ),
      ),
    ],
  );
  Widget _contact() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        'Location and contact',
        style: Theme.of(context).textTheme.titleLarge,
      ),
      const SizedBox(height: 16),
      DropdownButtonFormField(
        isExpanded: true,
        value: _country,
        items: countries.entries
            .map((x) => DropdownMenuItem(value: x.key, child: Text(x.value)))
            .toList(),
        onChanged: (v) => setState(() => _country = v),
        validator: Validators.country,
        decoration: const InputDecoration(labelText: 'Country'),
      ),
      const SizedBox(height: 14),
      TextFormField(
        controller: _region,
        validator: (v) => Validators.required(v, label: 'Province / region'),
        decoration: const InputDecoration(
          labelText: 'Province / state / region',
        ),
      ),
      const SizedBox(height: 14),
      TextFormField(
        controller: _city,
        validator: (v) => Validators.required(v, label: 'City / town'),
        decoration: const InputDecoration(labelText: 'City / town'),
      ),
      const SizedBox(height: 14),
      TextFormField(
        controller: _email,
        validator: Validators.email,
        keyboardType: TextInputType.emailAddress,
        decoration: const InputDecoration(labelText: 'Main business email'),
      ),
      const SizedBox(height: 14),
      TextFormField(
        controller: _phone,
        validator: (v) => Validators.required(v, label: 'Telephone number'),
        keyboardType: TextInputType.phone,
        decoration: const InputDecoration(labelText: 'Main telephone number'),
      ),
      const SizedBox(height: 14),
      TextFormField(
        controller: _website,
        keyboardType: TextInputType.url,
        decoration: const InputDecoration(labelText: 'Website (optional)'),
      ),
    ],
  );
  Widget _review() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text('Review and create', style: Theme.of(context).textTheme.titleLarge),
      const SizedBox(height: 16),
      _summary('Business', _name.text),
      _summary('Type', _type ?? ''),
      _summary('Industry', _industry ?? ''),
      _summary('Location', '${_city.text}, ${_region.text}'),
      _summary('Contact', _email.text),
      const SizedBox(height: 20),
      if (_country == 'ZA') ...[
        Text(
          'Optional South African compliance details',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: _registration,
          decoration: const InputDecoration(
            labelText: 'Company registration number (optional)',
          ),
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: _vat,
          decoration: const InputDecoration(labelText: 'VAT number (optional)'),
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: _tax,
          decoration: const InputDecoration(labelText: 'Tax number (optional)'),
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: _csd,
          decoration: const InputDecoration(labelText: 'CSD number (optional)'),
        ),
      ],
      const SizedBox(height: 12),
      const Text(
        'Your workspace begins on a trial. Billing and agent selection are completed later.',
      ),
    ],
  );
  Widget _summary(String label, String value) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Row(
      children: [
        SizedBox(
          width: 100,
          child: Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
        Expanded(child: Text(value)),
      ],
    ),
  );
}
