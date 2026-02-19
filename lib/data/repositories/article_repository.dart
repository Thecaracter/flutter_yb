import '../../domain/repositories/article_repository.dart';
import '../datasources/article_remote_datasource.dart';
import '../models/article.dart';
import '../models/comment.dart';

class ArticleRepository implements IArticleRepository {
  final IArticleRemoteDataSource remoteDataSource;

  ArticleRepository({required this.remoteDataSource});

  @override
  Future<List<Article>> getArticles({
    int page = 1,
    int pageSize = 20,
    String? category,
    String? token,
  }) async {
    try {
      return await remoteDataSource.fetchArticles(
        page: page,
        pageSize: pageSize,
        category: category,
        token: token,
      );
    } catch (e) {
      throw Exception('Failed to load articles: $e');
    }
  }

  @override
  Future<Article> getArticleDetail(int id, {String? token}) async {
    try {
      return await remoteDataSource.fetchArticleDetail(id, token: token);
    } catch (e) {
      throw Exception('Failed to load article detail: $e');
    }
  }

  @override
  Future<List<Article>> searchArticles(String keyword, {String? token}) async {
    try {
      return await remoteDataSource.searchArticles(keyword, token: token);
    } catch (e) {
      throw Exception('Failed to search articles: $e');
    }
  }

  @override
  Future<List<Article>> getArticlesByCategory(
    String category, {
    int page = 1,
    int pageSize = 20,
    String? token,
  }) async {
    try {
      return await remoteDataSource.fetchArticlesByCategory(
        category,
        page: page,
        pageSize: pageSize,
        token: token,
      );
    } catch (e) {
      throw Exception('Failed to load articles by category: $e');
    }
  }

  @override
  Future<void> likeArticle({
    required int articleId,
    required String token,
  }) async {
    try {
      await remoteDataSource.likeArticle(articleId: articleId, token: token);
    } catch (e) {
      throw Exception('Failed to like article: $e');
    }
  }

  @override
  Future<List<Comment>> getArticleComments({
    required String articleUrl,
    String? token,
  }) async {
    try {
      return await remoteDataSource.getArticleComments(
        articleUrl: articleUrl,
        token: token,
      );
    } catch (e) {
      throw Exception('Failed to load comments: $e');
    }
  }

  @override
  Future<Comment> createComment({
    required String articleUrl,
    required String content,
    required String token,
  }) async {
    try {
      return await remoteDataSource.createComment(
        articleUrl: articleUrl,
        content: content,
        token: token,
      );
    } catch (e) {
      throw Exception('Failed to create comment: $e');
    }
  }
}
