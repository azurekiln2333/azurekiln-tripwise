import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';

import 'api_client.dart';
import 'storage_bridge.dart';

/// 登录注册后端模式。
enum AuthBackend { unknown, remote, local }

/// Stable authentication outcomes; UI layers own localized wording.
enum AuthErrorCode {
  accountRequired,
  accountInvalid,
  nicknameRequired,
  nicknameTooLong,
  passwordTooShort,
  registrationFailed,
  registrationSucceededAutoLoginFailed,
  accountAlreadyRegistered,
  invalidCredentials,
  huaweiAuthorizationIncomplete,
  cloudUnavailable,
  huaweiLoginFailed,
  missingAccessToken,
}

/// 本地登录账号。云端模式下来自行程有谱服务(azurekiln-tripwise-server,
/// 背后联动 azurekiln-oauth2 网关);本地模式为纯本机账号。
class Account {
  const Account({required this.account, required this.nickname});

  final String account;
  final String nickname;
}

class _StoredUser {
  _StoredUser({
    required this.account,
    required this.nickname,
    required this.salt,
    required this.hash,
  });

  final String account;
  final String nickname;
  final String salt;
  final String hash;

  Map<String, dynamic> toJson() => {
    'account': account,
    'nickname': nickname,
    'salt': salt,
    'hash': hash,
  };

  factory _StoredUser.fromJson(Map<String, dynamic> json) => _StoredUser(
    account: json['account'] as String,
    nickname: json['nickname'] as String,
    salt: json['salt'] as String,
    hash: json['hash'] as String,
  );
}

/// 登录注册状态管理:账号数据与会话都通过 StorageBridge 落地。
/// 持久化失败(非 ohos 平台/测试环境)时退化为仅本次会话有效。
class AuthService extends ChangeNotifier {
  AuthService._();

  static final AuthService instance = AuthService._();

  /// 测试接缝:置 true 时跳过云端探测,直接使用本机账号(仅供测试)。
  @visibleForTesting
  static bool forceLocalBackend = false;

  static const String _usersFile = 'tripwise_users.json';
  static const String _sessionFile = 'tripwise_session.json';
  static const String _tokensFile = 'tripwise_tokens.json';

  final StorageBridge _storage = StorageBridge.instance;
  final Map<String, _StoredUser> _users = <String, _StoredUser>{};
  Account? _current;
  AuthBackend _backend = AuthBackend.unknown;
  String? _accessToken;
  String? _refreshToken;
  final Random _random = Random();

  Account? get current => _current;
  bool get isLoggedIn => _current != null;

  /// 当前认证通道:unknown 未检测 / remote 行程有谱云(联动 oauth2 网关)/ local 本机。
  AuthBackend get backend => _backend;
  String? get accessToken => _accessToken;

  /// 注册。成功返回 null,失败返回稳定错误码。
  /// 云端可达时走行程有谱服务,不可达时回落本机账号。
  Future<AuthErrorCode?> register({
    required String account,
    required String nickname,
    required String password,
  }) async {
    final AuthErrorCode? invalid =
        validateAccount(account) ??
        validateNickname(nickname) ??
        validatePassword(password);
    if (invalid != null) return invalid;
    final String key = account.trim().toLowerCase();

    if (!forceLocalBackend) {
      final ApiResponse? res = await ApiClient.instance.post(
        '/api/auth/register',
        {'account': key, 'nickname': nickname.trim(), 'password': password},
      );
      if (res != null) {
        if (!res.ok) return AuthErrorCode.registrationFailed;
        final AuthErrorCode? loginError = await _remoteLogin(key, password);
        if (loginError == null) return null;
        // 极少见:注册成功但登录失败(网关令牌端点异常),提示但注册已生效。
        return AuthErrorCode.registrationSucceededAutoLoginFailed;
      }
    }

    if (_users.containsKey(key)) return AuthErrorCode.accountAlreadyRegistered;

    final String salt = _newSalt();
    _users[key] = _StoredUser(
      account: key,
      nickname: nickname.trim(),
      salt: salt,
      hash: _hashPassword(password, salt),
    );
    _current = Account(account: key, nickname: nickname.trim());
    _backend = AuthBackend.local;
    notifyListeners();
    await _persistUsers();
    await _persistSession();
    return null;
  }

  /// 登录。成功返回 null,失败返回稳定错误码(不区分账号与密码错误)。
  Future<AuthErrorCode?> login({
    required String account,
    required String password,
  }) async {
    final AuthErrorCode? invalid =
        validateAccount(account) ?? validatePassword(password);
    if (invalid != null) return invalid;
    final String key = account.trim().toLowerCase();

    if (!forceLocalBackend) {
      final ApiResponse? res = await ApiClient.instance.post(
        '/api/auth/login',
        {'account': key, 'password': password},
      );
      if (res != null) {
        if (!res.ok) return AuthErrorCode.invalidCredentials;
        return _adoptRemoteTokens(res.body, fallbackNickname: key);
      }
    }

    final _StoredUser? user = _users[key];
    if (user == null) return AuthErrorCode.invalidCredentials;
    if (_hashPassword(password, user.salt) != user.hash) {
      return AuthErrorCode.invalidCredentials;
    }
    _current = Account(account: user.account, nickname: user.nickname);
    _backend = AuthBackend.local;
    notifyListeners();
    await _persistSession();
    return null;
  }

  /// 使用 HarmonyOS Account Kit 授权码登录,授权码只在服务端兑换。
  Future<AuthErrorCode?> loginWithHuaweiAuthorizationCode(String code) async {
    if (code.trim().isEmpty) {
      return AuthErrorCode.huaweiAuthorizationIncomplete;
    }
    final ApiResponse? res = await ApiClient.instance.post('/api/auth/huawei', {
      'authorizationCode': code.trim(),
    });
    if (res == null) return AuthErrorCode.cloudUnavailable;
    if (!res.ok) return AuthErrorCode.huaweiLoginFailed;
    return _adoptRemoteTokens(res.body, fallbackNickname: '华为用户');
  }

  /// 采纳服务端 OAuth2 形状的令牌响应并建立会话。
  Future<AuthErrorCode?> _adoptRemoteTokens(
    Map<String, dynamic> payload, {
    required String fallbackNickname,
  }) async {
    final String? access = payload['access_token'] as String?;
    if (access == null) return AuthErrorCode.missingAccessToken;
    final Map<String, dynamic> user =
        payload['user'] as Map<String, dynamic>? ?? <String, dynamic>{};
    final String account = user['account'] as String? ?? fallbackNickname;
    _current = Account(
      account: account,
      nickname: user['nickname'] as String? ?? account,
    );
    _accessToken = access;
    _refreshToken = payload['refresh_token'] as String?;
    _backend = AuthBackend.remote;
    notifyListeners();
    await _persistSession();
    await _storage.writeText(
      _tokensFile,
      jsonEncode(<String, dynamic>{
        'access_token': _accessToken,
        'refresh_token': _refreshToken,
      }),
    );
    return null;
  }

  Future<AuthErrorCode?> _remoteLogin(String account, String password) async {
    final ApiResponse? res = await ApiClient.instance.post('/api/auth/login', {
      'account': account,
      'password': password,
    });
    if (res == null) return AuthErrorCode.cloudUnavailable;
    if (!res.ok) return AuthErrorCode.invalidCredentials;
    return _adoptRemoteTokens(res.body, fallbackNickname: account);
  }

  Future<void> logout() async {
    if (_backend == AuthBackend.remote && _refreshToken != null) {
      // 服务端吊销令牌;失败不阻塞本地登出。
      await ApiClient.instance.post('/api/auth/logout', {
        'refresh_token': _refreshToken,
        'access_token': _accessToken,
      });
    }
    _current = null;
    _accessToken = null;
    _refreshToken = null;
    notifyListeners();
    await _storage.writeText(_sessionFile, '');
    await _storage.writeText(_tokensFile, '');
  }

  Future<void> load() async {
    final String? usersJson = await _storage.readText(_usersFile);
    if (usersJson != null && usersJson.isNotEmpty) {
      try {
        final Map<String, dynamic> decoded =
            jsonDecode(usersJson) as Map<String, dynamic>;
        for (final dynamic u
            in decoded['users'] as List<dynamic>? ?? <dynamic>[]) {
          final _StoredUser user = _StoredUser.fromJson(
            u as Map<String, dynamic>,
          );
          _users[user.account] = user;
        }
      } catch (_) {
        // 用户数据损坏时按无账号处理。
      }
    }
    final String? sessionJson = await _storage.readText(_sessionFile);
    if (sessionJson != null && sessionJson.isNotEmpty) {
      try {
        final Map<String, dynamic> session =
            jsonDecode(sessionJson) as Map<String, dynamic>;
        final String account = session['account'] as String;
        final _StoredUser? user = _users[account];
        _current = Account(
          account: account,
          nickname:
              (session['nickname'] as String?) ?? user?.nickname ?? account,
        );
        final String? tokensJson = await _storage.readText(_tokensFile);
        if (tokensJson != null && tokensJson.isNotEmpty) {
          final Map<String, dynamic> tokens =
              jsonDecode(tokensJson) as Map<String, dynamic>;
          _accessToken = tokens['access_token'] as String?;
          _refreshToken = tokens['refresh_token'] as String?;
          _backend = _refreshToken != null
              ? AuthBackend.remote
              : AuthBackend.local;
        } else {
          _backend = AuthBackend.local;
        }
      } catch (_) {
        _current = null;
      }
    }
    notifyListeners();
  }

  /// 仅测试用:清空内存状态。
  @visibleForTesting
  void reset() {
    _users.clear();
    _current = null;
    _accessToken = null;
    _refreshToken = null;
    _backend = AuthBackend.unknown;
    notifyListeners();
  }

  // ---------- 校验 ----------

  AuthErrorCode? validateAccount(String value) {
    final String v = value.trim();
    if (v.isEmpty) return AuthErrorCode.accountRequired;
    final bool isPhone = RegExp(r'^1[3-9]\d{9}$').hasMatch(v);
    final bool isEmail = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v);
    if (!isPhone && !isEmail) return AuthErrorCode.accountInvalid;
    return null;
  }

  AuthErrorCode? validateNickname(String value) {
    final String v = value.trim();
    if (v.isEmpty) return AuthErrorCode.nicknameRequired;
    if (v.length > 20) return AuthErrorCode.nicknameTooLong;
    return null;
  }

  AuthErrorCode? validatePassword(String value) {
    if (value.length < 6) return AuthErrorCode.passwordTooShort;
    return null;
  }

  String maskAccount(String account) {
    if (account.contains('@')) {
      final int at = account.indexOf('@');
      final String name = account.substring(0, at);
      final String domain = account.substring(at);
      final String head = name.substring(0, 1);
      return '$head***$domain';
    }
    if (account.length >= 7) {
      return '${account.substring(0, 3)}****${account.substring(account.length - 2)}';
    }
    return account;
  }

  // ---------- 内部工具 ----------

  Future<void> _persistUsers() async {
    final String json = jsonEncode(<String, dynamic>{
      'users': _users.values.map((_StoredUser u) => u.toJson()).toList(),
    });
    await _storage.writeText(_usersFile, json);
  }

  Future<void> _persistSession() async {
    if (_current == null) return;
    final String json = jsonEncode(<String, dynamic>{
      'account': _current!.account,
      'nickname': _current!.nickname,
    });
    await _storage.writeText(_sessionFile, json);
  }

  String _newSalt() {
    final StringBuffer buffer = StringBuffer();
    for (int i = 0; i < 4; i++) {
      buffer.write(_random.nextInt(0xFFFFFFFF).toRadixString(16));
    }
    return buffer.toString();
  }

  /// 本地口令摘要:FNV-1a 迭代混淆。仅用于本机存储的口令遮蔽,
  /// 不是密码学安全方案;接入后端后由服务端算法取代。
  String _hashPassword(String password, String salt) {
    int h1 = 0x1b873593;
    int h2 = 0x85ebca6b;
    String data = '$salt::$password';
    const int mask = 0x7FFFFFFFFFFFFFFF;
    for (int round = 0; round < 1024; round++) {
      for (int i = 0; i < data.length; i++) {
        final int c = data.codeUnitAt(i) + round;
        h1 = (h1 ^ c) * 0x01000193 & mask;
        h2 = (h2 + c * (i + 1)) & mask;
        h2 = (h2 << 7 | h2 >> 57) & mask;
      }
      h1 = (h1 + h2) & mask;
      data = '$h1$h2';
    }
    return '$h1-$h2';
  }
}
