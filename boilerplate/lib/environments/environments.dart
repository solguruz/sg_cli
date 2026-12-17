const currentEnvironment = String.fromEnvironment('APP_FLAVOR');

class Environments {
  Environments._();

  static const String local = 'local';
  static const String dev = 'dev';
  static const String stage = 'stage';
  static const String prod = 'prod';
}

const apiBaseUrls = {
  Environments.local: 'http://ip:port/api',
  Environments.dev: 'https://domain/api',
  Environments.stage: 'https://domain/api',
  Environments.prod: 'https://domain/api',
};
const staticTokens = {
  Environments.local: "static_token",
  Environments.dev: "static_token",
  Environments.stage: "static_token",
  Environments.prod: "static_token",
};
const deeplinkBaseUrls = {
  Environments.local: 'deep_link_without_https_or_www',
  Environments.dev: 'deep_link_without_https_or_www',
  Environments.stage: 'deep_link_without_https_or_www',
  Environments.prod: 'deep_link_without_https_or_www',
};
