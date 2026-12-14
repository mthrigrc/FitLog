import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/validators.dart';
import '../../models/user_profile.dart';
import '../../services/profile_service.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/state_views.dart';

/// The Profile tab: editable name, height and goal, plus app information.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _height = TextEditingController();
  final _goal = TextEditingController();

  bool _loading = true;
  bool _saving = false;
  String? _loadError;
  DateTime? _createdAt; // kept from the first save

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _name.dispose();
    _height.dispose();
    _goal.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _loadError = null;
    });
    try {
      final profile = await ProfileService().get();
      if (!mounted) return;
      setState(() {
        _createdAt = profile?.createdAt;
        _name.text = profile?.name ?? '';
        _height.text = profile?.height == null
            ? ''
            : formatNumber(profile!.height!, decimals: 1);
        _goal.text = profile?.fitnessGoal ?? '';
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loadError = e.toString();
        _loading = false;
      });
    }
  }

  String? _textOrNull(TextEditingController c) {
    final text = c.text.trim();
    return text.isEmpty ? null : text;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _saving = true);
    try {
      await ProfileService().save(
        UserProfile(
          name: _textOrNull(_name),
          height: parseDecimal(_height.text),
          fitnessGoal: _textOrNull(_goal),
          createdAt: _createdAt ?? DateTime.now(),
        ),
      );
      _createdAt ??= DateTime.now();
      if (mounted) showMessage(context, 'Profile saved');
    } catch (e) {
      if (mounted) showMessage(context, e.toString());
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: _loading
          ? const LoadingView()
          : _loadError != null
          ? ErrorState(message: _loadError!, onRetry: _load)
          : _form(context),
    );
  }

  Widget _form(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurface.withValues(alpha: 0.6);
    return Form(
      key: _formKey,
      child: ListView(
        padding: AppConstants.pagePadding,
        children: [
          Center(
            child: CircleAvatar(
              radius: 36,
              backgroundColor: theme.colorScheme.primary.withValues(
                alpha: 0.15,
              ),
              foregroundColor: theme.colorScheme.primary,
              child: const Icon(Icons.person, size: 40),
            ),
          ),
          const SizedBox(height: 24),
          TextFormField(
            controller: _name,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(labelText: 'Name'),
            validator: (v) => (v ?? '').trim().isEmpty
                ? null
                : validateRequired(v, 'Name', maxLength: 40),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _height,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(labelText: 'Height (cm)'),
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
            controller: _goal,
            minLines: 2,
            maxLines: 4,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'Fitness goal',
              hintText: 'e.g. Run 10 km without stopping',
              alignLabelWithHint: true,
            ),
            validator: (v) =>
                (v ?? '').length > 200 ? 'Goal is too long (max 200)' : null,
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
                : const Text('Save profile'),
          ),
          const SizedBox(height: 24),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('About', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 8),
                  Text(
                    '${AppConstants.appName} v${AppConstants.appVersion}',
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'A personal fitness tracker. All your data is stored '
                    'on this device and works without internet.',
                    style: theme.textTheme.bodyMedium?.copyWith(color: muted),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
