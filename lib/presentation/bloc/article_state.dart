import 'package:equatable/equatable.dart';
import '../../data/models/article.dart';
import '../../data/models/comment.dart';

abstract class ArticleState extends Equatable {
  final bool isOnline;

  const ArticleState({this.isOnline = true});

  @override
  List<Object?> get props => [isOnline];
}

class ArticleInitial extends ArticleState {
  const ArticleInitial({bool isOnline = true}) : super(isOnline: isOnline);
}

class ArticleLoading extends ArticleState {
  final String message;

  const ArticleLoading({
    this.message = 'Loading articles...',
    bool isOnline = true,
  }) : super(isOnline: isOnline);

  @override
  List<Object?> get props => [message, isOnline];
}

class ArticleLoadingMore extends ArticleState {
  final List<Article> articles;
  final int currentPage;
  final String? searchKeyword;
  final String? category;

  const ArticleLoadingMore({
    required this.articles,
    required this.currentPage,
    this.searchKeyword,
    this.category,
    bool isOnline = true,
  }) : super(isOnline: isOnline);

  @override
  List<Object?> get props => [
    articles,
    currentPage,
    searchKeyword,
    category,
    isOnline,
  ];
}

class ArticleLoaded extends ArticleState {
  final List<Article> articles;
  final bool hasReachedMax;
  final int currentPage;
  final String? searchKeyword;
  final String? category;

  const ArticleLoaded({
    required this.articles,
    this.hasReachedMax = false,
    this.currentPage = 1,
    this.searchKeyword,
    this.category,
    bool isOnline = true,
  }) : super(isOnline: isOnline);

  @override
  List<Object?> get props => [
    articles,
    hasReachedMax,
    currentPage,
    searchKeyword,
    category,
    isOnline,
  ];
}

class ArticleError extends ArticleState {
  final String message;
  final String? code;
  final String? lastSearchKeyword;
  final String? lastCategory;

  const ArticleError(
    this.message, {
    this.code,
    this.lastSearchKeyword,
    this.lastCategory,
    bool isOnline = true,
  }) : super(isOnline: isOnline);

  @override
  List<Object?> get props => [
    message,
    code,
    lastSearchKeyword,
    lastCategory,
    isOnline,
  ];
}

class ArticleSearched extends ArticleState {
  final List<Article> articles;
  final String searchKeyword;
  final String? category;

  const ArticleSearched(
    this.articles, {
    this.searchKeyword = '',
    this.category,
    bool isOnline = true,
  }) : super(isOnline: isOnline);

  @override
  List<Object?> get props => [articles, searchKeyword, category, isOnline];
}

class ArticleDetailLoading extends ArticleState {
  const ArticleDetailLoading({bool isOnline = true})
    : super(isOnline: isOnline);
}

class ArticleDetailLoaded extends ArticleState {
  final Article article;

  const ArticleDetailLoaded(this.article, {bool isOnline = true})
    : super(isOnline: isOnline);

  @override
  List<Object?> get props => [article, isOnline];
}

class ArticleDetailError extends ArticleState {
  final String message;

  const ArticleDetailError(this.message, {bool isOnline = true})
    : super(isOnline: isOnline);

  @override
  List<Object?> get props => [message, isOnline];
}

class ArticleLiking extends ArticleState {
  const ArticleLiking({bool isOnline = true}) : super(isOnline: isOnline);
}

class ArticleLiked extends ArticleState {
  const ArticleLiked({bool isOnline = true}) : super(isOnline: isOnline);
}

class ArticleCommentsLoading extends ArticleState {
  const ArticleCommentsLoading({bool isOnline = true})
    : super(isOnline: isOnline);
}

class ArticleCommentsLoaded extends ArticleState {
  final List<Comment> comments;

  const ArticleCommentsLoaded(this.comments, {bool isOnline = true})
    : super(isOnline: isOnline);

  @override
  List<Object?> get props => [comments, isOnline];
}

class ArticleCommentCreating extends ArticleState {
  const ArticleCommentCreating({bool isOnline = true})
    : super(isOnline: isOnline);
}

class ArticleCommentCreated extends ArticleState {
  final Comment comment;

  const ArticleCommentCreated(this.comment, {bool isOnline = true})
    : super(isOnline: isOnline);

  @override
  List<Object?> get props => [comment, isOnline];
}

class ArticleActionError extends ArticleState {
  final String message;
  final String? code;

  const ArticleActionError(this.message, {this.code, bool isOnline = true})
    : super(isOnline: isOnline);

  @override
  List<Object?> get props => [message, code, isOnline];
}

class ConnectionStatusChanged extends ArticleState {
  const ConnectionStatusChanged({required bool isOnline})
    : super(isOnline: isOnline);

  @override
  List<Object?> get props => [isOnline];
}
