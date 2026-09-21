import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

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
    final String account = _accountController.text;
    final String password = _passwordController.text;

    if (_mode == _AuthMode.login) {
      setState(() {
        _accountError = auth.validateAccount(account);
        _passwordError = auth.validatePassword(password);
        _nicknameError = null;
        _confirmError = null;
      });
      if (_accountError != null || _passwordError != null) return;
      setState(() => _submitting = true);
      final String? error = await auth.login(
        account: account,
        password: password,
      );
      if (!mounted) return;
      setState(() => _submitting = false);
      if (error != null) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(error)));
      } else {
        widget.onAuthenticated?.call();
      }
      return;
    }

    final String confirm = _confirmController.text;
    setState(() {
      _accountError = auth.validateAccount(account);
      _nicknameError = auth.validateNickname(_nicknameController.text);
      _passwordError = auth.validatePassword(password);
      _confirmError = confirm == password ? null : '两次输入的密码不一致';
    });
    if (_accountError != null ||
        _nicknameError != null ||
        _passwordError != null ||
        _confirmError != null) {
      return;
    }
    setState(() => _submitting = true);
    final String? error = await auth.register(
      account: account,
      nickname: _nicknameController.text,
      password: password,
    );
    if (!mounted) return;
    setState(() => _submitting = false);
    if (error != null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(error)));
    } else {
      widget.onAuthenticated?.call();
    }
  }

  Future<void> _huaweiLogin() async {
    if (_submitting) return;
    setState(() => _submitting = true);
    String? error;
    try {
      final String? code = await HuaweiAuthBridge.instance.login();
      if (code == null || code.isEmpty) {
        error = '华为账号登录未完成';
      } else {
        error = await AuthService.instance.loginWithHuaweiAuthorizationCode(
          code,
        );
      }
    } on MissingPluginException {
      error = '华为账号登录仅支持 HarmonyOS 设备';
    } on PlatformException catch (e) {
      error = e.message == null || e.message!.isEmpty
          ? '华为账号登录失败'
          : '华为账号登录失败: ${e.message}';
    } catch (_) {
      error = '华为账号登录失败,请改用普通账号登录';
    }
    if (!mounted) return;
    setState(() => _submitting = false);
    if (error != null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(error)));
    } else {
      widget.onAuthenticated?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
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
                '行程有谱',
                textAlign: TextAlign.center,
                style: text.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '登录后同步你的行程与收藏',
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
                label: const Text('华为账号一键登录'),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Expanded(child: Divider()),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text(
                      '或使用普通账号',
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
                segments: const [
                  ButtonSegment(
                    value: _AuthMode.login,
                    label: Text('登录'),
                    icon: Icon(Icons.login),
                  ),
                  ButtonSegment(
                    value: _AuthMode.register,
                    label: Text('注册'),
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
                  labelText: '账号',
                  hintText: '手机号或邮箱',
                  prefixIcon: const Icon(Icons.person_outline),
                  errorText: _accountError,
                ),
              ),
              if (isRegister) ...[
                const SizedBox(height: 14),
                TextField(
                  controller: _nicknameController,
                  decoration: InputDecoration(
                    labelText: '昵称',
                    hintText: '在应用里展示的名字',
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
                  labelText: '密码',
                  prefixIcon: const Icon(Icons.lock_outline),
                  errorText: _passwordError,
                  suffixIcon: IconButton(
                    tooltip: _obscurePassword ? '显示密码' : '隐藏密码',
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
                    labelText: '确认密码',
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
                  child: Text(isRegister ? '注 册' : '登 录'),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                _backendMode == 'offline'
                    ? '未检测到行程有谱云服务,账号仅保存在本机'
                    : _backendMode == 'local'
                    ? '已连接行程有谱云服务'
                    : _backendMode == 'gateway'
                    ? '已连接行程有谱云(联动 azurekiln-oauth2 网关)'
                    : '正在检测云服务…',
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
