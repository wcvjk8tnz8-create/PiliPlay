import 'package:material_ui/material_ui.dart';

/// SwiftUI 观感适配层 —— **纯视图层**。
///
/// 这是对 ThemeData 的二次整形，不是重写前端：
///   · 不碰 lib/http/、WBI 签名、buvid 激活、bili_ticket、dm_img
///   · 不碰 lib/pages/login/、二维码、登录态与凭据存储
///   · 不碰 Hive / 路由 / 播放器 / 弹幕数据层
///   · 只调整控件外观：磨砂导航栏、连续圆角分组、无墨水波纹、
///     胶囊按钮、iOS 分隔线、告警与底部表圆角、文本选择色
///
/// 由 ThemeUtils.getThemeData 在返回前调用。默认只在 iOS 生效，
/// Android 保持原有 Material / Flutter 观感（关于页可手动切换）。
abstract final class SwiftUIStyle {
  static const double _cardRadius = 14.0;
  static const double _sheetRadius = 24.0;

  static ThemeData apply(ThemeData base) {
    final scheme = base.colorScheme;
    final cardShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(_cardRadius),
    );

    return base.copyWith(
      // iOS 没有 Material 的墨水扩散与 hover 高亮
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      hoverColor: Colors.transparent,

      // 磨砂感导航栏：无阴影、无 surfaceTint、居中 17pt 标题
      appBarTheme: base.appBarTheme.copyWith(
        backgroundColor: scheme.surface.withValues(alpha: 0.92),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: base.appBarTheme.titleTextStyle?.copyWith(
          fontSize: 17,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.4,
        ),
      ),

      // InsetGrouped 风格的圆角卡片 / 列表行
      cardTheme: base.cardTheme.copyWith(
        shape: cardShape,
        elevation: 0,
        shadowColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        clipBehavior: Clip.antiAlias,
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      ),
      listTileTheme: base.listTileTheme.copyWith(
        shape: cardShape,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
        minVerticalPadding: 12,
      ),

      // iOS alert / sheet：大圆角、细分隔、柔和背景
      dialogTheme: base.dialogTheme.copyWith(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(_sheetRadius),
        ),
        backgroundColor: scheme.surfaceContainerHigh,
        elevation: 0,
        shadowColor: Colors.transparent,
      ),
      bottomSheetTheme: base.bottomSheetTheme.copyWith(
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(_sheetRadius),
          ),
        ),
        backgroundColor: scheme.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      popupMenuTheme: base.popupMenuTheme.copyWith(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(_cardRadius),
        ),
        elevation: 0,
        surfaceTintColor: Colors.transparent,
      ),

      // 浮动静音提示条，取代贴底 Material SnackBar
      snackBarTheme: base.snackBarTheme.copyWith(
        behavior: SnackBarBehavior.floating,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(_cardRadius),
        ),
        insetPadding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
      ),

      // 底栏：无 elevation、无 tint、半透明
      navigationBarTheme: base.navigationBarTheme.copyWith(
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        backgroundColor: scheme.surface.withValues(alpha: 0.94),
      ),

      // 开关 / 滑块：去掉 M3 对勾与描边，收细轨道
      switchTheme: base.switchTheme.copyWith(
        trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
        thumbColor: WidgetStatePropertyAll(Colors.white),
        trackColor: WidgetStateProperty.resolveWith((states) {
          return states.contains(WidgetState.selected)
              ? scheme.primary
              : scheme.surfaceContainerHighest;
        }),
      ),
      sliderTheme: base.sliderTheme.copyWith(
        trackHeight: 4,
        activeTrackColor: scheme.primary,
        inactiveTrackColor: scheme.surfaceContainerHighest,
        thumbColor: scheme.primary,
      ),

      // 0.5pt 分隔线（iOS separator）
      dividerTheme: base.dividerTheme.copyWith(
        thickness: 0.5,
        space: 0.5,
        color: scheme.outlineVariant.withValues(alpha: 0.55),
      ),

      // 胶囊按钮
      filledButtonTheme: FilledButtonThemeData(
        style: ButtonStyle(
          shape: const WidgetStatePropertyAll(StadiumBorder()),
          shadowColor: const WidgetStatePropertyAll(Colors.transparent),
          elevation: const WidgetStatePropertyAll(0),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: ButtonStyle(
          shape: const WidgetStatePropertyAll(StadiumBorder()),
        ),
      ),

      // 文本选择手柄 / 光标跟随品牌粉
      textSelectionTheme: base.textSelectionTheme.copyWith(
        cursorColor: scheme.primary,
        selectionColor: scheme.primary.withValues(alpha: 0.24),
        selectionHandleColor: scheme.primary,
      ),

      // Cupertino 侧（项目已引入 cupertino_ui）同步强调色
      cupertinoOverrideTheme: base.cupertinoOverrideTheme?.copyWith(
        primaryColor: scheme.primary,
      ),
    );
  }
}
