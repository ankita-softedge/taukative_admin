import 'dart:convert';
import 'dart:developer';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'package:taukative/utils/my_sharepreference.dart';
import 'package:taukative/utils/toast_message.dart';
import '../utils/app_urls.dart';

class BaseRepository {
  int _refreshAttemptCount = 0;
  DateTime _refreshWindowStart = DateTime.now();

  // ---------------------------------------------------------
  // POST (JSON)
  // ---------------------------------------------------------
  Future<http.Response> postHttp({
    required Map<String, dynamic> data,
    required String api,
    bool token = false,
  }) async {
    String? accessToken;

    if (token) {
      accessToken = await MySharedPreferences.instance.getStringValue(
        "access_token",
      );
    }

    log(api, name: "POST URL");
    log(data.toString(), name: "POST BODY");

    final response = await http.post(
      Uri.parse(api),
      headers: accessToken == null
          ? {"Content-Type": "application/json"}
          : {
              "Content-Type": "application/json",
              "Authorization": "Bearer $accessToken",
            },
      body: json.encode(data),
    );

    log("${response.statusCode}", name: "POST Status");
    log(response.body, name: "POST Response");

    return _handleTokenRefresh(
      response,
      retry: () => postHttp(data: data, api: api, token: token),
      token: token,
    );
  }

  // ---------------------------------------------------------
  // MULTIPART - BASE64 / BYTES
  // ---------------------------------------------------------
  Future<http.Response> postMultipartWithBytes({
    required String api,
    Map<String, String>? fields,
    List<Map<String, dynamic>>? byteFiles,
    bool token = false,
  }) async {
    String? accessToken;

    final request = http.MultipartRequest("POST", Uri.parse(api));

    if (fields != null) {
      request.fields.addAll(fields);
    }

    if (token) {
      accessToken = await MySharedPreferences.instance.getStringValue(
        "access_token",
      );
      if (accessToken != null) {
        request.headers["Authorization"] = "Bearer $accessToken";
      }
    }

    if (byteFiles != null) {
      for (final f in byteFiles) {
        final bytes = f["bytes"] as Uint8List;
        final field = f["fileField"] ?? "image";
        final filename = f["filename"] ?? "upload.jpg";

        request.files.add(
          http.MultipartFile.fromBytes(field, bytes, filename: filename),
        );
      }
    }

    final streamed = await request.send();
    final response = await http.Response.fromStream(streamed);

    log("${response.statusCode}", name: "Multipart-Bytes Status");
    log(response.body, name: "Multipart-Bytes Response");

    return response;
  }

  // ---------------------------------------------------------
  // MULTIPART - FILE PATH
  // ---------------------------------------------------------
  Future<http.Response> postMultipart({
    required String api,
    Map<String, String>? fields,
    String? filePath,
    String fileField = "image",
    bool token = false,
  }) async {
    String? accessToken;

    final request = http.MultipartRequest("POST", Uri.parse(api));

    if (fields != null) {
      request.fields.addAll(fields);
    }

    if (token) {
      accessToken = await MySharedPreferences.instance.getStringValue(
        "access_token",
      );
      if (accessToken != null) {
        request.headers["Authorization"] = "Bearer $accessToken";
      }
    }

    // Attach file
    if (filePath != null && filePath.isNotEmpty) {
      try {
        final file = await http.MultipartFile.fromPath(fileField, filePath);
        request.files.add(file);
      } catch (e) {
        return http.Response(
          json.encode({
            "error": "Failed to attach file",
            "detail": e.toString(),
          }),
          500,
        );
      }
    }

    final streamed = await request.send();
    final response = await http.Response.fromStream(streamed);

    log("${response.statusCode}", name: "Multipart-File Status");
    log(response.body, name: "Multipart-File Response");

    return _handleTokenRefresh(
      response,
      retry: () => postMultipart(
        api: api,
        fields: fields,
        filePath: filePath,
        fileField: fileField,
        token: token,
      ),
      token: token,
    );
  }

  // ---------------------------------------------------------
  // GET Request
  // ---------------------------------------------------------
  Future<http.Response> getHttp({
    required String api,
    bool token = false,
  }) async {
    String? accessToken;

    if (token) {
      accessToken = await MySharedPreferences.instance.getStringValue(
        "access_token",
      );
    }

    final response = await http.get(
      Uri.parse(api),
      headers: accessToken == null
          ? {"Content-Type": "application/json"}
          : {
              "Content-Type": "application/json",
              "Authorization": "Bearer $accessToken",
            },
    );

    log("${response.statusCode}", name: "GET Status");

    return _handleTokenRefresh(
      response,
      retry: () => getHttp(api: api, token: token),
      token: token,
    );
  }

  // ---------------------------------------------------------
  // PUT Request
  // ---------------------------------------------------------
  Future<http.Response> putHttp({
    required Map<String, dynamic> data,
    required String api,
    bool token = false,
  }) async {
    String? accessToken;

    if (token) {
      accessToken = await MySharedPreferences.instance.getStringValue(
        "access_token",
      );
    }

    final response = await http.put(
      Uri.parse(api),
      headers: accessToken == null
          ? {"Content-Type": "application/json"}
          : {
              "Content-Type": "application/json",
              "Authorization": "Bearer $accessToken",
            },
      body: json.encode(data),
    );

    log("${response.statusCode}", name: "PUT Status");
    log(response.body, name: "PUT Response");

    return _handleTokenRefresh(
      response,
      retry: () => putHttp(data: data, api: api, token: token),
      token: token,
    );
  }

  // ---------------------------------------------------------
  // DELETE Request
  // ---------------------------------------------------------
  Future<http.Response> deleteHttp({
    required String api,
    bool token = false,
  }) async {
    String? accessToken;

    if (token) {
      accessToken = await MySharedPreferences.instance.getStringValue(
        "access_token",
      );
    }

    final response = await http.delete(
      Uri.parse(api),
      headers: accessToken == null
          ? {"Content-Type": "application/json"}
          : {
              "Content-Type": "application/json",
              "Authorization": "Bearer $accessToken",
            },
    );

    log("${response.statusCode}", name: "DELETE Status");

    return _handleTokenRefresh(
      response,
      retry: () => deleteHttp(api: api, token: token),
      token: token,
    );
  }

  // ---------------------------------------------------------
  // TOKEN REFRESH HANDLER
  // ---------------------------------------------------------
  Future<http.Response> _handleTokenRefresh(
    http.Response response, {
    required Function retry,
    required bool token,
  }) async {
    if (!token) return response;

    if (response.statusCode != 401) {
      return response;
    }

    final now = DateTime.now();

    if (now.difference(_refreshWindowStart) > Duration(seconds: 30)) {
      _refreshAttemptCount = 0;
      _refreshWindowStart = now;
    }

    if (_refreshAttemptCount >= 10) {
      return http.Response(
        json.encode({"error": "Too many refresh attempts"}),
        401,
      );
    }

    _refreshAttemptCount++;

    final status = await refreshToken();

    if (status == 200) return await retry();

    return http.Response(json.encode({}), 404);
  }

  // ---------------------------------------------------------
  // REFRESH TOKEN
  // ---------------------------------------------------------
  Future<int> refreshToken() async {
    String? refreshToken = await MySharedPreferences.instance.getStringValue(
      "refresh_token",
    );

    if (refreshToken == null) return 401;

    final url = AuthUrls.refreshToken;

    final response = await http.post(
      Uri.parse(url),
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $refreshToken",
      },
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);

      if (data["data"] != null) {
        await MySharedPreferences.instance.setStringValue(
          "access_token",
          data["data"]["access_token"],
        );
        await MySharedPreferences.instance.setStringValue(
          "refresh_token",
          data["data"]["refresh_token"],
        );
        return 200;
      }
    }

    if (response.statusCode == 401 || response.statusCode == 404) {
      await MySharedPreferences.instance.removeAll();
    }

    return response.statusCode;
  }

  Future<http.Response> _sendRequest({
    required String method,
    required String url,

    Map<String, dynamic>? body,
    bool requiresToken = false,
  }) async {
    String? accessToken;

    if (requiresToken) {
      accessToken = await MySharedPreferences.instance.getStringValue(
        "access_token",
      );
      log(accessToken.toString(), name: "access_token");
    }

    log(url, name: method);
    if (body != null) log(body.toString(), name: '$method data');

    final headers = {
      'Content-Type': 'application/json',
      // 'x-api-key': 'TungJJ5Jpnh4', // TODO: X API Key
      if (accessToken != null) 'Authorization': 'Bearer $accessToken',
    };

    late http.Response response;

    switch (method) {
      case "GET":
        response = await http.get(Uri.parse(url), headers: headers);
        break;
      case "POST":
        response = await http.post(
          Uri.parse(url),
          headers: headers,
          body: jsonEncode(body),
        );
        break;
      case "PUT":
        response = await http.put(
          Uri.parse(url),
          headers: headers,
          body: jsonEncode(body),
        );
        break;
      case "DELETE":
        response = await http.delete(Uri.parse(url), headers: headers);
        break;
      default:
        throw Exception("Unsupported method: $method");
    }

    log(response.statusCode.toString(), name: "$method → $url");

    if (response.statusCode == 401 && requiresToken) {
      return _handle401Retry(
        method: method,
        url: url,
        body: body,
        requiresToken: requiresToken,
      );
    }

    if (response.statusCode == 500) {
      toastMessage("Server error, Please try again Later!", isSuccess: false);
    }

    return response;
  }

  Future<http.Response> _handle401Retry({
    required String method,
    required String url,
    Map<String, dynamic>? body,
    required bool requiresToken,
  }) async {
    final now = DateTime.now();

    if (now.difference(_refreshWindowStart) > Duration(seconds: 30)) {
      _refreshAttemptCount = 0;
      _refreshWindowStart = now;
    }

    if (_refreshAttemptCount >= 10) {
      return http.Response(
        jsonEncode({'error': 'Too many refresh attempts'}),
        401,
      );
    }

    _refreshAttemptCount++;

    final refreshResult = await refreshToken();

    if (refreshResult == 200) {
      return _sendRequest(
        method: method,
        url: url,
        body: body,
        requiresToken: requiresToken,
      );
    }

    return http.Response(jsonEncode({}), 404);
  }

  Future<http.Response> postHttpForUploadImage({
    required String api,
    required Map<String, dynamic> data,
    bool token = false,
  }) {
    return _sendRequesForUploadImage(
      method: "POST",
      url: api,
      body: data,
      requiresToken: token,
    );
  }

  Future<http.Response> _sendRequesForUploadImage({
    required String method,
    required String url,
    Map<String, dynamic>? body,
    bool requiresToken = false,
  }) async {
    String? accessToken;

    if (requiresToken) {
      accessToken = await MySharedPreferences.instance.getStringValue(
        "access_token",
      );
      log(accessToken.toString(), name: "access_token");
    }

    log(url, name: method);

    final headers = {
      'Content-Type': 'application/json',
      if (accessToken != null) 'Authorization': 'Bearer $accessToken',
    };

    late http.Response response;

    switch (method) {
      case "GET":
        response = await http.get(Uri.parse(url), headers: headers);
        break;
      case "POST":
        response = await http.post(
          Uri.parse(url),
          headers: headers,
          body: jsonEncode(body),
        );
        break;
      case "PUT":
        response = await http.put(
          Uri.parse(url),
          headers: headers,
          body: jsonEncode(body),
        );
        break;
      case "DELETE":
        response = await http.delete(Uri.parse(url), headers: headers);
        break;
      default:
        throw Exception("Unsupported method: $method");
    }

    log(response.statusCode.toString(), name: "$method → $url");

    if (response.statusCode == 401 && requiresToken) {
      return _handle401Retry(
        method: method,
        url: url,
        body: body,
        requiresToken: requiresToken,
      );
    }

    if (response.statusCode == 500) {
      toastMessage("Server error, Please try again Later!", isSuccess: false);
    }

    return response;
  }
}
