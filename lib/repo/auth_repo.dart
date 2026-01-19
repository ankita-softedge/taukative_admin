import 'dart:convert';
import 'dart:developer';

import 'package:taukative/repo/base_repo.dart';
import 'package:taukative/utils/app_urls.dart';

class AuthRepository extends BaseRepository {
  Future sendOtpApi(Map<String, dynamic> data) async {
    final response = await postHttp(
      api: ApiUrls.baseUrl + AuthUrls.sendOtp,
      data: data,
    );
    log(response.body, name: 'response sendOtpApi');
    return json.decode(response.body);
  }

  Future verifyOtpApi(Map<String, dynamic> data) async {
    final response = await postHttp(
      api: ApiUrls.baseUrl + AuthUrls.verifyOtp,
      data: data,
    );
    log(response.body, name: 'response verifyOtpApi');
    return json.decode(response.body);
  }

  Future getAllUsers({required int offset, required int limit, String search = ''}) async {
    String url =
        "${ApiUrls.baseUrl}${UserUrls.getAllUsers}?offset=$offset&limit=$limit";
    if (search.isNotEmpty) {
      url += "&search=$search";
    }
    log(url, name: 'url getAllUsers');
    final response = await getHttp(api: url, token: true);
    log(response.body, name: 'response getAllUsers');
    return json.decode(response.body);
  }
}
