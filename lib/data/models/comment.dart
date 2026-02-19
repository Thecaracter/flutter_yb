import 'package:equatable/equatable.dart';

class Comment extends Equatable {
  final int id;
  final String articleUrl;
  final int userId;
  final String userName;
  final String content;
  final DateTime createdAt;
  final DateTime? updatedAt;

  const Comment({
    required this.id,
    required this.articleUrl,
    required this.userId,
    required this.userName,
    required this.content,
    required this.createdAt,
    this.updatedAt,
  });

  factory Comment.fromJson(Map<String, dynamic> json) {
    String userName = 'Anonymous';
    int userId = 0;

    if (json['users'] != null && json['users'] is Map) {
      userName = (json['users'] as Map)['full_name'] as String? ?? 'Anonymous';
      userId = (json['users'] as Map)['id'] as int? ?? 0;
    } else {
      userName =
          json['user_name'] as String? ??
          json['userName'] as String? ??
          'Anonymous';
      userId = json['user_id'] as int? ?? json['userId'] as int? ?? 0;
    }

    return Comment(
      id: json['id'] as int? ?? 0,
      articleUrl: json['article_url'] as String? ?? '',
      userId: userId,
      userName: userName,
      content: json['content'] as String? ?? '',
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : DateTime.now(),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'article_url': articleUrl,
      'user_id': userId,
      'full_name': userName,
      'content': content,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  @override
  List<Object?> get props => [
    id,
    articleUrl,
    userId,
    userName,
    content,
    createdAt,
    updatedAt,
  ];
}
