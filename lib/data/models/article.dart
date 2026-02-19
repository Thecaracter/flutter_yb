import 'package:equatable/equatable.dart';

class Article extends Equatable {
  final int id;
  final String title;
  final String description;
  final String content;
  final String image;
  final String author;
  final DateTime publishedDate;
  final String category;
  final String? url;
  final String? source;

  const Article({
    required this.id,
    required this.title,
    required this.description,
    required this.content,
    required this.image,
    required this.author,
    required this.publishedDate,
    this.category = 'General',
    this.url,
    this.source,
  });

  factory Article.fromJson(Map<String, dynamic> json) {
    DateTime publishedDate = DateTime.now();
    try {
      if (json['publishedDate'] != null) {
        publishedDate = DateTime.parse(json['publishedDate'] as String);
      } else if (json['publishedAt'] != null) {
        publishedDate = DateTime.parse(json['publishedAt'] as String);
      }
    } catch (e) {}

    int id = json['id'] as int? ?? (json['url'] as String?)?.hashCode ?? 0;

    String? sourceName;
    if (json['source'] is Map) {
      sourceName = (json['source'] as Map)['name'] as String?;
    } else if (json['source'] is String) {
      sourceName = json['source'] as String?;
    }

    return Article(
      id: id,
      title: (json['title'] as String? ?? '').trim(),
      description: (json['description'] as String? ?? '').trim(),
      content: (json['content'] as String? ?? '').trim(),
      image: (json['image'] as String? ?? json['urlToImage'] as String? ?? '')
          .trim(),
      author: (json['author'] as String? ?? 'Unknown Author').trim(),
      publishedDate: publishedDate,
      category: json['category'] as String? ?? 'General',
      url: json['url'] as String?,
      source: sourceName,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'content': content,
      'image': image,
      'author': author,
      'publishedDate': publishedDate.toIso8601String(),
      'publishedAt': publishedDate.toIso8601String(),
      'category': category,
      'url': url,
      'source': source,
    };
  }

  Article copyWith({
    int? id,
    String? title,
    String? description,
    String? content,
    String? image,
    String? author,
    DateTime? publishedDate,
    String? category,
    String? url,
    String? source,
  }) {
    return Article(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      content: content ?? this.content,
      image: image ?? this.image,
      author: author ?? this.author,
      publishedDate: publishedDate ?? this.publishedDate,
      category: category ?? this.category,
      url: url ?? this.url,
      source: source ?? this.source,
    );
  }

  @override
  List<Object?> get props => [
    id,
    title,
    description,
    content,
    image,
    author,
    publishedDate,
    category,
    url,
    source,
  ];
}
