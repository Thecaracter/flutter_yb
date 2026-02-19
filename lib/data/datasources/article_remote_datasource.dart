import 'dart:convert';
import 'dart:async';
import 'package:http/http.dart' as http;
import '../../core/config/network_config.dart';
import '../../core/network/api_client.dart';
import '../models/article.dart';
import '../models/comment.dart';

abstract class IArticleRemoteDataSource {
  Future<List<Article>> fetchArticles({
    int page = 1,
    int pageSize = 20,
    String? category,
    String? token,
  });

  Future<Article> fetchArticleDetail(int id, {String? token});

  Future<List<Article>> searchArticles(String keyword, {String? token});

  Future<List<Article>> fetchArticlesByCategory(
    String category, {
    int page = 1,
    int pageSize = 20,
    String? token,
  });

  Future<List<String>> getCategories();

  Future<void> likeArticle({required int articleId, required String token});

  Future<List<Comment>> getArticleComments({
    required String articleUrl,
    String? token,
  });

  Future<Comment> createComment({
    required String articleUrl,
    required String content,
    required String token,
  });
}

class ArticleRemoteDataSource implements IArticleRemoteDataSource {
  final String baseUrl;
  late final http.Client _httpClient;

  ArticleRemoteDataSource({String? baseUrl, http.Client? httpClient})
    : baseUrl = baseUrl ?? NetworkConfig.baseUrl {
    _httpClient = httpClient ?? http.Client();
  }

  @override
  Future<List<Article>> fetchArticles({
    int page = 1,
    int pageSize = 20,
    String? category,
    String? token,
  }) async {
    try {
      final url = Uri.parse('$baseUrl${ApiEndpoints.articles}').replace(
        queryParameters: {
          'page': page.toString(),
          'pageSize': pageSize.toString(),
        },
      );

      late http.Response response;
      try {
        final headers = <String, String>{
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'User-Agent': 'Berita-App/1.0',
        };

        response = await _httpClient
            .get(url, headers: headers)
            .timeout(
              const Duration(seconds: 30),
              onTimeout: () {
                throw TimeoutException('Request timeout');
              },
            );
      } on http.ClientException catch (e) {
        throw ApiException(
          message: 'Network error: ${e.toString()}',
          originalError: e,
        );
      }

      if (response.body.length > 500) {
      } else {}

      if (response.statusCode == 200) {
        if (response.body.isEmpty) {
          throw ApiException(message: 'Empty response body');
        }
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final articles = List<Article>.from(
          (data['articles'] as List? ?? []).map(
            (x) => Article.fromJson(x as Map<String, dynamic>),
          ),
        );
        return articles;
      } else {
        throw ApiException(
          statusCode: response.statusCode,
          message: 'Failed to load articles: ${response.statusCode}',
        );
      }
    } on TimeoutException {
      throw ApiException(message: 'Request timeout. Please try again.');
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(message: 'Error fetching articles: $e');
    }
  }

  @override
  Future<Article> fetchArticleDetail(int id, {String? token}) async {
    try {
      throw ApiException(message: 'Article detail tidak tersedia');
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(message: 'Error fetching article detail: $e');
    }
  }

  @override
  Future<List<Article>> searchArticles(String keyword, {String? token}) async {
    if (keyword.trim().isEmpty) {
      throw ApiException(message: 'Keyword tidak boleh kosong');
    }

    try {
      final url = Uri.parse(
        '$baseUrl${ApiEndpoints.articlesSearch}',
      ).replace(queryParameters: {'q': keyword, 'page': '1', 'pageSize': '20'});

      late http.Response response;
      try {
        final headers = <String, String>{
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'User-Agent': 'Berita-App/1.0',
        };

        response = await _httpClient
            .get(url, headers: headers)
            .timeout(
              const Duration(seconds: 30),
              onTimeout: () {
                throw TimeoutException('Request timeout');
              },
            );
      } on http.ClientException catch (e) {
        throw ApiException(
          message: 'Network error: ${e.toString()}',
          originalError: e,
        );
      }

      if (response.body.length > 500) {
      } else {}

      if (response.statusCode == 200) {
        if (response.body.isEmpty) {
          throw ApiException(message: 'Empty response body');
        }
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final articles = List<Article>.from(
          (data['articles'] as List? ?? []).map(
            (x) => Article.fromJson(x as Map<String, dynamic>),
          ),
        );
        return articles;
      } else {
        throw ApiException(
          statusCode: response.statusCode,
          message: 'Failed to search articles: ${response.statusCode}',
        );
      }
    } on TimeoutException {
      throw ApiException(message: 'Search request timeout. Please try again.');
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(message: 'Error searching articles: $e');
    }
  }

  @override
  Future<List<Article>> fetchArticlesByCategory(
    String category, {
    int page = 1,
    int pageSize = 20,
    String? token,
  }) async {
    try {
      final url =
          Uri.parse(
            '$baseUrl${ApiEndpoints.articlesByCategory.replaceFirst(':category', category)}',
          ).replace(
            queryParameters: {
              'page': page.toString(),
              'pageSize': pageSize.toString(),
            },
          );

      late http.Response response;
      try {
        final headers = <String, String>{
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'User-Agent': 'Berita-App/1.0',
        };

        response = await _httpClient
            .get(url, headers: headers)
            .timeout(
              const Duration(seconds: 30),
              onTimeout: () {
                throw TimeoutException('Request timeout');
              },
            );
      } on http.ClientException catch (e) {
        throw ApiException(
          message: 'Network error: ${e.toString()}',
          originalError: e,
        );
      }

      if (response.body.length > 500) {
      } else {}

      if (response.statusCode == 200) {
        if (response.body.isEmpty) {
          throw ApiException(message: 'Empty response body');
        }
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final articles = List<Article>.from(
          (data['articles'] as List? ?? []).map(
            (x) => Article.fromJson(x as Map<String, dynamic>),
          ),
        );
        return articles;
      } else {
        throw ApiException(
          statusCode: response.statusCode,
          message:
              'Failed to load articles for category: ${response.statusCode}',
        );
      }
    } on TimeoutException {
      throw ApiException(
        message: 'Category request timeout. Please try again.',
      );
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(message: 'Error fetching articles by category: $e');
    }
  }

  @override
  Future<List<String>> getCategories() async {
    try {
      final url = Uri.parse('$baseUrl${ApiEndpoints.articlesCategories}');

      late http.Response response;
      try {
        final headers = <String, String>{
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'User-Agent': 'Berita-App/1.0',
        };

        response = await _httpClient
            .get(url, headers: headers)
            .timeout(
              const Duration(seconds: 30),
              onTimeout: () {
                throw TimeoutException('Request timeout');
              },
            );
      } on http.ClientException catch (e) {
        throw ApiException(
          message: 'Network error: ${e.toString()}',
          originalError: e,
        );
      }

      if (response.body.length > 500) {
      } else {}

      if (response.statusCode == 200) {
        if (response.body.isEmpty) {
          throw ApiException(message: 'Empty response body');
        }
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final categories = List<String>.from(
          (data['categories'] as List? ?? []).cast<String>(),
        );
        return categories;
      } else {
        throw ApiException(
          statusCode: response.statusCode,
          message: 'Failed to load categories: ${response.statusCode}',
        );
      }
    } on TimeoutException {
      throw ApiException(
        message: 'Categories request timeout. Please try again.',
      );
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(message: 'Error fetching categories: $e');
    }
  }

  @override
  Future<void> likeArticle({
    required int articleId,
    required String token,
  }) async {
    try {
      final url = Uri.parse(
        '$baseUrl${ApiEndpoints.likeArticle.replaceFirst(':id', articleId.toString())}',
      );

      final response = await _httpClient
          .post(
            url,
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode != 200) {
        throw ApiException(
          statusCode: response.statusCode,
          message: 'Failed to like article: ${response.statusCode}',
        );
      }
    } on TimeoutException {
      throw ApiException(message: 'Like article request timeout');
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(message: 'Error liking article: $e');
    }
  }

  @override
  Future<List<Comment>> getArticleComments({
    required String articleUrl,
    String? token,
  }) async {
    try {
      final url = Uri.parse(
        '$baseUrl${ApiEndpoints.comments}?article_url=${Uri.encodeComponent(articleUrl)}',
      );

      final headers = <String, String>{
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      };
      if (token != null) {
        headers['Authorization'] = 'Bearer $token';
      }

      final response = await _httpClient
          .get(url, headers: headers)
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        if (response.body.isEmpty) {
          return [];
        }
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final comments = (data['comments'] as List? ?? [])
            .map((c) => Comment.fromJson(c as Map<String, dynamic>))
            .toList();
        return comments;
      } else {
        return [];
      }
    } on TimeoutException {
      return [];
    } catch (e) {
      return [];
    }
  }

  @override
  Future<Comment> createComment({
    required String articleUrl,
    required String content,
    required String token,
  }) async {
    try {
      final url = Uri.parse('$baseUrl${ApiEndpoints.comments}');

      final response = await _httpClient
          .post(
            url,
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
            body: jsonEncode({'article_url': articleUrl, 'content': content}),
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 201 || response.statusCode == 200) {
        if (response.body.isEmpty) {
          throw ApiException(message: 'Empty response body');
        }
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final comment = Comment.fromJson(
          data['comment'] as Map<String, dynamic>? ?? data,
        );
        return comment;
      } else {
        throw ApiException(
          statusCode: response.statusCode,
          message: 'Failed to create comment: ${response.statusCode}',
        );
      }
    } on TimeoutException {
      throw ApiException(message: 'Create comment request timeout');
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(message: 'Error creating comment: $e');
    }
  }
}
