import 'dart:convert';
import 'dart:developer';

import 'package:taukative/repo/base_repo.dart';
import 'package:taukative/utils/app_urls.dart';

class TtRepo extends BaseRepository {
  Future fetchAllPosts({
    required int offset,
    required int limit,
    String search = '',
  }) async {
    String url =
        "${ApiUrls.baseUrl}${TTPostUrls.getAllTTPosts}?limit=$limit&offset=$offset";
    if (search.isNotEmpty) {
      url += "&search=$search";
    }
    log(url, name: 'url fetchAllPosts');
    final res = await getHttp(api: url, token: true);
    log(res.body, name: 'response FetchAllPosts');
    return jsonDecode(res.body);
  }

  Future fetchAdminPosts({
    required int offset,
    required int limit,
    String search = '',
  }) async {
    String url =
        "${ApiUrls.baseUrl}${TTPostUrls.getMyAdminTTPosts}?limit=$limit&offset=$offset";
    if (search.isNotEmpty) {
      url += "&search=$search";
    }
    log(url, name: 'url fetchAdminPosts');
    final res = await getHttp(api: url, token: true);
    log(res.body, name: 'response FetchAdminPosts');
    return jsonDecode(res.body);
  }

  Future fetchPendingPosts({
    required int offset,
    required int limit,
    String search = '',
  }) async {
    String url =
        "${ApiUrls.baseUrl}${TTPostUrls.getPendingTTPosts}?limit=$limit&offset=$offset";
    if (search.isNotEmpty) {
      url += "&search=$search";
    }
    log(url, name: 'url fetchPendingPosts');
    final res = await getHttp(api: url, token: true);
    log(res.body, name: 'response fetchPendingPosts');
    return jsonDecode(res.body);
  }

  Future handlePost({required String postId, required String action}) async {
    final res = await postHttp(
      api: ApiUrls.baseUrl + TTPostUrls.approveTTPosts,
      token: true,
      data: {"post_id": postId, "action": action},
    );
    log(res.body, name: 'response handlePost');
    return jsonDecode(res.body);
  }

  Future fetchAreas() async {
    final res = await getHttp(
      api: "${ApiUrls.baseUrl}${TTPostUrls.areas}",
      token: true,
    );
    log(res.body, name: 'response fetchAreas');
    return jsonDecode(res.body);
  }

  Future createPost({
    required String content,
    required List<String> imageUrls,
    required String areaId,
  }) async {
    final res = await postHttp(
      api: "${ApiUrls.baseUrl}${TTPostUrls.createTTPosts}",
      token: true,
      data: {"content": content, "img_urls": imageUrls, "area_id": areaId},
    );
    log(res.body, name: 'response createPost');
    return jsonDecode(res.body);
  }

  Future uploadImageApi(Map<String, dynamic> data) async {
    final response = await postHttpForUploadImage(
      api: ApiUrls.baseUrl + TTPostUrls.uploadImage,
      data: data,
      token: true,
    );
    log(response.body, name: 'response uploadImageApi');
    return json.decode(response.body);
  }
}
