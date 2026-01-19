class UserModel {
  final String userId;
  final String name;
  final String email;
  final String? username;
  final String firebaseUid;
  final String? imageUrl;
  final bool isAdmin;
  final DateTime createdAt;
  final DateTime updatedAt;

  final String? latestActivityId;
  final double? currentLatitude;
  final double? currentLongitude;
  final double? lastLatitude;
  final double? lastLongitude;
  final String? activityType;
  final String? areaName;
  final DateTime? activityCreatedAt;

  UserModel({
    required this.userId,
    required this.name,
    required this.email,
    this.username,
    required this.firebaseUid,
    this.imageUrl,
    required this.isAdmin,
    required this.createdAt,
    required this.updatedAt,
    this.latestActivityId,
    this.currentLatitude,
    this.currentLongitude,
    this.lastLatitude,
    this.lastLongitude,
    this.activityType,
    this.areaName,
    this.activityCreatedAt,
  });

  /// from JSON
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      userId: json['user_id'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      username: json['username'],
      firebaseUid: json['firebase_uid']?.toString() ?? '',
      imageUrl: json['image_url'],
      isAdmin: json['is_admin'] ?? false,
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
      latestActivityId: json['latest_activity_id'],
      currentLatitude: _toDouble(json['current_latitude']),
      currentLongitude: _toDouble(json['current_longitude']),
      lastLatitude: _toDouble(json['last_latitude']),
      lastLongitude: _toDouble(json['last_longitude']),
      activityType: json['activity_type'],
      areaName: json['area_name'],
      activityCreatedAt: json['activity_created_at'] != null
          ? DateTime.parse(json['activity_created_at'])
          : null,
    );
  }

  /// to JSON
  Map<String, dynamic> toJson() {
    return {
      "user_id": userId,
      "name": name,
      "email": email,
      "username": username,
      "firebase_uid": firebaseUid,
      "image_url": imageUrl,
      "is_admin": isAdmin,
      "created_at": createdAt.toIso8601String(),
      "updated_at": updatedAt.toIso8601String(),
      "latest_activity_id": latestActivityId,
      "current_latitude": currentLatitude,
      "current_longitude": currentLongitude,
      "last_latitude": lastLatitude,
      "last_longitude": lastLongitude,
      "activity_type": activityType,
      "area_name": areaName,
      "activity_created_at": activityCreatedAt?.toIso8601String(),
    };
  }

  /// helper to safely parse double
  static double? _toDouble(dynamic value) {
    if (value == null) return null;
    return value is double ? value : double.tryParse(value.toString());
  }
}
