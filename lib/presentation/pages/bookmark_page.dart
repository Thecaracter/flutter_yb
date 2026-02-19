import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/theme/app_colors.dart';
import '../../core/storage/local_storage_service.dart';
import '../../core/utils/page_transitions.dart';
import '../../data/models/article.dart';
import 'article_detail_page.dart';

class BookmarkPage extends StatefulWidget {
  const BookmarkPage({super.key});

  @override
  State<BookmarkPage> createState() => _BookmarkPageState();
}

class _BookmarkPageState extends State<BookmarkPage> {
  late LocalStorageService _storageService;
  List<Article> _bookmarkedArticles = [];
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _loadBookmarks();
  }

  Future<void> _loadBookmarks() async {
    final prefs = await SharedPreferences.getInstance();
    _storageService = LocalStorageService(prefs: prefs);
    setState(() {
      _isInitialized = true;
    });
    _refreshBookmarks();
  }

  void _refreshBookmarks() {
    if (!_isInitialized) return;

    final bookmarksData = _storageService.getBookmarks();
    final articles = bookmarksData.map((bookmarkData) {
      return Article(
        id: bookmarkData['url']?.hashCode ?? 0,
        title: bookmarkData['title'] ?? 'No title',
        description: bookmarkData['content'] ?? '',
        content: bookmarkData['content'] ?? '',
        author: bookmarkData['author'] ?? 'Unknown',
        image: bookmarkData['image'] ?? '',
        source: 'Bookmark',
        url: bookmarkData['url'],
        category: 'Bookmarked',
        publishedDate:
            DateTime.tryParse(bookmarkData['publishedDate'] ?? '') ??
            DateTime.now(),
      );
    }).toList();

    setState(() {
      _bookmarkedArticles = articles;
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_isInitialized) {
      _refreshBookmarks();
    }
  }

  void _removeBookmark(Article article) async {
    final bookmarks = _storageService.getBookmarks();
    bookmarks.removeWhere((b) => b['url'] == article.url);
    await _storageService.saveBookmarks(bookmarks);
    _refreshBookmarks();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Removed from bookmarks'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        title: Text(
          'Bookmark',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 24,
            color: AppColors.black,
          ),
        ),
      ),
      body: _bookmarkedArticles.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.bookmark_outline,
                    size: 64,
                    color: AppColors.grey300,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No bookmarks yet',
                    style: TextStyle(fontSize: 16, color: AppColors.grey600),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Save articles to read later',
                    style: TextStyle(fontSize: 13, color: AppColors.grey500),
                  ),
                ],
              ),
            )
          : ListView.builder(
              itemCount: _bookmarkedArticles.length,
              itemBuilder: (context, index) {
                final article = _bookmarkedArticles[index];
                return Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  child: Card(
                    elevation: 1,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: InkWell(
                      onTap: () {
                        Navigator.push(
                          context,
                          PageTransitions.slideFromRight(
                            ArticleDetailPage(article: article),
                          ),
                        );
                      },
                      borderRadius: BorderRadius.circular(12),
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: const BorderRadius.horizontal(
                              left: Radius.circular(12),
                            ),
                            child: Container(
                              width: 100,
                              height: 100,
                              color: AppColors.grey300,
                              child: article.image.isNotEmpty
                                  ? Image.network(
                                      article.image,
                                      fit: BoxFit.cover,
                                      errorBuilder:
                                          (context, error, stackTrace) {
                                            return Icon(
                                              Icons.image_not_supported,
                                              color: AppColors.grey600,
                                            );
                                          },
                                    )
                                  : Icon(
                                      Icons.image_not_supported,
                                      color: AppColors.grey600,
                                    ),
                            ),
                          ),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    article.title,
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13,
                                      color: AppColors.textPrimary,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    article.category,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: AppColors.grey600,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.circle,
                                        size: 6,
                                        color: AppColors.primary,
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        article.author,
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: AppColors.grey600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(right: 12),
                            child: GestureDetector(
                              onTap: () => _removeBookmark(article),
                              child: Icon(
                                Icons.bookmark,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
