import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/network/connectivity_service.dart';
import '../../domain/repositories/article_repository.dart';
import 'article_event.dart';
import 'article_state.dart';

class ArticleBloc extends Bloc<ArticleEvent, ArticleState> {
  final IArticleRepository articleRepository;
  final IConnectivityService connectivityService;

  String? _currentCategory;
  String? _currentSearchKeyword;
  late StreamSubscription<bool> _connectivitySubscription;
  bool _isConnected = true;

  ArticleBloc({
    required this.articleRepository,
    required this.connectivityService,
  }) : super(const ArticleInitial()) {
    on<FetchArticlesEvent>(_onFetchArticles);
    on<LoadMoreArticlesEvent>(_onLoadMoreArticles);
    on<RefreshArticlesEvent>(_onRefreshArticles);
    on<SearchArticlesEvent>(_onSearchArticles);
    on<FilterByCategory>(_onFilterByCategory);
    on<ClearSearchAndFilter>(_onClearSearchAndFilter);
    on<FetchArticleDetailEvent>(_onFetchArticleDetail);
    on<LikeArticleEvent>(_onLikeArticle);
    on<GetArticleCommentsEvent>(_onGetArticleComments);
    on<CreateArticleCommentEvent>(_onCreateComment);
    on<ConnectivityChangedEvent>(_onConnectivityChanged);

    _initializeConnectivityListener();
  }

  void _initializeConnectivityListener() {
    _connectivitySubscription = connectivityService.connectionStatusStream
        .listen((isConnected) {
          _isConnected = isConnected;
          add(ConnectivityChangedEvent(isConnected));
        });
  }

  Future<void> _onConnectivityChanged(
    ConnectivityChangedEvent event,
    Emitter<ArticleState> emit,
  ) async {
    final currentState = state;

    if (event.isConnected && currentState is ArticleError) {
      // Attempt to restore previous state after reconnect
      if (_currentSearchKeyword != null) {
        add(
          SearchArticlesEvent(
            _currentSearchKeyword!,
            category: _currentCategory,
          ),
        );
      } else if (_currentCategory != null) {
        add(FetchArticlesEvent(category: _currentCategory));
      } else {
        add(const FetchArticlesEvent());
      }
    } else {
      // Just update connectivity status
      if (currentState is ArticleLoaded) {
        emit(
          ArticleLoaded(
            articles: currentState.articles,
            hasReachedMax: currentState.hasReachedMax,
            currentPage: currentState.currentPage,
            searchKeyword: currentState.searchKeyword,
            category: currentState.category,
            isOnline: event.isConnected,
          ),
        );
      } else if (currentState is ArticleSearched) {
        emit(
          ArticleSearched(
            currentState.articles,
            searchKeyword: currentState.searchKeyword,
            category: currentState.category,
            isOnline: event.isConnected,
          ),
        );
      }
    }
  }

  Future<void> _onFetchArticles(
    FetchArticlesEvent event,
    Emitter<ArticleState> emit,
  ) async {
    if (state is ArticleLoaded && event.page == 1) {
      return;
    }

    try {
      emit(ArticleLoading(isOnline: _isConnected));

      _currentCategory = event.category;
      _currentSearchKeyword = null;

      final articles = await articleRepository.getArticles(
        page: 1,
        pageSize: event.pageSize,
        category: event.category,
      );

      emit(
        ArticleLoaded(
          articles: articles,
          hasReachedMax: articles.isEmpty,
          currentPage: 2,
          category: event.category,
          isOnline: _isConnected,
        ),
      );
    } catch (e) {
      emit(
        ArticleError(
          e.toString(),
          lastCategory: _currentCategory,
          isOnline: _isConnected,
        ),
      );
    }
  }

  Future<void> _onLoadMoreArticles(
    LoadMoreArticlesEvent event,
    Emitter<ArticleState> emit,
  ) async {
    if (state is! ArticleLoaded) return;

    final loadedState = state as ArticleLoaded;

    if (loadedState.hasReachedMax) return;

    try {
      emit(
        ArticleLoadingMore(
          articles: loadedState.articles,
          currentPage: loadedState.currentPage,
          searchKeyword: loadedState.searchKeyword,
          category: loadedState.category,
          isOnline: _isConnected,
        ),
      );

      final articles = await articleRepository.getArticles(
        page: loadedState.currentPage,
        pageSize: 20,
        category: event.category ?? _currentCategory,
      );

      emit(
        ArticleLoaded(
          articles: [...loadedState.articles, ...articles],
          hasReachedMax: articles.isEmpty,
          currentPage: loadedState.currentPage + 1,
          category: loadedState.category,
          searchKeyword: loadedState.searchKeyword,
          isOnline: _isConnected,
        ),
      );
    } catch (e) {
      emit(
        ArticleError(
          e.toString(),
          lastCategory: _currentCategory,
          isOnline: _isConnected,
        ),
      );
    }
  }

  Future<void> _onRefreshArticles(
    RefreshArticlesEvent event,
    Emitter<ArticleState> emit,
  ) async {
    try {
      emit(ArticleLoading(isOnline: _isConnected));

      _currentCategory = event.category;
      _currentSearchKeyword = null;

      final articles = await articleRepository.getArticles(
        page: 1,
        category: event.category,
      );

      emit(
        ArticleLoaded(
          articles: articles,
          hasReachedMax: articles.isEmpty,
          currentPage: 2,
          category: event.category,
          isOnline: _isConnected,
        ),
      );
    } catch (e) {
      emit(
        ArticleError(
          e.toString(),
          lastCategory: _currentCategory,
          isOnline: _isConnected,
        ),
      );
    }
  }

  Future<void> _onSearchArticles(
    SearchArticlesEvent event,
    Emitter<ArticleState> emit,
  ) async {
    if (event.keyword.isEmpty) {
      add(const ClearSearchAndFilter());
      return;
    }

    try {
      emit(ArticleLoading(isOnline: _isConnected));

      _currentSearchKeyword = event.keyword;
      _currentCategory = event.category;

      final articles = await articleRepository.searchArticles(event.keyword);

      // Filter by category if provided
      var filteredArticles = articles;
      if (event.category != null) {
        filteredArticles = articles
            .where(
              (article) =>
                  article.category.toLowerCase() ==
                  event.category!.toLowerCase(),
            )
            .toList();
      }

      emit(
        ArticleSearched(
          filteredArticles,
          searchKeyword: event.keyword,
          category: event.category,
          isOnline: _isConnected,
        ),
      );
    } catch (e) {
      emit(
        ArticleError(
          e.toString(),
          lastSearchKeyword: _currentSearchKeyword,
          lastCategory: _currentCategory,
          isOnline: _isConnected,
        ),
      );
    }
  }

  Future<void> _onFilterByCategory(
    FilterByCategory event,
    Emitter<ArticleState> emit,
  ) async {
    try {
      emit(ArticleLoading(isOnline: _isConnected));

      _currentCategory = event.category;
      _currentSearchKeyword = null;

      final articles = await articleRepository.getArticles(
        page: 1,
        category: event.category,
      );

      emit(
        ArticleLoaded(
          articles: articles,
          hasReachedMax: articles.isEmpty,
          currentPage: 2,
          category: event.category,
          isOnline: _isConnected,
        ),
      );
    } catch (e) {
      emit(
        ArticleError(
          e.toString(),
          lastCategory: _currentCategory,
          isOnline: _isConnected,
        ),
      );
    }
  }

  Future<void> _onClearSearchAndFilter(
    ClearSearchAndFilter event,
    Emitter<ArticleState> emit,
  ) async {
    try {
      emit(ArticleLoading(isOnline: _isConnected));

      _currentCategory = null;
      _currentSearchKeyword = null;

      final articles = await articleRepository.getArticles(page: 1);

      emit(
        ArticleLoaded(
          articles: articles,
          hasReachedMax: articles.isEmpty,
          currentPage: 2,
          isOnline: _isConnected,
        ),
      );
    } catch (e) {
      emit(ArticleError(e.toString(), isOnline: _isConnected));
    }
  }

  Future<void> _onFetchArticleDetail(
    FetchArticleDetailEvent event,
    Emitter<ArticleState> emit,
  ) async {
    try {
      emit(ArticleDetailLoading(isOnline: _isConnected));

      final article = await articleRepository.getArticleDetail(event.articleId);

      emit(ArticleDetailLoaded(article, isOnline: _isConnected));
    } catch (e) {
      emit(ArticleDetailError(e.toString(), isOnline: _isConnected));
    }
  }

  Future<void> _onLikeArticle(
    LikeArticleEvent event,
    Emitter<ArticleState> emit,
  ) async {
    try {
      emit(ArticleLiking(isOnline: _isConnected));

      await articleRepository.likeArticle(
        articleId: event.articleId,
        token: event.token,
      );

      emit(ArticleLiked(isOnline: _isConnected));
    } catch (e) {
      emit(ArticleActionError(e.toString(), isOnline: _isConnected));
    }
  }

  Future<void> _onGetArticleComments(
    GetArticleCommentsEvent event,
    Emitter<ArticleState> emit,
  ) async {
    try {
      emit(ArticleCommentsLoading(isOnline: _isConnected));

      final comments = await articleRepository.getArticleComments(
        articleUrl: event.articleUrl,
        token: event.token,
      );

      emit(ArticleCommentsLoaded(comments, isOnline: _isConnected));
    } catch (e) {
      emit(ArticleActionError(e.toString(), isOnline: _isConnected));
    }
  }

  Future<void> _onCreateComment(
    CreateArticleCommentEvent event,
    Emitter<ArticleState> emit,
  ) async {
    try {
      emit(ArticleCommentCreating(isOnline: _isConnected));

      final comment = await articleRepository.createComment(
        articleUrl: event.articleUrl,
        content: event.content,
        token: event.token,
      );

      emit(ArticleCommentCreated(comment, isOnline: _isConnected));
    } catch (e) {
      emit(ArticleActionError(e.toString(), isOnline: _isConnected));
    }
  }

  @override
  Future<void> close() async {
    await _connectivitySubscription.cancel();
    return super.close();
  }
}
