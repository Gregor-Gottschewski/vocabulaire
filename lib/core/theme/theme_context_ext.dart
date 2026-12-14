import 'package:material_ui/material_ui.dart';

import 'package:vocabulaire/core/theme/app_colors.dart';

extension AppThemeX on BuildContext {
  AppColors get colors => Theme.of(this).extension<AppColors>()!;
}
