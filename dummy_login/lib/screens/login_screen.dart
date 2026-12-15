import 'package:material_ui/material_ui.dart';

import '../analytics/analytics_service.dart';

/// Dummy credentials - no backend involved.
const kDemoEmail = 'demo@example.com';
const kDemoPassword = 'Password@123';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, required this.analytics, this.onSuccess});

  final AnalyticsService analytics;
  final VoidCallback? onSuccess;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _obscure = true;
  bool _loading = false;
  String? _error;

  AnalyticsService get _a => widget.analytics;

  @override
  void initState() {
    super.initState();
    _a.track(AnalyticsEvents.pageView,
        {'page_title': 'Login', 'page_location': 'login'});
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    _a.track(AnalyticsEvents.loginButtonClick, {'method': 'email'});
    setState(() => _error = null);

    if (!_formKey.currentState!.validate()) {
      _a.track(AnalyticsEvents.validationError, {'method': 'email'});
      return;
    }

    _a.track(AnalyticsEvents.loginAttempt, {'method': 'email'});
    setState(() => _loading = true);
    await Future<void>.delayed(const Duration(milliseconds: 800)); // fake call
    if (!mounted) return;

    final ok = _email.text.trim().toLowerCase() == kDemoEmail &&
        _password.text == kDemoPassword;
    setState(() => _loading = false);

    if (ok) {
      _a.track(AnalyticsEvents.loginSuccess, {'method': 'email'});
      widget.onSuccess?.call();
    } else {
      _a.track(AnalyticsEvents.loginFailure,
          {'method': 'email', 'error_reason': 'invalid_credentials'});
      setState(() => _error = 'Invalid email or password.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              theme.colorScheme.primary,
              theme.colorScheme.tertiary,
            ],
          ),
        ),
        child: SafeArea(
          child: LayoutBuilder(builder: (context, c) {
            final wide = c.maxWidth >= 900;
            final card = _buildCard(theme);
            return Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: wide
                    ? Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const SizedBox(width: 380, child: _Hero()),
                          const SizedBox(width: 48),
                          SizedBox(width: 420, child: card),
                        ],
                      )
                    : ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 440),
                        child: card,
                      ),
              ),
            );
          }),
        ),
      ),
    );
  }

  Widget _buildCard(ThemeData theme) {
    return Card(
      elevation: 8,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Sign in',
                  style: theme.textTheme.headlineMedium
                      ?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text('Use the demo credentials below to test.',
                  style: theme.textTheme.bodyMedium),
              const SizedBox(height: 20),
              TextFormField(
                key: const Key('email'),
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.email],
                decoration: const InputDecoration(
                  labelText: 'Email',
                  prefixIcon: Icon(Icons.email_outlined),
                  border: OutlineInputBorder(),
                ),
                validator: (v) {
                  final t = v?.trim() ?? '';
                  if (t.isEmpty) return 'Enter your email';
                  if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(t)) {
                    return 'Enter a valid email';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                key: const Key('password'),
                controller: _password,
                obscureText: _obscure,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _loading ? null : _submit(),
                autofillHints: const [AutofillHints.password],
                decoration: InputDecoration(
                  labelText: 'Password',
                  prefixIcon: const Icon(Icons.lock_outline),
                  border: const OutlineInputBorder(),
                  suffixIcon: IconButton(
                    tooltip: _obscure ? 'Show password' : 'Hide password',
                    icon: Icon(
                        _obscure ? Icons.visibility_off : Icons.visibility),
                    onPressed: () {
                      setState(() => _obscure = !_obscure);
                      _a.track(AnalyticsEvents.passwordToggle,
                          {'visible': !_obscure});
                    },
                  ),
                ),
                validator: (v) => (v == null || v.isEmpty)
                    ? 'Enter your password'
                    : (v.length < 6 ? 'At least 6 characters' : null),
              ),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(_error!,
                    key: const Key('error'),
                    style: TextStyle(color: theme.colorScheme.error)),
              ],
              const SizedBox(height: 20),
              FilledButton(
                key: const Key('loginButton'),
                onPressed: _loading ? null : _submit,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: _loading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2))
                      : const Text('Login'),
                ),
              ),
              const SizedBox(height: 12),
              TextButton.icon(
                onPressed: () {
                  _email.text = kDemoEmail;
                  _password.text = kDemoPassword;
                },
                icon: const Icon(Icons.auto_fix_high, size: 18),
                label: const Text('Fill demo credentials'),
              ),
              Text('$kDemoEmail  /  $kDemoPassword',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero();

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context)
        .textTheme
        .displaySmall
        ?.copyWith(color: Colors.white, fontWeight: FontWeight.bold);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.shield_outlined, color: Colors.white, size: 64),
        const SizedBox(height: 16),
        Text('Welcome back', style: style),
        const SizedBox(height: 8),
        const Text('A demo login with GA4 + GTM event tracking.',
            style: TextStyle(color: Colors.white70, fontSize: 16)),
      ],
    );
  }
}
