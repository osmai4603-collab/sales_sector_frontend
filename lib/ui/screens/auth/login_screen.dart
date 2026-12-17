import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/auth/auth_service.dart';
import '../../../core/di/injection.dart';
import '../../../core/themes/design_tokens.dart';
import '../../../core/widgets/sales_action_button.dart';
import '../../routes/app_routes.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, this.authService});

  final AuthService? authService;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  late final AuthService _authService;
  bool _isSubmitting = false;
  String? _errorMessage;

  bool get _isArabic => Localizations.localeOf(context).languageCode == 'ar';

  @override
  void initState() {
    super.initState();
    _authService = widget.authService ?? sl<AuthService>();
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isSubmitting || !(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      final result = await _authService.login(
        _usernameController.text.trim(),
        _passwordController.text,
      );
      if (!mounted) return;
      if (result.isSuccess) {
        context.go(AppRoutes.reports);
      } else {
        setState(() => _errorMessage = result.error.message);
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = SalesThemeTokens.of(context);
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(tokens.spacing.medium),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Card(
                child: Padding(
                  padding: EdgeInsets.all(tokens.spacing.largeMedium),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _isArabic ? 'تسجيل الدخول' : 'Sign in',
                          style: textTheme.headlineSmall,
                        ),
                        SizedBox(height: tokens.spacing.extraSmall),
                        Text(
                          _isArabic
                              ? 'أدخل بيانات حسابك للمتابعة.'
                              : 'Enter your account credentials to continue.',
                          style: textTheme.bodyMedium?.copyWith(
                            color: tokens.colors.textSecondary,
                          ),
                        ),
                        SizedBox(height: tokens.spacing.largeMedium),
                        TextFormField(
                          controller: _usernameController,
                          textInputAction: TextInputAction.next,
                          autofillHints: const [AutofillHints.username],
                          decoration: InputDecoration(
                            labelText: _isArabic ? 'اسم المستخدم' : 'Username',
                          ),
                          validator: (value) =>
                              value == null || value.trim().isEmpty
                              ? (_isArabic
                                    ? 'اسم المستخدم مطلوب'
                                    : 'Username is required')
                              : null,
                        ),
                        SizedBox(height: tokens.spacing.small),
                        TextFormField(
                          controller: _passwordController,
                          obscureText: true,
                          textInputAction: TextInputAction.done,
                          autofillHints: const [AutofillHints.password],
                          onFieldSubmitted: (_) => _submit(),
                          decoration: InputDecoration(
                            labelText: _isArabic ? 'كلمة المرور' : 'Password',
                          ),
                          validator: (value) => value == null || value.isEmpty
                              ? (_isArabic
                                    ? 'كلمة المرور مطلوبة'
                                    : 'Password is required')
                              : null,
                        ),
                        if (_errorMessage != null) ...[
                          SizedBox(height: tokens.spacing.small),
                          Text(
                            _errorMessage!,
                            style: textTheme.bodyMedium?.copyWith(
                              color: tokens.colors.dangerFg,
                            ),
                          ),
                        ],
                        SizedBox(height: tokens.spacing.largeMedium),
                        SalesActionButton(
                          onPressed: _isSubmitting ? null : _submit,
                          label: _isArabic ? 'دخول' : 'Sign in',
                          loading: _isSubmitting,
                          expand: true,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
