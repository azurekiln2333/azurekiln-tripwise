import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:tripwise/l10n/app_localizations.dart';
import '../services/api_client.dart';
import '../services/auth_service.dart';
import '../services/huawei_auth_bridge.dart';

/// 登录 / 注册界面(MD3):SegmentedButton 切换模式,提交结果用
/// 字段级 errorText 与 SnackBar 反馈。注册或登录成功后,由
/// AuthService.notifyListeners 驱动上层自动切换到已登录视图。
class LoginView extends StatefulWidget {
  const LoginView({this.onAuthenticated, super.key});

  final VoidCallback? onAuthenticated;

  @override
  State<LoginView> createState() => _LoginViewState();
}

enum _AuthMode { login, register }

class _LoginViewState extends State<LoginView> {
  _AuthMode _mode = _AuthMode.login;

  final TextEditingController _accountController = TextEditingController();
  final TextEditingController _nicknameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmController = TextEditingController();

  bool _obscurePassword = true;
  bool _submitting = false;
  String? _accountError;
  String? _nicknameError;
  String? _passwordError;
  String? _confirmError;

  /// null=检测中 'offline'=不可达 其余=服务端 authMode(gateway/local)。
  String? _backendMode;

  @override
  void initState() {
    super.initState();
    _detectBackend();
  }

  Future<void> _detectBackend() async {
    final String? mode = await ApiClient.instance.healthMode();
    if (mounted) setState(() => _backendMode = mode ?? 'offline');
  }

  @override
  void dispose() {
    _accountController.dispose();
    _nicknameController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_submitting) return;
    final AuthService auth = AuthService.instance;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String account = _accountController.text;
    final String password = _passwordController.text;

    if (_mode == _AuthMode.login) {
      setState(() {
        _accountError = _authErrorMessage(auth.validateAccount(account));
        _passwordError = _authErrorMessage(auth.validatePassword(password));
        _nicknameError = null;
        _confirmError = null;
      });
      if (_accountError != null || _passwordError != null) return;
      setState(() => _submitting = true);
      final AuthErrorCode? error = await auth.login(
        account: account,
        password: password,
      );
      if (!mounted) return;
      setState(() => _submitting = false);
      if (error != null) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(_authErrorMessage(error)!)));
      } else {
        widget.onAuthenticated?.call();
      }
      return;
    }

    final String confirm = _confirmController.text;
    setState(() {
      _accountError = _authErrorMessage(auth.validateAccount(account));
      _nicknameError = _authErrorMessage(
        auth.validateNickname(_nicknameController.text),
      );
      _passwordError = _authErrorMessage(auth.validatePassword(password));
      _confirmError = confirm == password ? null : l10n.loginPasswordMismatch;
    });
    if (_accountError != null ||
        _nicknameError != null ||
        _passwordError != null ||
        _confirmError != null) {
      return;
    }
    setState(() => _submitting = true);
    final AuthErrorCode? error = await auth.register(
      account: account,
      nickname: _nicknameController.text,
      password: password,
    );
    if (!mounted) return;
    setState(() => _submitting = false);
    if (error != null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(_authErrorMessage(error)!)));
    } else {
      widget.onAuthenticated?.call();
    }
  }

  Future<void> _huaweiLogin() async {
    if (_submitting) return;
    final AppLocalizations l10n = AppLocalizations.of(context);
    setState(() => _submitting = true);
    AuthErrorCode? authError;
    String? error;
    try {
      final String? code = await HuaweiAuthBridge.instance.login();
      if (code == null || code.isEmpty) {
        authError = AuthErrorCode.huaweiAuthorizationIncomplete;
      } else {
        authError = await AuthService.instance.loginWithHuaweiAuthorizationCode(
          code,
        );
      }
    } on MissingPluginException {
      error = l10n.loginHuaweiHarmonyOnly;
    } on PlatformException {
      authError = AuthErrorCode.huaweiLoginFailed;
    } catch (_) {
      authError = AuthErrorCode.huaweiLoginFailed;
    }
    if (!mounted) return;
    setState(() => _submitting = false);
    error ??= _authErrorMessage(authError);
    if (error != null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(error)));
    } else {
      widget.onAuthenticated?.call();
    }
  }

  String? _authErrorMessage(AuthErrorCode? code) {
    if (code == null) return null;
    final AppLocalizations l10n = AppLocalizations.of(context);
    return switch (code) {
      AuthErrorCode.accountRequired => l10n.loginAccountRequired,
      AuthErrorCode.accountInvalid => l10n.loginAccountInvalid,
      AuthErrorCode.nicknameRequired => l10n.loginNicknameRequired,
      AuthErrorCode.nicknameTooLong => l10n.loginNicknameTooLong,
      AuthErrorCode.passwordTooShort => l10n.loginPasswordTooShort,
      AuthErrorCode.registrationFailed => l10n.loginRegistrationFailed,
      AuthErrorCode.registrationSucceededAutoLoginFailed =>
        l10n.loginRegistrationSucceededAutoLoginFailed,
      AuthErrorCode.accountAlreadyRegistered =>
        l10n.loginAccountAlreadyRegistered,
      AuthErrorCode.invalidCredentials => l10n.loginInvalidCredentials,
      AuthErrorCode.huaweiAuthorizationIncomplete =>
        l10n.loginHuaweiAuthorizationIncomplete,
      AuthErrorCode.cloudUnavailable => l10n.loginCloudUnavailable,
      AuthErrorCode.huaweiLoginFailed => l10n.loginHuaweiLoginFailed,
      AuthErrorCode.missingAccessToken => l10n.loginServiceResponseInvalid,
    };
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool isRegister = _mode == _AuthMode.register;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 32, 24, 32),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Icon(Icons.explore_outlined, size: 52, color: colors.primary),
              const SizedBox(height: 12),
              Text(
                l10n.appTitle,
                textAlign: TextAlign.center,
                style: text.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                l10n.loginTagline,
                textAlign: TextAlign.center,
                style: text.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                key: const ValueKey<String>('huaweiLogin'),
                onPressed: _submitting ? null : _huaweiLogin,
                icon: const Icon(Icons.account_circle_outlined),
                label: Text(l10n.loginHuaweiOneTap),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Expanded(child: Divider()),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text(
                      l10n.loginOrRegularAccount,
                      style: text.labelSmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ),
                  const Expanded(child: Divider()),
                ],
              ),
              const SizedBox(height: 12),
              SegmentedButton<_AuthMode>(
                segments: [
                  ButtonSegment(
                    value: _AuthMode.login,
                    label: Text(l10n.loginAction),
                    icon: Icon(Icons.login),
                  ),
                  ButtonSegment(
                    value: _AuthMode.register,
                    label: Text(l10n.loginRegisterAction),
                    icon: Icon(Icons.person_add_alt_outlined),
                  ),
                ],
                selected: {_mode},
                onSelectionChanged: (Set<_AuthMode> selection) => setState(() {
                  _mode = selection.first;
                  _accountError = null;
                  _nicknameError = null;
                  _passwordError = null;
                  _confirmError = null;
                }),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: _accountController,
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.username],
                decoration: InputDecoration(
                  labelText: l10n.loginAccountLabel,
                  hintText: l10n.loginAccountHint,
                  prefixIcon: const Icon(Icons.person_outline),
                  errorText: _accountError,
                ),
              ),
              if (isRegister) ...[
                const SizedBox(height: 14),
                TextField(
                  controller: _nicknameController,
                  decoration: InputDecoration(
                    labelText: l10n.loginNicknameLabel,
                    hintText: l10n.loginNicknameHint,
                    prefixIcon: const Icon(Icons.badge_outlined),
                    errorText: _nicknameError,
                  ),
                ),
              ],
              const SizedBox(height: 14),
              TextField(
                controller: _passwordController,
                obscureText: _obscurePassword,
                autofillHints: const [AutofillHints.password],
                decoration: InputDecoration(
                  labelText: l10n.loginPasswordLabel,
                  prefixIcon: const Icon(Icons.lock_outline),
                  errorText: _passwordError,
                  suffixIcon: IconButton(
                    tooltip: _obscurePassword
                        ? l10n.loginShowPassword
                        : l10n.loginHidePassword,
                    onPressed: () =>
                        setState(() => _obscurePassword = !_obscurePassword),
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                    ),
                  ),
                ),
              ),
              if (isRegister) ...[
                const SizedBox(height: 14),
                TextField(
                  controller: _confirmController,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: l10n.loginConfirmPasswordLabel,
                    prefixIcon: const Icon(Icons.lock_reset_outlined),
                    errorText: _confirmError,
                  ),
                ),
              ],
              const SizedBox(height: 24),
              FilledButton(
                key: const ValueKey<String>('authSubmit'),
                onPressed: _submitting ? null : _submit,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Text(
                    isRegister ? l10n.loginRegisterAction : l10n.loginAction,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                _backendMode == 'offline'
                    ? l10n.loginBackendOffline
                    : _backendMode == 'local'
                    ? l10n.loginBackendLocal
                    : _backendMode == 'gateway'
                    ? l10n.loginBackendGateway
                    : l10n.loginBackendChecking,
                textAlign: TextAlign.center,
                style: text.labelSmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
