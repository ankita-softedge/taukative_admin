import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:taukative/models/user_model.dart';
import 'package:taukative/repo/auth_repo.dart';
import 'package:taukative/utils/my_sharepreference.dart';
import 'package:taukative/utils/toast_message.dart';

class AuthProvider extends ChangeNotifier {
  final authRepo = AuthRepository();
  String userId = '';
  String accessToken = '';
  String refreshToken = '';
  List<UserModel> userList = [];
  List<UserModel> get users => userList;
  bool _hasMore = true;
  bool isLoadingUsers = false;
  String? _error;
  int _offset = 0; // offset starts at 0
  int _pageSize = 10;
  String userSearchQuery = '';
  bool get hasMore => _hasMore;
  int get offset => _offset;
  int get pageSize => _pageSize;
  bool _loading = false;
  bool get loading => _loading;
  String? get error => _error;

  Future<bool> sendOtp({required String email}) async {
    try {
      final response = await authRepo.sendOtpApi({"email": email});

      if (response == null) {
        toastMessage("Invalid server response", isSuccess: false);
        return false;
      }

      final statusCode = int.tryParse(
        response['status_code']?.toString() ?? '',
      );

      if (statusCode == 200) {
        toastMessage(response['message'] ?? 'OTP sent successfully');
        return true;
      } else {
        toastMessage(
          response['message'] ?? 'Failed to send OTP',
          isSuccess: false,
        );
        return false;
      }
    } catch (e, s) {
      log(e.toString(), stackTrace: s, name: 'catch error sendOtp');
      toastMessage('Something went wrong!', isSuccess: false);
      return false;
    }
  }

  Future<Map<String, dynamic>?> verifyOtp({
    required String email,
    required String otp,
  }) async {
    try {
      final data = {"email": email, "otp": otp};

      final response = await authRepo.verifyOtpApi(data);
      final statusCode = int.tryParse(response['status_code'].toString());

      if (statusCode == 200) {
        final dataMap = response["data"];

        accessToken = dataMap["access_token"];
        refreshToken = dataMap["refresh_token"];

        await MySharedPreferences.instance.setStringValue(
          "user_id",
          dataMap["user_id"],
        );
        await MySharedPreferences.instance.setStringValue(
          "access_token",
          accessToken,
        );
        await MySharedPreferences.instance.setStringValue(
          "refresh_token",
          refreshToken,
        );

        return response;
      } else {
        toastMessage(
          response['message'] ?? 'Failed login User',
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

  Future<void> loadOffset(int newOffset) async {
    if (newOffset < 0) return;
    _offset = newOffset;
    userList.clear();
    _hasMore = true;
    await getAllUsers();
  }

  Future<void> getAllUsers({String search = ''}) async {
    if (_loading) return;

    _loading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await authRepo.getAllUsers(
        offset: _offset,
        limit: _pageSize,
        search: search,
      );

      final statusCode = int.tryParse(response['status_code'].toString());

      if (statusCode == 200) {
        final fetched = (response['data'] as List)
            .map((e) => UserModel.fromJson(e))
            .toList();
        userList = fetched;
        _hasMore = fetched.length == _pageSize;
      } else {
        userList = [];
        _hasMore = false;
        toastMessage(
          response['message'] ?? 'Failed to fetch users',
          isSuccess: false,
        );
      }
    } catch (e, s) {
      log(e.toString(), stackTrace: s);
      toastMessage('Something went wrong!', isSuccess: false);
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> signOut() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();
      accessToken = '';
      refreshToken = '';
      userId = '';
      userList.clear();
      _offset = 0;
      _hasMore = true;
      userSearchQuery = '';

      notifyListeners();
      toastMessage('Logged out successfully');
    } catch (e, s) {
      log(e.toString(), stackTrace: s);
      toastMessage('Error during logout', isSuccess: false);
    }
  }
}
