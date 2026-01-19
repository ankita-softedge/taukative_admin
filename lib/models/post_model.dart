class UserModel {
  final String userId;
  final String name;
  final String username;
  final String email;
  final String? imageUrl;

  UserModel({
    required this.userId,
    required this.name,
    required this.username,
    required this.email,
    this.imageUrl,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      userId: json['user_id'],
      name: json['name'] ?? '',
      username: json['username'] ?? '',
      email: json['email'] ?? '',
      imageUrl: json['image_url'],
    );
  }
}
class AreaModel {
  final String areaId;
  final String name;
  final String? latitude;
  final String? longitude;

  AreaModel({
    required this.areaId,
    required this.name,
    this.latitude,
    this.longitude,
  });

  factory AreaModel.fromJson(Map<String, dynamic> json) {
    return AreaModel(
      areaId: json['area_id'],
      name: json['name'],
      latitude: json['latitude'],
      longitude: json['longitude'],
    );
  }
}


class PostModel {
  final String postId;
  final String content;
  final List<String> images;
  final String status;
  final bool isAdminPost;
  final UserModel? user;
  final AreaModel area;

  PostModel({
    required this.postId,
    required this.content,
    required this.images,
    required this.status,
    required this.isAdminPost,
    required this.area,
    this.user,
  });

  factory PostModel.fromJson(Map<String, dynamic> json) {
    return PostModel(
      postId: json['post_id'],
      content: json['content'] ?? '',
      images: List<String>.from(
        json['img_urls'] ?? json['image_urls'] ?? [],
      ),
      status: json['admin_post_status'] ?? '',
      isAdminPost: json['is_admin_post'] ?? false,
      user: json['user'] != null ? UserModel.fromJson(json['user']) : null,
      area: AreaModel.fromJson(json['area']),
    );
  }
}
