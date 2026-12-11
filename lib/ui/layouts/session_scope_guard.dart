import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/network/session_controller.dart';
import '../widgets/session_expired_modal.dart';

class SessionScope {
  const SessionScope({
    this.tenantId = 'tenant-01',
    this.companyId = 'comp-ye-01',
    this.userId = 'user-01',
    this.roles = const {
      'sales.read',
      'sales.create',
      'sales.modify',
      'sales.approve',
    },
  });

  final String tenantId;
  final String companyId;
  final String userId;
  final Set<String> roles;
}

class SessionScopeGuard extends StatefulWidget {
  const SessionScopeGuard({
    super.key,
    required this.controller,
    required this.child,
  });

  final SessionController controller;
  final Widget child;

  @override
  State<SessionScopeGuard> createState() => _SessionScopeGuardState();
}

class _SessionScopeGuardState extends State<SessionScopeGuard> {
  StreamSubscription<SessionEvent>? _subscription;
  bool _expired = false;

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
          SessionExpiredModalOverlay(
            onReauthenticate: () =>
                widget.controller.emit(SessionEvent.restored),
          ),
      ],
    );
  }
}
