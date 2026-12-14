import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/validators.dart';
import '../../models/body_measurement.dart';
import '../../services/measurement_service.dart';
import '../../services/profile_service.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/date_field.dart';

/// Form to add a body measurement, or edit one when [measurement] is given.
class MeasurementFormScreen extends StatefulWidget {
  const MeasurementFormScreen({super.key, this.measurement});

  final BodyMeasurement? measurement;

  @override
  State<MeasurementFormScreen> createState() => _MeasurementFormScreenState();
}

class _MeasurementFormScreenState extends State<MeasurementFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _weight = TextEditingController();
  final _height = TextEditingController();
  final _bodyFat = TextEditingController();
  late DateTime _date;
  bool _saving = false;

  bool get _isEditing => widget.measurement != null;

  @override
  void initState() {
    super.initState();
    final m = widget.measurement;
    if (m != null) {
      _date = m.recordedAt;
      _weight.text = formatNumber(m.weight, decimals: 1);
      _height.text = m.height == null
          ? ''
          : formatNumber(m.height!, decimals: 1);
      _bodyFat.text = m.bodyFat == null
          ? ''
          : formatNumber(m.bodyFat!, decimals: 1);
    } else {
      _date = dateOnly(DateTime.now());
      _prefillHeightFromProfile();
    }
  }

  /// New measurements start with the height saved in the profile (if any).
  Future<void> _prefillHeightFromProfile() async {
    try {
      final profile = await ProfileService().get();
      if (mounted && profile?.height != null && _height.text.isEmpty) {
        _height.text = formatNumber(profile!.height!, decimals: 1);
      }
    } catch (_) {
      // Prefill is a convenience only; the user can still type the height.
    }
  }

  @override
  void dispose() {
    _weight.dispose();
    _height.dispose();
    _bodyFat.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final existing = widget.measurement;

    final measurement = BodyMeasurement(
      id: existing?.id,
      weight: parseDecimal(_weight.text)!,
      height: parseDecimal(_height.text),
      bodyFat: parseDecimal(_bodyFat.text),
      recordedAt: _date,
    );

    setState(() => _saving = true);
    try {
      final service = MeasurementService();
      if (existing == null) {
        await service.add(measurement);
      } else {
        await service.update(measurement);
      }
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              _isEditing ? 'Measurement updated' : 'Measurement saved',
            ),
          ),
        );
      navigator.pop();
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      showMessage(context, e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    const decimal = TextInputType.numberWithOptions(decimal: true);
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit measurement' : 'New measurement'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: AppConstants.pagePadding,
          children: [
            DateField(
              label: 'Date',
              value: _date,
              onChanged: (d) => setState(() => _date = d),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _weight,
              keyboardType: decimal,
              decoration: const InputDecoration(labelText: 'Weight (kg)'),
              validator: (v) => validateDecimal(v, 'Weight', min: 20, max: 500),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _height,
              keyboardType: decimal,
              decoration: const InputDecoration(
                labelText: 'Height (cm, optional)',
              ),
              validator: (v) => validateDecimal(
                v,
                'Height',
                required: false,
                min: 50,
                max: 260,
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _bodyFat,
              keyboardType: decimal,
              decoration: const InputDecoration(
                labelText: 'Body fat (%, optional)',
              ),
              validator: (v) => validateDecimal(
                v,
                'Body fat',
                required: false,
                min: 1,
                max: 75,
              ),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _saving ? null : _save,
              child: _saving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(_isEditing ? 'Save changes' : 'Save measurement'),
            ),
          ],
        ),
      ),
    );
  }
}
