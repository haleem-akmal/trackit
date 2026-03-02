import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../config/themes/app_colors.dart';

/// Custom app bar with blurred translucent background
class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final List<Widget>? actions;
  final Widget? leading;
  final bool showBack;
  final bool centerTitle;
  final bool blurred;
  final Color? backgroundColor;
  final Widget? bottom;

  const CustomAppBar({
    super.key,
    required this.title,
    this.actions,
    this.leading,
    this.showBack = false,
    this.centerTitle = true,
    this.blurred = true,
    this.backgroundColor,
    this.bottom,
  });

  @override
  Size get preferredSize => Size.fromHeight(bottom != null ? 100 : 56);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ClipRRect(
      child: BackdropFilter(
        filter: blurred
            ? ImageFilter.blur(sigmaX: 20, sigmaY: 20)
            : ImageFilter.blur(sigmaX: 0, sigmaY: 0),
        child: Container(
          color:
              backgroundColor ??
              (isDark
                  ? AppColors.darkBackground.withValues(
                      alpha: blurred ? 0.8 : 1,
                    )
                  : AppColors.lightBackground.withValues(
                      alpha: blurred ? 0.85 : 1,
                    )),
          child: AppBar(
            title: Text(
              title,
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.5,
              ),
            ),
            centerTitle: centerTitle,
            backgroundColor: Colors.transparent,
            elevation: 0,
            scrolledUnderElevation: 0,
            systemOverlayStyle: isDark
                ? SystemUiOverlayStyle.light
                : SystemUiOverlayStyle.dark,
            leading: showBack
                ? IconButton(
                    icon: const Icon(Icons.arrow_back_ios_rounded, size: 20),
                    onPressed: () => Navigator.maybePop(context),
                  )
                : leading,
            actions: actions,
            bottom: bottom != null
                ? PreferredSize(
                    preferredSize: const Size.fromHeight(44),
                    child: bottom!,
                  )
                : null,
          ),
        ),
      ),
    );
  }
}
