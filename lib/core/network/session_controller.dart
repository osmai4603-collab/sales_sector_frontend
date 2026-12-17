import 'dart:async';
import 'dart:convert';

enum SessionEvent { expired, restored, loggedOut }

class SessionScope {
  const SessionScope({
    this.tenantId = '',
    this.companyId = '',
    this.userId = '',
    this.roles = const {},
    this.permissions = const {},
    this.authenticated = false,
  });

  final String tenantId;
  final String companyId;
  final String userId;
  final Set<String> roles;
  final Set<String> permissions;
  final bool authenticated;

  bool get isAuthenticated => authenticated;

  static const _rolePermissions = <String, Set<String>>{
    'Sales Representative': {'sales.read', 'sales.create'},
    'Sales Manager': {
      'sales.read',
      'sales.create',
      'sales.modify',
      'sales.approve',
      'pricing.read',
      'discount.approve',
    },
    'Sales Accountant': {'sales.read', 'pricing.read'},
    'Cashier': {'sales.read', 'sales.payment.record'},
    'Sales Auditor': {
      'sales.read',
      'pricing.read',
      'customer.read',
      'audit.read',
    },
    'Integration Operator': {'integration.retry', 'integration.reconcile'},
    'System Administrator': {'system.admin'},
  };

  static Set<String> permissionsForRoles(Iterable<String> roles) {
    final permissions = <String>{};
    for (final role in roles) {
      permissions.addAll(_rolePermissions[role] ?? const {});
    }
    return permissions;
  }

  bool hasPermission(String permission) {
    final rolePermissions = permissionsForRoles(roles);
    final isSystemAdmin =
        roles.contains('System Administrator') ||
        roles.contains('system.admin') ||
        roles.contains('*') ||
        permissions.contains('system.admin');
    return isSystemAdmin ||
        permissions.contains(permission) ||
        roles.contains(permission) ||
        rolePermissions.contains(permission);
  }

  bool hasAnyPermission(List<String> required) => required.any(hasPermission);

  factory SessionScope.unauthenticated() => const SessionScope();

  factory SessionScope.fromJwtToken({required String token, String? userId}) {
    final claims = _decodeJwtClaims(token);
    if (claims == null) {
      return SessionScope(
        userId: userId?.trim() ?? '',
        authenticated: token.isNotEmpty,
      );
    }

    String claim(List<String> keys) {
      for (final key in keys) {
        final value = claims[key];
        if (value != null && value.toString().trim().isNotEmpty) {
          return value.toString().trim();
        }
      }
      return '';
    }

    Set<String> claimSet(List<String> keys) {
      for (final key in keys) {
        final value = claims[key];
        if (value is List) {
          return value
              .map((item) => item.toString().trim())
              .where((item) => item.isNotEmpty)
              .toSet();
        }
        if (value is String && value.trim().isNotEmpty) {
          return value
              .split(RegExp(r'[,\s]+'))
              .where((item) => item.isNotEmpty)
              .toSet();
        }
      }
      return const {};
    }

    final resolvedUserId = (userId?.trim().isNotEmpty == true
        ? userId!.trim()
        : claim(const ['sub', 'user_id', 'userId']));
    final tenantId = claim(const ['tenant_id', 'tenantId', 'tid']);
    final companyId = claim(const ['company_id', 'companyId']);
    final roles = claimSet(const ['roles', 'role', 'groups']);
    final permissions = claimSet(const ['permissions', 'permissions_claim']);

    return SessionScope(
      tenantId: tenantId,
      companyId: companyId,
      userId: resolvedUserId,
      roles: roles,
      permissions: permissions,
      authenticated:
          resolvedUserId.isNotEmpty ||
          tenantId.isNotEmpty ||
          companyId.isNotEmpty ||
          claims.isNotEmpty,
    );
  }

  static Map<String, dynamic>? _decodeJwtClaims(String token) {
    final parts = token.split('.');
    if (parts.length != 3) return null;
    try {
      final normalized = base64Url.normalize(parts[1]);
      final payload = utf8.decode(base64Url.decode(normalized));
      final decoded = jsonDecode(payload);
      return decoded is Map<String, dynamic>
          ? decoded
          : Map<String, dynamic>.from(decoded as Map);
    } catch (_) {
      return null;
    }
  }
}

class SessionController {
  final _controller = StreamController<SessionEvent>.broadcast();

  Stream<SessionEvent> get stream => _controller.stream;
  SessionEvent? latestEvent;
  SessionScope scope = SessionScope.unauthenticated();
  bool get isExpired => latestEvent == SessionEvent.expired;
  bool get isAuthenticated => scope.isAuthenticated && !isExpired;

  void emit(SessionEvent event) {
    latestEvent = event;
    _controller.add(event);
  }

  void updateScope(SessionScope nextScope) {
    scope = nextScope;
  }

  void restore(SessionScope nextScope) {
    scope = nextScope;
    emit(SessionEvent.restored);
  }

  void expire() {
    emit(SessionEvent.expired);
  }

  void logOut() {
    scope = SessionScope.unauthenticated();
    emit(SessionEvent.loggedOut);
  }

  void dispose() {
    _controller.close();
  }
}
