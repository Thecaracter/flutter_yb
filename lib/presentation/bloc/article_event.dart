import 'package:equatable/equatable.dart';

abstract class ArticleEvent extends Equatable {
  const ArticleEvent();

  @override
  List<Object?> get props => [];
}

class FetchArticlesEvent extends ArticleEvent {
  final String? category;
  final int page;
  final int pageSize;

  const FetchArticlesEvent({this.category, this.page = 1, this.pageSize = 20});

  @override
  List<Object?> get props => [category, page, pageSize];
}

class LoadMoreArticlesEvent extends ArticleEvent {
  final String? category;

  const LoadMoreArticlesEvent({this.category});

  @override
  List<Object?> get props => [category];
}

class RefreshArticlesEvent extends ArticleEvent {
  final String? category;

  const RefreshArticlesEvent({this.category});

  @override
  List<Object?> get props => [category];
}

class SearchArticlesEvent extends ArticleEvent {
  final String keyword;
  final String? category;

  const SearchArticlesEvent(this.keyword, {this.category});

  @override
  List<Object?> get props => [keyword, category];
}

class FilterByCategory extends ArticleEvent {
  final String category;

  const FilterByCategory(this.category);

  @override
  List<Object?> get props => [category];
}

class ClearSearchAndFilter extends ArticleEvent {
  const ClearSearchAndFilter();
}

class FetchArticleDetailEvent extends ArticleEvent {
  final int articleId;

  const FetchArticleDetailEvent(this.articleId);

  @override
  List<Object?> get props => [articleId];
}

class LikeArticleEvent extends ArticleEvent {
  final int articleId;
  final String token;

  const LikeArticleEvent({required this.articleId, required this.token});

  @override
  List<Object?> get props => [articleId, token];
}

class GetArticleCommentsEvent extends ArticleEvent {
  final String articleUrl;
  final String? token;

  const GetArticleCommentsEvent({required this.articleUrl, this.token});

  @override
  List<Object?> get props => [articleUrl, token];
}

class CreateArticleCommentEvent extends ArticleEvent {
  final String articleUrl;
  final String content;
  final String token;

  const CreateArticleCommentEvent({
    required this.articleUrl,
    required this.content,
    required this.token,
  });

  @override
  List<Object?> get props => [articleUrl, content, token];
}

class ConnectivityChangedEvent extends ArticleEvent {
  final bool isConnected;

  const ConnectivityChangedEvent(this.isConnected);

  @override
  List<Object?> get props => [isConnected];
}
