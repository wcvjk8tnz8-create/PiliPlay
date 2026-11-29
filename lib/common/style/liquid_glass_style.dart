import 'package:material_ui/material_ui.dart';

import 'package:PiliPlus/common/style/liquid_glass.dart';
import 'package:PiliPlus/common/style/swiftui_style.dart';

/// 液态玻璃 ThemeData 适配层。
///
/// 复用 0.1.0 已通过编译的 `SwiftUIStyle.apply` 结构（磨砂导航、
/// 无墨水、连续圆角、胶囊按钮、浮动 SnackBar…），只把颜色换成
/// 半透明玻璃 + 深色渐变底可读的白字，并让 Scaffold 透明，
/// 好让 [LiquidGlassShell] 的彩色渐变透出来。
///
/// **纯视图层**：不碰接口 / WBI / buvid / bili_ticket / dm_img /
/// 二维码 / 登录 / 凭据 / Hive / 播放器 / 弹幕数据。
abstract final class LiquidGlassStyle {
  static ThemeData apply(ThemeData base) {
    final styled = SwiftUIStyle.apply(base);
    final glass = Colors.white.withValues(alpha: 0.08);
    const sheet = Color(0xCC171232);

    return styled.copyWith(
      // 让全局彩色渐变底透出来
      scaffoldBackgroundColor: Colors.transparent,
      canvasColor: Colors.transparent,
      colorScheme: styled.colorScheme.copyWith(
        outlineVariant: Colors.white.withValues(alpha: 0.16),
        surfaceContainerLow: glass,
        surfaceContainerHigh: Colors.white.withValues(alpha: 0.11),
      ),
      appBarTheme: styled.appBarTheme.copyWith(
        backgroundColor: glass,
        surfaceTintColor: Colors.transparent,
      ),
      cardTheme: styled.cardTheme.copyWith(
        color: glass,
        surfaceTintColor: Colors.transparent,
      ),
      listTileTheme: styled.listTileTheme.copyWith(
        iconColor: Colors.white.withValues(alpha: 0.92),
        textColor: Colors.white,
      ),
      dialogTheme: styled.dialogTheme.copyWith(backgroundColor: sheet),
      bottomSheetTheme: styled.bottomSheetTheme.copyWith(
        backgroundColor: sheet,
        surfaceTintColor: Colors.transparent,
      ),
      popupMenuTheme: styled.popupMenuTheme.copyWith(color: sheet),
      navigationBarTheme: styled.navigationBarTheme.copyWith(
        backgroundColor: Colors.white.withValues(alpha: 0.10),
        surfaceTintColor: Colors.transparent,
      ),
      snackBarTheme: styled.snackBarTheme.copyWith(backgroundColor: sheet),
      dividerTheme: styled.dividerTheme.copyWith(
        color: Colors.white.withValues(alpha: 0.14),
      ),
      textSelectionTheme: styled.textSelectionTheme.copyWith(
        cursorColor: LiquidGlassColors.brand,
        selectionColor:
            LiquidGlassColors.brand.withValues(alpha: 0.28),
        selectionHandleColor: LiquidGlassColors.brand,
      ),
    );
  }
}
