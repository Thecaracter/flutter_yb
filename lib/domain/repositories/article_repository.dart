import '../../data/models/article.dart';
import '../../data/models/comment.dart';

abstract class IArticleRepository {
  ///
  /// - [page]: Nomor halaman (default: 1)
  /// - [pageSize]: Jumlah items per halaman (default: 20)
  /// - [category]: Filter kategori articles (optional)
  /// - [token]: Authentication token (optional)
  Future<List<Article>> getArticles({
    int page = 1,
    int pageSize = 20,
    String? category,
    String? token,
  });

  Future<Article> getArticleDetail(int id, {String? token});

  Future<List<Article>> searchArticles(String keyword, {String? token});

  Future<List<Article>> getArticlesByCategory(
    String category, {
    int page = 1,
    int pageSize = 20,
    String? token,
  });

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
