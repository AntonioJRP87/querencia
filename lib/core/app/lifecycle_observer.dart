import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:querencia/features/session/presentation/bloc/autosave_bloc.dart';

/// Tells the [AutosaveBloc] every time the app changes its lifecycle state
/// (foreground, background...).
///
/// It decides nothing and shows [child] as it is: it only sends events.
class LifecycleObserver extends StatefulWidget {
  /// Creates the observer around [child].
  const LifecycleObserver({required this.child, super.key});

  /// The part of the app being observed.
  final Widget child;

  @override
  State<LifecycleObserver> createState() => _LifecycleObserverState();
}

class _LifecycleObserverState extends State<LifecycleObserver> {
  late final AppLifecycleListener _listener;

  @override
  void initState() {
    super.initState();
    _listener = AppLifecycleListener(onStateChange: _onStateChange);
  }

  void _onStateChange(AppLifecycleState state) {
    context.read<AutosaveBloc>().add(AppLifecycleChanged(state));
  }

  @override
  void dispose() {
    _listener.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
