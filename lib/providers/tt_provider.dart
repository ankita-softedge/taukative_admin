import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:taukative/models/post_model.dart';
import 'package:taukative/repo/tt_repo.dart';
import 'package:taukative/utils/toast_message.dart';

class TtProvider extends ChangeNotifier {
  final repo = TtRepo();

  List<PostModel> allPosts = [];
  List<PostModel> adminPosts = [];
  List<PostModel> pendingPosts = [];

  bool isLoading = false;

  // Pagination state - using offset (starts at 0)
  int allPostsOffset = 0;
  int adminPostsOffset = 0;
  int pendingPostsOffset = 0;
  int pageSize = 10;

  bool allPostsHasMore = true;
  bool adminPostsHasMore = true;
  bool pendingPostsHasMore = true;

  // Search state
  String allPostsSearch = '';
  String adminPostsSearch = '';
  String pendingPostsSearch = '';

  Future<void> fetchAllPosts({int? offset, String search = ''}) async {
    try {
      isLoading = true;
      if (search != allPostsSearch) {
        allPostsOffset = 0;
        allPostsSearch = search;
        allPosts.clear();
      } else if (offset != null) {
        allPostsOffset = offset;
        allPosts.clear();
      }
      notifyListeners();

      final res = await repo.fetchAllPosts(
        offset: allPostsOffset,
        limit: pageSize,
        search: search,
      );
      final statusCode = int.tryParse(res['status_code'].toString());

      if (statusCode == 200) {
        final fetchedPosts = (res['data'] as List)
            .map((e) => PostModel.fromJson(e))
            .toList();
        allPosts = fetchedPosts;
        allPostsHasMore = fetchedPosts.length == pageSize;
      } else {
        toastMessage(
          res['message'] ?? 'Failed to fetch all posts',
          isSuccess: false,
        );
      }
    } catch (e, s) {
      log(e.toString(), stackTrace: s);
      toastMessage('Something went wrong!', isSuccess: false);
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchAdminPosts({int? offset, String search = ''}) async {
    try {
      isLoading = true;
      if (search != adminPostsSearch) {
        adminPostsOffset = 0;
        adminPostsSearch = search;
        adminPosts.clear();
      } else if (offset != null) {
        adminPostsOffset = offset;
        adminPosts.clear();
      }
      notifyListeners();

      final res = await repo.fetchAdminPosts(
        offset: adminPostsOffset,
        limit: pageSize,
        search: search,
      );
      final statusCode = int.tryParse(res['status_code'].toString());

      if (statusCode == 200) {
        final fetchedPosts = (res['data'] as List)
            .map((e) => PostModel.fromJson(e))
            .toList();
        adminPosts = fetchedPosts;
        adminPostsHasMore = fetchedPosts.length == pageSize;
      } else {
        toastMessage(
          res['message'] ?? 'Failed to fetch admin posts',
          isSuccess: false,
        );
      }
    } catch (e, s) {
      log(e.toString(), stackTrace: s);
      toastMessage('Something went wrong!', isSuccess: false);
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchPendingPosts({int? offset, String search = ''}) async {
    try {
      isLoading = true;
      if (search != pendingPostsSearch) {
        pendingPostsOffset = 0;
        pendingPostsSearch = search;
        pendingPosts.clear();
      } else if (offset != null) {
        pendingPostsOffset = offset;
        pendingPosts.clear();
      }
      notifyListeners();

      final res = await repo.fetchPendingPosts(
        offset: pendingPostsOffset,
        limit: pageSize,
        search: search,
      );
      final statusCode = int.tryParse(res['status_code'].toString());

      if (statusCode == 200) {
        final fetchedPosts = (res['data'] as List)
            .map((e) => PostModel.fromJson(e))
            .toList();
        pendingPosts = fetchedPosts;
        pendingPostsHasMore = fetchedPosts.length == pageSize;
      } else {
        toastMessage(
          res['message'] ?? 'Failed to fetch pending posts',
          isSuccess: false,
        );
      }
    } catch (e, s) {
      log(e.toString(), stackTrace: s);
      toastMessage('Something went wrong!', isSuccess: false);
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> handleAction(String postId, String action) async {
    try {
      // Map UI actions to API expected values
      String apiAction;
      switch (action) {
        case 'approve':
          apiAction = 'approved';
          break;
        case 'reject':
          apiAction = 'rejected';
          break;
        case 'remove':
          apiAction = 'removed';
          break;
        default:
          apiAction = action;
      }

      final res = await repo.handlePost(postId: postId, action: apiAction);

      final statusCode = int.tryParse(res['status_code'].toString());

      if (statusCode == 200) {
        toastMessage(
          res['message'] ?? 'Action completed successfully',
          isSuccess: true,
        );

        // refresh lists
        await fetchPendingPosts(
          offset: pendingPostsOffset,
          search: pendingPostsSearch,
        );
        await fetchAllPosts(offset: allPostsOffset, search: allPostsSearch);
        await fetchAdminPosts(
          offset: adminPostsOffset,
          search: adminPostsSearch,
        );
      } else {
        toastMessage(res['message'] ?? 'Action failed', isSuccess: false);
      }
    } catch (e, s) {
      log(e.toString(), stackTrace: s);
      toastMessage('Something went wrong!', isSuccess: false);
    }
  }

  String getCurrentSearchQuery(int tabIndex) {
    switch (tabIndex) {
      case 0:
        return allPostsSearch;
      case 1:
        return adminPostsSearch;
      case 2:
        return pendingPostsSearch;
      default:
        return '';
    }
  }

  List<Map<String, dynamic>> areas = [];
  bool isLoadingAreas = false;

  Future<void> fetchAreas() async {
    try {
      isLoadingAreas = true;
      notifyListeners();

      final res = await repo.fetchAreas();
      final statusCode = int.tryParse(res['status_code'].toString());

      if (statusCode == 200) {
        areas = List<Map<String, dynamic>>.from(res['data'] ?? []);
      } else {
        toastMessage(
          res['message'] ?? 'Failed to fetch areas',
          isSuccess: false,
        );
      }
    } catch (e, s) {
      log(e.toString(), stackTrace: s);
      toastMessage('Something went wrong!', isSuccess: false);
    } finally {
      isLoadingAreas = false;
      notifyListeners();
    }
  }

  Future<bool> createPost({
    required String content,
    required List<String> imageUrls,
    required String areaId,
  }) async {
    try {
      final res = await repo.createPost(
        content: content,
        imageUrls: imageUrls,
        areaId: areaId,
      );
      final statusCode = int.tryParse(res['status_code'].toString());

      if (statusCode == 200) {
        toastMessage(
          res['message'] ?? 'Post created successfully',
          isSuccess: true,
        );
        // Refresh all lists
        await fetchAllPosts(offset: allPostsOffset, search: allPostsSearch);
        await fetchAdminPosts(
          offset: adminPostsOffset,
          search: adminPostsSearch,
        );
        return true;
      } else {
        toastMessage(
          res['message'] ?? 'Failed to create post',
          isSuccess: false,
        );
        return false;
      }
    } catch (e, s) {
      log(e.toString(), stackTrace: s);
      toastMessage('Something went wrong!', isSuccess: false);
      return false;
    }
  }

  Future<Map<String, dynamic>?> uploadImage({
    required String imageType,
    required String base64,
  }) async {
    try {
      final res = await repo.uploadImageApi({
        "image_type": imageType,
        "image_data": base64,
      });
      final statusCode = int.tryParse(res['status_code'].toString());

      if (statusCode == 200) {
        return res;
      } else {
        toastMessage(
          res['message'] ?? 'Failed to upload image',
          isSuccess: false,
        );
        return null;
      }
    } catch (e, s) {
      log(e.toString(), stackTrace: s);
      toastMessage('Something went wrong!', isSuccess: false);
      return null;
    }
  }
}
