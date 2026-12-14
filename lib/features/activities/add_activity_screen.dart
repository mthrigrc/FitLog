import 'package:material_ui/material_ui.dart';

import '../../core/constants/activity_types.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/validators.dart';
import '../../models/activity.dart';
import '../../services/activity_service.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/date_field.dart';

/// Form to create an activity, or edit one when [activity] is given.
/// The fields shown depend on the activity type (no distance for the gym).
class AddActivityScreen extends StatefulWidget {
  const AddActivityScreen({super.key, this.activity, this.initialType});

  final Activity? activity;
  final ActivityType? initialType;

  @override
  State<AddActivityScreen> createState() => _AddActivityScreenState();
}

class _AddActivityScreenState extends State<AddActivityScreen> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _duration = TextEditingController();
  final _distance = TextEditingController();
  final _calories = TextEditingController();
  final _notes = TextEditingController();

  late ActivityType _type;
  late DateTime _date;
  bool _saving = false;

  bool get _isEditing => widget.activity != null;

  @override
  void initState() {
    super.initState();
    final a = widget.activity;
    if (a != null) {
      _type = a.type;
      _date = a.date;
      _title.text = a.title;
      _duration.text = '${a.duration}';
      _distance.text = a.distance == null ? '' : formatNumber(a.distance!);
      _calories.text = a.calories == null ? '' : '${a.calories}';
      _notes.text = a.notes ?? '';
    } else {
      _type = widget.initialType ?? ActivityType.gym;
      _date = dateOnly(DateTime.now());
      _title.text = _suggestedTitle(_type);
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _duration.dispose();
    _distance.dispose();
    _calories.dispose();
    _notes.dispose();
    super.dispose();
  }

  String _suggestedTitle(ActivityType type) =>
      type == ActivityType.custom ? '' : type.label;

  void _selectType(ActivityType type) {
    // Replace the title only if the user has not typed their own.
    final current = _title.text.trim();
    final isAutoTitle =
        current.isEmpty || ActivityType.values.any((t) => t.label == current);
    setState(() {
      _type = type;
      if (isAutoTitle) _title.text = _suggestedTitle(type);
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final existing = widget.activity;
    final notes = _notes.text.trim();

    final activity = Activity(
      id: existing?.id,
      title: _title.text.trim(),
      type: _type,
      date: _date,
      duration: int.parse(_duration.text.trim()),
      distance: _type.usesDistance ? parseDecimal(_distance.text) : null,
      calories: int.tryParse(_calories.text.trim()),
      notes: notes.isEmpty ? null : notes,
      createdAt: existing?.createdAt ?? DateTime.now(),
    );

    setState(() => _saving = true);
    try {
      final service = ActivityService();
      if (existing == null) {
        await service.add(activity);
      } else {
        await service.update(activity);
      }
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(_isEditing ? 'Activity updated' : 'Activity saved'),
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
    final isGym = _type == ActivityType.gym;
    final distanceRequired = _type.distanceMode == DistanceMode.required;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit activity' : 'New activity'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: AppConstants.pagePadding,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final type in ActivityType.values)
                  ChoiceChip(
                    avatar: Icon(type.icon, size: 18),
                    label: Text(type.label),
                    selected: type == _type,
                    onSelected: (_) => _selectType(type),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _title,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: _type == ActivityType.custom
                    ? 'Activity name'
                    : 'Title',
              ),
              validator: (v) => validateRequired(v, 'Title'),
            ),
            const SizedBox(height: 16),
            DateField(
              label: 'Date',
              value: _date,
              onChanged: (d) => setState(() => _date = d),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _duration,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Duration (minutes)',
              ),
              validator: (v) => validateInt(v, 'Duration', min: 1, max: 1440),
            ),
            if (_type.usesDistance) ...[
              const SizedBox(height: 16),
              TextFormField(
                controller: _distance,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: distanceRequired
                      ? 'Distance (km)'
                      : 'Distance (km, optional)',
                ),
                validator: (v) => validateDecimal(
                  v,
                  'Distance',
                  required: distanceRequired,
                  max: 1000,
                ),
              ),
            ],
            const SizedBox(height: 16),
            TextFormField(
              controller: _calories,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Calories burned (optional)',
              ),
              validator: (v) => validateInt(
                v,
                'Calories',
                required: false,
                min: 0,
                max: 20000,
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _notes,
              minLines: isGym ? 4 : 2,
              maxLines: 8,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: 'Notes (optional)',
                hintText: isGym ? 'Exercises, sets, reps, weights…' : null,
                alignLabelWithHint: true,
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
                  : Text(_isEditing ? 'Save changes' : 'Save activity'),
            ),
          ],
        ),
      ),
    );
  }
}
