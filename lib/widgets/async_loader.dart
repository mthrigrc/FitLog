import 'package:material_ui/material_ui.dart';

import '../core/database/database_helper.dart';
import 'state_views.dart';

/// Loads data and shows the right state: spinner, error with retry, or the
/// content from [builder]. It reloads automatically when:
///  - any database write happens (so all tabs stay in sync), or
///  - [reloadKey] changes (for example when a filter changes).
class AsyncLoader<T> extends StatefulWidget {
  const AsyncLoader({
    super.key,
    required this.load,
    required this.builder,
    this.reloadKey,
  });

  final Future<T> Function() load;
  final Widget Function(BuildContext context, T data) builder;
  final Object? reloadKey;

  @override
  State<AsyncLoader<T>> createState() => _AsyncLoaderState<T>();
}

class _AsyncLoaderState<T> extends State<AsyncLoader<T>> {
  late final ValueNotifier<int> _revision = DatabaseHelper.instance.revision;
  T? _data;
  bool _hasData = false;
  Object? _error;
  int _requestId = 0; // ignore answers from outdated requests

  @override
  void initState() {
    super.initState();
    _revision.addListener(_reload);
    _reload();
  }

  @override
  void didUpdateWidget(AsyncLoader<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.reloadKey != widget.reloadKey) _reload();
  }

  @override
  void dispose() {
    _revision.removeListener(_reload);
    super.dispose();
  }

  Future<void> _reload() async {
    final request = ++_requestId;
    try {
      final data = await widget.load();
      if (!mounted || request != _requestId) return;
      setState(() {
        _data = data;
        _hasData = true;
        _error = null;
      });
    } catch (e) {
      if (!mounted || request != _requestId) return;
      setState(() => _error = e);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_error != null && !_hasData) {
      return ErrorState(message: _error.toString(), onRetry: _reload);
    }
    if (!_hasData) return const LoadingView();
    return widget.builder(context, _data as T);
  }
}
