import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/article_bloc.dart';
import '../bloc/article_event.dart';
import '../bloc/article_state.dart';
import '../bloc/auth/auth_bloc.dart';
import '../bloc/auth/auth_event.dart';
import '../bloc/auth/auth_state.dart';
import '../widgets/article_card.dart';
import '../widgets/connectivity_indicator.dart';
import '../widgets/search_and_filter_bar.dart';
import '../widgets/loading_indicator.dart';
import '../widgets/error_widget.dart';
import '../../core/theme/app_colors.dart';

class HomePage extends StatefulWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with RouteAware {
  final ScrollController _scrollController = ScrollController();
  String _selectedCategory = 'All';

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    context.read<ArticleBloc>().add(const FetchArticlesEvent());
  }

  @override
  void didPush() {
    // Called when the route is pushed (navigated to)
    _refreshArticles();
  }

  @override
  void didPopNext() {
    // Called when the route is popped and the new top route is now visible
    _refreshArticles();
  }

  void _refreshArticles() {
    context.read<ArticleBloc>().add(const RefreshArticlesEvent());
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.position.pixels;

    if (currentScroll >= (maxScroll * 0.8)) {
      context.read<ArticleBloc>().add(
        LoadMoreArticlesEvent(
          category: _selectedCategory != 'All' ? _selectedCategory : null,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is LogoutSuccess) {
          Navigator.of(
            context,
          ).pushNamedAndRemoveUntil('/login', (route) => false);
        } else if (state is AuthError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: AppColors.error,
            ),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(
          elevation: 1,
          title: Text(
            'Berita Terkini',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 24,
              color: AppColors.black,
            ),
          ),
          backgroundColor: Colors.white,
          actions: [
            IconButton(
              icon: Icon(Icons.logout, color: AppColors.grey800),
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Logout'),
                    content: const Text('Are you sure you want to logout?'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Cancel'),
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.pop(context);
                          context.read<AuthBloc>().add(LogoutRequestedEvent());
                        },
                        child: const Text(
                          'Logout',
                          style: TextStyle(color: AppColors.error),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
        body: Column(
          children: [
            ConnectivityIndicator(),
            SearchAndFilterBar(
              realTimeSearch: true,
              debounceDelay: const Duration(milliseconds: 500),
              onSearchChanged: (keyword) {
                if (keyword.isEmpty) {
                  _refreshArticles();
                }
              },
              onCategoryChanged: (category) {
                setState(() => _selectedCategory = category);
              },
            ),
            Expanded(child: _buildContent()),
          ],
        ),
      ),
    );
  }

  Widget _buildContent() {
    return BlocBuilder<ArticleBloc, ArticleState>(
      builder: (context, state) {
        if (state is ArticleInitial) {
          return LoadingIndicator();
        } else if (state is ArticleLoading) {
          return LoadingIndicator();
        } else if (state is ArticleLoaded) {
          return _buildArticleList(context, state);
        } else if (state is ArticleLoadingMore) {
          return _buildArticleListWithMoreLoading(context, state);
        } else if (state is ArticleSearched) {
          return _buildSearchResults(context, state);
        } else if (state is ArticleError) {
          return ErrorMessageWidget(
            message: state.message,
            onRetry: () {
              context.read<ArticleBloc>().add(const RefreshArticlesEvent());
            },
          );
        }
        return SizedBox.shrink();
      },
    );
  }

  Widget _buildArticleList(BuildContext context, ArticleLoaded state) {
    final screenWidth = MediaQuery.of(context).size.width;

    // More granular responsive breakpoints
    int crossAxisCount;
    double childAspectRatio;

    if (screenWidth < 400) {
      // Small phones
      crossAxisCount = 1;
      childAspectRatio = 1.3;
    } else if (screenWidth < 600) {
      // Regular phones
      crossAxisCount = 1;
      childAspectRatio = 1.2;
    } else if (screenWidth < 900) {
      // Medium tablets
      crossAxisCount = 2;
      childAspectRatio = 1.1;
    } else if (screenWidth < 1200) {
      // Large tablets
      crossAxisCount = 2;
      childAspectRatio = 0.95;
    } else if (screenWidth < 1600) {
      // Desktop
      crossAxisCount = 3;
      childAspectRatio = 0.9;
    } else {
      // Large desktop
      crossAxisCount = 4;
      childAspectRatio = 0.85;
    }

    return RefreshIndicator(
      onRefresh: () async {
        context.read<ArticleBloc>().add(const RefreshArticlesEvent());
      },
      child: GridView.builder(
        controller: _scrollController,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: crossAxisCount,
          childAspectRatio: childAspectRatio,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
        ),
        padding: const EdgeInsets.all(12),
        itemCount: state.articles.length,
        itemBuilder: (context, index) {
          return ArticleCard(
            article: state.articles[index],
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Membuka: ${state.articles[index].title}'),
                  duration: Duration(seconds: 2),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildArticleListWithMoreLoading(
    BuildContext context,
    ArticleLoadingMore state,
  ) {
    final screenWidth = MediaQuery.of(context).size.width;

    // More granular responsive breakpoints
    int crossAxisCount;
    double childAspectRatio;

    if (screenWidth < 400) {
      // Small phones
      crossAxisCount = 1;
      childAspectRatio = 1.3;
    } else if (screenWidth < 600) {
      // Regular phones
      crossAxisCount = 1;
      childAspectRatio = 1.2;
    } else if (screenWidth < 900) {
      // Medium tablets
      crossAxisCount = 2;
      childAspectRatio = 1.1;
    } else if (screenWidth < 1200) {
      // Large tablets
      crossAxisCount = 2;
      childAspectRatio = 0.95;
    } else if (screenWidth < 1600) {
      // Desktop
      crossAxisCount = 3;
      childAspectRatio = 0.9;
    } else {
      // Large desktop
      crossAxisCount = 4;
      childAspectRatio = 0.85;
    }

    return RefreshIndicator(
      onRefresh: () async {
        context.read<ArticleBloc>().add(const RefreshArticlesEvent());
      },
      child: GridView.builder(
        controller: _scrollController,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: crossAxisCount,
          childAspectRatio: childAspectRatio,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
        ),
        padding: const EdgeInsets.all(12),
        itemCount: state.articles.length + 1, // +1 untuk loading indicator
        itemBuilder: (context, index) {
          if (index < state.articles.length) {
            return ArticleCard(
              article: state.articles[index],
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Membuka: ${state.articles[index].title}'),
                    duration: Duration(seconds: 2),
                  ),
                );
              },
            );
          } else {
            return Center(child: LoadingIndicator());
          }
        },
      ),
    );
  }

  Widget _buildSearchResults(BuildContext context, ArticleSearched state) {
    final screenWidth = MediaQuery.of(context).size.width;

    // More granular responsive breakpoints
    int crossAxisCount;
    double childAspectRatio;

    if (screenWidth < 400) {
      // Small phones
      crossAxisCount = 1;
      childAspectRatio = 1.3;
    } else if (screenWidth < 600) {
      // Regular phones
      crossAxisCount = 1;
      childAspectRatio = 1.2;
    } else if (screenWidth < 900) {
      // Medium tablets
      crossAxisCount = 2;
      childAspectRatio = 1.1;
    } else if (screenWidth < 1200) {
      // Large tablets
      crossAxisCount = 2;
      childAspectRatio = 0.95;
    } else if (screenWidth < 1600) {
      // Desktop
      crossAxisCount = 3;
      childAspectRatio = 0.9;
    } else {
      // Large desktop
      crossAxisCount = 4;
      childAspectRatio = 0.85;
    }

    return Column(
      children: [
        ActiveFiltersBadge(
          searchKeyword: state.searchKeyword,
          category: state.category,
          onClear: () {
            context.read<ArticleBloc>().add(const ClearSearchAndFilter());
          },
        ),
        Expanded(
          child: state.articles.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.search_off,
                        size: 64,
                        color: AppColors.grey400,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No articles found',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ],
                  ),
                )
              : GridView.builder(
                  controller: _scrollController,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: crossAxisCount,
                    childAspectRatio: childAspectRatio,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  padding: const EdgeInsets.all(12),
                  itemCount: state.articles.length,
                  itemBuilder: (context, index) {
                    return ArticleCard(
                      article: state.articles[index],
                      onTap: () {
                        Navigator.pushNamed(
                          context,
                          '/article-detail',
                          arguments: state.articles[index],
                        );
                      },
                    );
                  },
                ),
        ),
      ],
    );
  }
}
