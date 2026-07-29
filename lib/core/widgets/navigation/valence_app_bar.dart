import 'package:flutter/material.dart';

import '../../theme/text_styles.dart';

class ValenceAppBar extends StatelessWidget implements PreferredSizeWidget {
  const ValenceAppBar({
    super.key,
    this.title,
    this.titleWidget,
    this.showBackButton,
    this.onBackPressed,
    this.actions,
    this.centerTitle = false,
    this.backgroundColor,
  });

  final String? title;
  final Widget? titleWidget;
  final bool? showBackButton;
  final VoidCallback? onBackPressed;
  final List<Widget>? actions;
  final bool centerTitle;
  final Color? backgroundColor;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final canPop = showBackButton ?? Navigator.of(context).canPop();

    return AppBar(
      backgroundColor: backgroundColor,
      centerTitle: centerTitle,
      titleSpacing: canPop ? 0 : 16,
      leading: canPop
          ? IconButton(
              icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
              onPressed:
                  onBackPressed ?? () => Navigator.of(context).maybePop(),
            )
          : null,
      title: titleWidget ??
          (title != null
              ? Text(title!, style: AppTextStyles.titleLarge)
              : null),
      actions: actions,
    );
  }
}
