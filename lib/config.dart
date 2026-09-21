/// 全局配置。
library;

/// 行程有谱后端(azurekiln-tripwise-server)地址。
/// 真机联调改为电脑的局域网 IP;服务器启动方式见后端项目 README。
const String kApiBaseUrl = String.fromEnvironment(
  'TRIPWISE_API',
  defaultValue: 'http://192.168.68.78:8787',
);

/// 认证请求超时:超时视为服务不可达,登录/注册自动回落本地模式。
const Duration kApiTimeout = Duration(milliseconds: 2500);
