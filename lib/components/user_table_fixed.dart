import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:taukative/components/search_bar.dart' as custom;
import 'package:taukative/components/sidebar.dart';
import 'package:taukative/components/pagination_controls.dart';
import 'package:taukative/providers/auth_provider.dart';
import 'package:taukative/providers/theme_provider.dart';
import 'package:taukative/theme/app_colors.dart';

class UserTable extends StatefulWidget {
  const UserTable({super.key});

  @override
  State<UserTable> createState() => _UserTableState();
}

class _UserTableState extends State<UserTable> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<AuthProvider>(context, listen: false).getAllUsers();
    });
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final authProvider = Provider.of<AuthProvider>(context);
    final isDark = themeProvider.isDarkMode;
    final users = authProvider.userList;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.lightBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(24),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'User Management',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                custom.SearchBar(
                  hintText: 'Search users...',
                  initialValue: authProvider.userSearchQuery,
                  onSearch: (query) {
                    authProvider.getAllUsers(search: query);
                  },
                ),
              ],
            ),
          ),
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(
                  color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                ),
              ),
            ),
            child: Column(
              children: [
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: authProvider.loading
                      ? const Center(
                          child: Padding(
                            padding: EdgeInsets.all(50),
                            child: CircularProgressIndicator(
                              color: Color(0xFF6D28D9),
                            ),
                          ),
                        )
                      : DataTable(
                          headingRowColor: WidgetStateProperty.all(
                            isDark
                                ? AppColors.darkSurface
                                : AppColors.lightCard,
                          ),
                          columns: [
                            DataColumn(
                              label: Text(
                                'No',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: isDark
                                      ? AppColors.darkTextPrimary
                                      : AppColors.lightTextPrimary,
                                ),
                              ),
                            ),
                            DataColumn(
                              label: Text(
                                'Name',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: isDark
                                      ? AppColors.darkTextPrimary
                                      : AppColors.lightTextPrimary,
                                ),
                              ),
                            ),
                            DataColumn(
                              label: Text(
                                'Email',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: isDark
                                      ? AppColors.darkTextPrimary
                                      : AppColors.lightTextPrimary,
                                ),
                              ),
                            ),
                            DataColumn(
                              label: Text(
                                'Username',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: isDark
                                      ? AppColors.darkTextPrimary
                                      : AppColors.lightTextPrimary,
                                ),
                              ),
                            ),
                            DataColumn(
                              label: Text(
                                'Role',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: isDark
                                      ? AppColors.darkTextPrimary
                                      : AppColors.lightTextPrimary,
                                ),
                              ),
                            ),
                            DataColumn(
                              label: Text(
                                'Area',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: isDark
                                      ? AppColors.darkTextPrimary
                                      : AppColors.lightTextPrimary,
                                ),
                              ),
                            ),
                            DataColumn(
                              label: Text(
                                'Created At',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: isDark
                                      ? AppColors.darkTextPrimary
                                      : AppColors.lightTextPrimary,
                                ),
                              ),
                            ),
                            DataColumn(
                              label: Text(
                                'Actions',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: isDark
                                      ? AppColors.darkTextPrimary
                                      : AppColors.lightTextPrimary,
                                ),
                              ),
                            ),
                          ],
                          rows: List.generate(users.length, (index) {
                            final user = users[index];

                            return DataRow(
                              cells: [
                                DataCell(
                                  Text("${authProvider.offset + index + 1}"),
                                ),
                                DataCell(
                                  Text(
                                    user.name,
                                    style: TextStyle(
                                      color: isDark
                                          ? AppColors.darkTextPrimary
                                          : AppColors.lightTextPrimary,
                                    ),
                                  ),
                                ),
                                DataCell(
                                  Text(
                                    user.email,
                                    style: TextStyle(
                                      color: isDark
                                          ? AppColors.darkTextSecondary
                                          : AppColors.lightTextSecondary,
                                    ),
                                  ),
                                ),
                                DataCell(
                                  Text(
                                    user.username ?? '-',
                                    style: TextStyle(
                                      color: isDark
                                          ? AppColors.darkTextSecondary
                                          : AppColors.lightTextSecondary,
                                    ),
                                  ),
                                ),
                                DataCell(
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: user.isAdmin
                                          ? Color(
                                              0xFF6D28D9,
                                            ).withValues(alpha: 0.1)
                                          : (isDark
                                                ? AppColors.darkTextMuted
                                                      .withValues(alpha: 0.2)
                                                : AppColors.lightTextMuted
                                                      .withValues(alpha: 0.1)),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      user.isAdmin ? 'Admin' : 'User',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: user.isAdmin
                                            ? Color(0xFF6D28D9)
                                            : (isDark
                                                  ? AppColors.darkTextSecondary
                                                  : AppColors
                                                        .lightTextSecondary),
                                      ),
                                    ),
                                  ),
                                ),
                                DataCell(
                                  Text(
                                    user.areaName ?? '-',
                                    style: TextStyle(
                                      color: isDark
                                          ? AppColors.darkTextSecondary
                                          : AppColors.lightTextSecondary,
                                    ),
                                  ),
                                ),
                                DataCell(
                                  Text(
                                    '${user.createdAt.day}/${user.createdAt.month}/${user.createdAt.year}',
                                    style: TextStyle(
                                      color: isDark
                                          ? AppColors.darkTextSecondary
                                          : AppColors.lightTextSecondary,
                                    ),
                                  ),
                                ),
                                DataCell(
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        onPressed: () {},
                                        icon: const Icon(
                                          Icons.edit,
                                          size: 16,
                                          color: Color(0xFF6D28D9),
                                        ),
                                      ),
                                      IconButton(
                                        onPressed: () {},
                                        icon: const Icon(
                                          Icons.delete,
                                          size: 16,
                                          color: Colors.red,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            );
                          }).toList(),
                        ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    vertical: 16,
                    horizontal: 20,
                  ),
                  decoration: BoxDecoration(
                    border: Border(
                      top: BorderSide(
                        color: isDark
                            ? AppColors.darkBorder
                            : AppColors.lightBorder,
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
                                    (authProvider.offset -
                                            authProvider.pageSize)
                                        .clamp(0, double.infinity)
                                        .toInt();
                                authProvider.loadOffset(newOffset);
                              }
                            : null,
                        color: authProvider.offset > 0
                            ? (isDark
                                  ? AppColors.darkTextPrimary
                                  : AppColors.lightTextPrimary)
                            : (isDark
                                  ? AppColors.darkTextMuted
                                  : AppColors.lightTextMuted),
                      ),

                      // Page Number
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: Color(0xFF6D28D9),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          "${(authProvider.offset ~/ authProvider.pageSize) + 1}",
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                          ),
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
                            : (isDark
                                  ? AppColors.darkTextMuted
                                  : AppColors.lightTextMuted),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
