import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_colors.dart';
import '../providers/theme_provider.dart';
import 'profile_dropdown.dart';

class TopBar extends StatelessWidget {
  const TopBar({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode;

    return Container(
      height: 70,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.lightBackground,
        border: Border(
          bottom: BorderSide(
            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 40,
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurface : AppColors.lightCard,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                ),
              ),
              child: TextField(
                decoration: InputDecoration(
                  hintText: 'Search...',
                  hintStyle: TextStyle(
                    color: isDark
                        ? AppColors.darkTextMuted
                        : AppColors.lightTextMuted,
                  ),
                  prefixIcon: Icon(
                    Icons.search,
                    color: isDark
                        ? AppColors.darkTextMuted
                        : AppColors.lightTextMuted,
                    size: 20,
                  ),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                ),
                style: TextStyle(
                  color: isDark
                      ? AppColors.darkTextPrimary
                      : AppColors.lightTextPrimary,
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          // IconButton(
          //   onPressed: () {},
          //   icon: Icon(
          //     Icons.notifications_outlined,
          //     color: isDark
          //         ? AppColors.darkTextSecondary
          //         : AppColors.lightTextSecondary,
          //   ),
          // ),
          // const SizedBox(width: 8),
          // GestureDetector(
          //   onTap: themeProvider.toggleTheme,
          //   child: Container(
          //     padding: const EdgeInsets.all(8),
          //     decoration: BoxDecoration(
          //       color: isDark ? AppColors.darkSurface : AppColors.lightCard,
          //       borderRadius: BorderRadius.circular(8),
          //     ),
          //     child: Icon(
          //       isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
          //       color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
          //       size: 20,
          //     ),
          //   ),
          // ),
          const SizedBox(width: 16),
          const ProfileDropdown(),
        ],
      ),
    );
  }
}
