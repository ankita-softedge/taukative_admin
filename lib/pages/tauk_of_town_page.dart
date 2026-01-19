import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_colors.dart';
import '../providers/theme_provider.dart';
import '../providers/tt_provider.dart';
import '../components/sidebar.dart';
import '../components/add_post_dialog.dart';
import '../components/debounced_search_bar.dart';
import '../components/pagination_controls.dart';
import 'dart:async';

class TaukOfTownPage extends StatefulWidget {
  const TaukOfTownPage({super.key});

  @override
  State<TaukOfTownPage> createState() => _TaukOfTownPageState();
}

class _TaukOfTownPageState extends State<TaukOfTownPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _currentSearchQuery = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(_onTabChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ttProvider = Provider.of<TtProvider>(context, listen: false);
      ttProvider.fetchAllPosts();
      ttProvider.fetchAdminPosts();
      ttProvider.fetchPendingPosts();
    });
  }

  void _onTabChanged() {
    if (_tabController.indexIsChanging) {
      final ttProvider = Provider.of<TtProvider>(context, listen: false);
      _currentSearchQuery = ttProvider.getCurrentSearchQuery(
        _tabController.index,
      );
      setState(() {});
    }
  }

  @override
  void dispose() {
    _tabController.removeListener(_onTabChanged);
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode;

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: isDark
            ? AppColors.darkBackground
            : AppColors.lightBackground,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Tauk of Town',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: isDark
                          ? AppColors.darkTextPrimary
                          : AppColors.lightTextPrimary,
                    ),
                  ),
                  DebouncedSearchBar(
                    key: ValueKey(_tabController.index),
                    hintText: 'Search posts...',
                    initialValue: _currentSearchQuery,
                    onSearch: (query) {
                      _currentSearchQuery = query;
                      final ttProvider = Provider.of<TtProvider>(
                        context,
                        listen: false,
                      );
                      switch (_tabController.index) {
                        case 0:
                          ttProvider.fetchAllPosts(search: query);
                          break;
                        case 1:
                          ttProvider.fetchAdminPosts(search: query);
                          break;
                        case 2:
                          ttProvider.fetchPendingPosts(search: query);
                          break;
                      }
                    },
                  ),
                ],
              ),
            ),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 24),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkCard : AppColors.lightCard,
                borderRadius: BorderRadius.circular(12),
                // border: Border.all(
                //   color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                // ),
              ),
              child: TabBar(
                dividerColor: Colors.transparent,
                controller: _tabController,
                labelColor: AppConstants.purpleColor,
                unselectedLabelColor: isDark
                    ? AppColors.darkTextSecondary
                    : AppColors.lightTextSecondary,
                indicatorColor: AppConstants.purpleColor,
                indicatorWeight: 2,
                isScrollable: false,
                tabs: const [
                  Tab(text: "All Posts"),
                  Tab(text: "Admin Posts"),
                  Tab(text: "Pending"),
                ],
              ),
            ),
            Expanded(
              child: TabBarView(
                physics: NeverScrollableScrollPhysics(),
                controller: _tabController,
                children: const [
                  _PostsTab(type: 'all'),
                  _PostsTab(type: 'admin'),
                  _PostsTab(type: 'pending'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PostsTab extends StatelessWidget {
  final String type;

  const _PostsTab({required this.type});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final ttProvider = Provider.of<TtProvider>(context);
    final isDark = themeProvider.isDarkMode;

    final posts = type == 'all'
        ? ttProvider.allPosts
        : type == 'admin'
        ? ttProvider.adminPosts
        : ttProvider.pendingPosts;

    if (ttProvider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return Container(
      margin: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.lightBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
        ),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(24),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${type.toUpperCase()} Posts (${posts.length})',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: isDark
                        ? AppColors.darkTextPrimary
                        : AppColors.lightTextPrimary,
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (context) => const AddPostDialog(),
                    );
                  },
                  icon: const Icon(Icons.add, size: 16),
                  label: const Text('Add Post'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppConstants.purpleColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: SizedBox(
                      width: MediaQuery.of(context).size.width - 48,
                      child: DataTable(
                        headingRowColor: WidgetStateProperty.all(
                          isDark ? AppColors.darkSurface : AppColors.lightCard,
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
                              'Content',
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
                              'Image',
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
                              'Author',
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
                              'Status',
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
                        rows: posts.asMap().entries.map((entry) {
                          final index = entry.key;
                          final post = entry.value;
                          final currentOffset = type == 'all'
                              ? ttProvider.allPostsOffset
                              : type == 'admin'
                              ? ttProvider.adminPostsOffset
                              : ttProvider.pendingPostsOffset;
                          final rowNumber = currentOffset + index + 1;

                          return DataRow(
                            cells: [
                              DataCell(
                                Text(
                                  rowNumber.toString(),
                                  style: TextStyle(
                                    color: isDark
                                        ? AppColors.darkTextPrimary
                                        : AppColors.lightTextPrimary,
                                  ),
                                ),
                              ),
                              DataCell(
                                SizedBox(
                                  width: 200,
                                  child: Text(
                                    post.content,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: isDark
                                          ? AppColors.darkTextPrimary
                                          : AppColors.lightTextPrimary,
                                    ),
                                  ),
                                ),
                              ),
                              DataCell(
                                (post.images.isNotEmpty)
                                    ? Container(
                                        width: 40,
                                        height: 40,
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                          color: isDark
                                              ? AppColors.darkSurface
                                              : AppColors.lightCard,
                                        ),
                                        child: ClipRRect(
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                          child: Image.network(
                                            post.images.first.startsWith('http')
                                                ? post.images.first
                                                      .replaceAll('//', '/')
                                                      .replaceFirst(':/', '://')
                                                : 'https://api.taukative.com${post.images.first}',
                                            fit: BoxFit.cover,
                                            errorBuilder:
                                                (context, error, stackTrace) {
                                                  return Icon(
                                                    Icons.broken_image,
                                                    color: isDark
                                                        ? AppColors
                                                              .darkTextMuted
                                                        : AppColors
                                                              .lightTextMuted,
                                                    size: 20,
                                                  );
                                                },
                                          ),
                                        ),
                                      )
                                    : Container(
                                        width: 40,
                                        height: 40,
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                          color: isDark
                                              ? AppColors.darkSurface
                                              : AppColors.lightCard,
                                        ),
                                        child: Icon(
                                          Icons.image_not_supported,
                                          color: isDark
                                              ? AppColors.darkTextMuted
                                              : AppColors.lightTextMuted,
                                          size: 20,
                                        ),
                                      ),
                              ),
                              DataCell(
                                Text(
                                  post.area.name,
                                  style: TextStyle(
                                    color: isDark
                                        ? AppColors.darkTextSecondary
                                        : AppColors.lightTextSecondary,
                                  ),
                                ),
                              ),
                              DataCell(
                                Text(
                                  post.user?.name ?? "-",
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
                                    color: post.status == 'approved'
                                        ? AppConstants.purpleColor.withValues(
                                            alpha: 0.1,
                                          )
                                        : (isDark
                                              ? AppColors.darkTextMuted
                                                    .withValues(alpha: 0.2)
                                              : AppColors.lightTextMuted
                                                    .withValues(alpha: 0.1)),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    post.status,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: post.status == 'approved'
                                          ? AppConstants.purpleColor
                                          : (isDark
                                                ? AppColors.darkTextSecondary
                                                : AppColors.lightTextSecondary),
                                    ),
                                  ),
                                ),
                              ),
                              DataCell(
                                Text(
                                  post.isAdminPost.toString(),
                                  style: TextStyle(
                                    color: isDark
                                        ? AppColors.darkTextSecondary
                                        : AppColors.lightTextSecondary,
                                  ),
                                ),
                              ),
                              DataCell(
                                type == 'pending'
                                    ? Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          IconButton(
                                            onPressed: () =>
                                                ttProvider.handleAction(
                                                  post.postId ?? '',
                                                  'approve',
                                                ),
                                            icon: const Icon(
                                              Icons.check,
                                              size: 16,
                                              color: Colors.green,
                                            ),
                                            tooltip: 'Approve',
                                          ),
                                          IconButton(
                                            onPressed: () =>
                                                ttProvider.handleAction(
                                                  post.postId,
                                                  'rejected',
                                                ),
                                            icon: const Icon(
                                              Icons.close,
                                              size: 16,
                                              color: Colors.red,
                                            ),
                                            tooltip: 'Reject',
                                          ),
                                        ],
                                      )
                                    : IconButton(
                                        onPressed: () =>
                                            ttProvider.handleAction(
                                              post.postId,
                                              'removed',
                                            ),
                                        icon: Icon(
                                          Icons.delete_outline,
                                          size: 16,
                                          color: isDark
                                              ? AppColors.darkTextSecondary
                                              : AppColors.lightTextSecondary,
                                        ),
                                        tooltip: 'remove',
                                      ),
                              ),
                            ],
                          );
                        }).toList(),
                      ),
                    ),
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
                        onPressed:
                            (type == 'all'
                                    ? ttProvider.allPostsOffset
                                    : type == 'admin'
                                    ? ttProvider.adminPostsOffset
                                    : ttProvider.pendingPostsOffset) >
                                0
                            ? () {
                                final currentOffset = type == 'all'
                                    ? ttProvider.allPostsOffset
                                    : type == 'admin'
                                    ? ttProvider.adminPostsOffset
                                    : ttProvider.pendingPostsOffset;
                                final newOffset =
                                    (currentOffset - ttProvider.pageSize)
                                        .clamp(0, double.infinity)
                                        .toInt();
                                if (type == 'all') {
                                  ttProvider.fetchAllPosts(
                                    offset: newOffset,
                                    search: ttProvider.allPostsSearch,
                                  );
                                } else if (type == 'admin') {
                                  ttProvider.fetchAdminPosts(
                                    offset: newOffset,
                                    search: ttProvider.adminPostsSearch,
                                  );
                                } else {
                                  ttProvider.fetchPendingPosts(
                                    offset: newOffset,
                                    search: ttProvider.pendingPostsSearch,
                                  );
                                }
                              }
                            : null,
                        color:
                            (type == 'all'
                                    ? ttProvider.allPostsOffset
                                    : type == 'admin'
                                    ? ttProvider.adminPostsOffset
                                    : ttProvider.pendingPostsOffset) >
                                0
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
                          "${((type == 'all'
                                      ? ttProvider.allPostsOffset
                                      : type == 'admin'
                                      ? ttProvider.adminPostsOffset
                                      : ttProvider.pendingPostsOffset) ~/ ttProvider.pageSize) + 1}",
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                          ),
                        ),
                      ),

                      // Next Button
                      IconButton(
                        icon: const Icon(Icons.chevron_right),
                        onPressed:
                            (type == 'all'
                                ? ttProvider.allPostsHasMore
                                : type == 'admin'
                                ? ttProvider.adminPostsHasMore
                                : ttProvider.pendingPostsHasMore)
                            ? () {
                                final currentOffset = type == 'all'
                                    ? ttProvider.allPostsOffset
                                    : type == 'admin'
                                    ? ttProvider.adminPostsOffset
                                    : ttProvider.pendingPostsOffset;
                                final newOffset =
                                    currentOffset + ttProvider.pageSize;
                                if (type == 'all') {
                                  ttProvider.fetchAllPosts(
                                    offset: newOffset,
                                    search: ttProvider.allPostsSearch,
                                  );
                                } else if (type == 'admin') {
                                  ttProvider.fetchAdminPosts(
                                    offset: newOffset,
                                    search: ttProvider.adminPostsSearch,
                                  );
                                } else {
                                  ttProvider.fetchPendingPosts(
                                    offset: newOffset,
                                    search: ttProvider.pendingPostsSearch,
                                  );
                                }
                              }
                            : null,
                        color:
                            (type == 'all'
                                ? ttProvider.allPostsHasMore
                                : type == 'admin'
                                ? ttProvider.adminPostsHasMore
                                : ttProvider.pendingPostsHasMore)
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
