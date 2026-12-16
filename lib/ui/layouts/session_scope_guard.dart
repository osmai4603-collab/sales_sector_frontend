import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/network/session_controller.dart';
import '../widgets/session_expired_modal.dart';

class SessionScopeGuard extends StatefulWidget {
  const SessionScopeGuard({
    super.key,
    required this.controller,
    required this.child,
    this.onReauthenticate,
  });

  final SessionController controller;
  final Widget child;
  final Future<bool> Function()? onReauthenticate;

  @override
  State<SessionScopeGuard> createState() => _SessionScopeGuardState();
}

class _SessionScopeGuardState extends State<SessionScopeGuard> {
  StreamSubscription<SessionEvent>? _subscription;
  bool _expired = false;
  bool _reauthenticating = false;

  @override
  void initState() {
    super.initState();
    _expired = widget.controller.isExpired;
    _subscription = widget.controller.stream.listen((event) {
      if (!mounted) return;
      setState(() {
        if (event == SessionEvent.expired) {
          _expired = true;
        } else if (event == SessionEvent.restored) {
          _expired = false;
        }
      });
    });
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        widget.child,
        if (_expired)
          SessionExpiredModalOverlay(onReauthenticate: _reauthenticate),
      ],
    );
  }

  Future<void> _reauthenticate() async {
    if (_reauthenticating) return;
    setState(() => _reauthenticating = true);
    try {
      final reauthenticated =
          await (widget.onReauthenticate?.call() ?? Future.value(false));
      if (!mounted) return;
      if (reauthenticated) {
        widget.controller.emit(SessionEvent.restored);
      }
    } finally {
      if (mounted) setState(() => _reauthenticating = false);
    }
  }
}
