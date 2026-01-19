import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:taukative/providers/auth_provider.dart';
import '../theme/app_colors.dart';
import '../providers/theme_provider.dart';

class PaginationControls extends StatelessWidget {
  final int currentPage;
  final int totalItems;
  final int pageSize;
  final Function(int)? onPageChanged;
  final bool? hasMore;

  const PaginationControls({
    super.key,
    required this.currentPage,
    required this.totalItems,
    required this.pageSize,
    this.onPageChanged,
    this.hasMore,
  });

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final authProvider = Provider.of<AuthProvider>(context);
    final isDark = themeProvider.isDarkMode;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
          ),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          // Previous Button
          IconButton(
            icon: const Icon(Icons.chevron_left),
            onPressed: authProvider.offset > 0
                ? () {
                    final newOffset =
                        (authProvider.offset - authProvider.pageSize)
                            .clamp(0, double.infinity)
                            .toInt();
                    authProvider.loadOffset(newOffset);
                  }
                : null,
            color: authProvider.offset > 0
                ? (isDark
                      ? AppColors.darkTextPrimary
                      : AppColors.lightTextPrimary)
                : (isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted),
          ),

          // Page Number
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: Color(0xFF6D28D9),

              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              "${(authProvider.offset ~/ authProvider.pageSize) + 1}",
              style: const TextStyle(color: Colors.white, fontSize: 14),
            ),
          ),

          // Next Button
          IconButton(
            icon: const Icon(Icons.chevron_right),
            onPressed: authProvider.hasMore
                ? () {
                    final newOffset =
                        authProvider.offset + authProvider.pageSize;
                    authProvider.loadOffset(newOffset);
                  }
                : null,
            color: authProvider.hasMore
                ? (isDark
                      ? AppColors.darkTextPrimary
                      : AppColors.lightTextPrimary)
                : (isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted),
          ),
        ],
      ),
    );
  }
}
