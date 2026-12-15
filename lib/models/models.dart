class UserModel {
  final String id;
  final String username;
  final String displayName;
  final String? avatarUrl;
  final String? bio;
  final bool isPremium;
  final bool isVerified;

  UserModel({
    required this.id,
    required this.username,
    required this.displayName,
    this.avatarUrl,
    this.bio,
    this.isPremium = false,
    this.isVerified = false,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
        id: json['id'] ?? '',
        username: json['username'] ?? '',
        displayName: json['displayName'] ?? json['username'] ?? '',
        avatarUrl: json['avatarUrl'] ?? json['photoURL'],
        bio: json['bio'],
        isPremium: json['isPremium'] == true,
        isVerified: json['isVerified'] == true,
      );
}

class PostModel {
  final String id;
  final String type;
  final String userId;
  final String username;
  final String? userAvatar;
  final String? caption;
  final List<String> imageUrls;
  final int likes;
  final int commentsCount;

  PostModel({
    required this.id,
    required this.type,
    required this.userId,
    required this.username,
    this.userAvatar,
    this.caption,
    this.imageUrls = const [],
    this.likes = 0,
    this.commentsCount = 0,
  });

  factory PostModel.fromJson(Map<String, dynamic> json) => PostModel(
        id: json['id'] ?? '',
        type: json['type'] ?? 'feed',
        userId: json['userId'] ?? '',
        username: json['username'] ?? '',
        userAvatar: json['userAvatar'],
        caption: json['caption'],
        imageUrls: (json['imageUrls'] as List?)?.cast<String>() ?? const [],
        likes: json['likes'] ?? 0,
        commentsCount: json['commentsCount'] ?? 0,
      );
}
