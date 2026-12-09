/// 由 `scripts/bump.py` 从 VERSION 生成，请勿手改。
///
/// 0.2.1-beta 起版本只有**三段**，不再有第四段；应用内显示必须以这里
/// 为准，而不是 BuildConfig.versionName（它由 CI 从 pubspec 注入，
/// Android 还会追加 commit hash，曾导致「VERSION 是 0.2.1 但显示 0.2.0」）。
abstract final class VersionInfo {
  static const String version = '0.2.4-beta';
  static const String channel = 'beta';
  static const String three = '0.2.4';
  static const int build = 16;
}
