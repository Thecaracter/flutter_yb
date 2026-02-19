import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/share_helper.dart';
import '../../core/storage/local_storage_service.dart';
import '../../data/models/article.dart';
import '../bloc/article_bloc.dart';
import '../bloc/article_event.dart';
import '../bloc/article_state.dart';

class ArticleDetailPage extends StatefulWidget {
  final Article article;

  const ArticleDetailPage({super.key, required this.article});

  @override
  State<ArticleDetailPage> createState() => _ArticleDetailPageState();
}

class _ArticleDetailPageState extends State<ArticleDetailPage> {
  late TextEditingController _commentController;
  bool _isLiked = false;
  bool _isBookmarked = false;
  int _likeCount = 0;
  late LocalStorageService _storageService;

  @override
  void initState() {
    super.initState();
    _commentController = TextEditingController();
    _initializeStorage();
    if (widget.article.url != null && widget.article.url!.isNotEmpty) {
      context.read<ArticleBloc>().add(
        GetArticleCommentsEvent(articleUrl: widget.article.url!),
      );
    }
  }

  Future<void> _initializeStorage() async {
    final prefs = await SharedPreferences.getInstance();
    _storageService = LocalStorageService(prefs: prefs);
    _checkIfBookmarked();
  }

  Future<void> _checkIfBookmarked() async {
    final bookmarks = _storageService.getBookmarks();
    final isBookmarked = bookmarks.any(
      (article) => article['url'] == widget.article.url,
    );
    setState(() {
      _isBookmarked = isBookmarked;
    });
  }

  Future<void> _toggleBookmark() async {
    final bookmarks = _storageService.getBookmarks();

    if (_isBookmarked) {
      bookmarks.removeWhere((article) => article['url'] == widget.article.url);
      await _storageService.saveBookmarks(bookmarks);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Removed from bookmarks'),
          duration: Duration(seconds: 2),
        ),
      );
    } else {
      bookmarks.add({
        'url': widget.article.url,
        'title': widget.article.title,
        'image': widget.article.image,
        'author': widget.article.author,
        'publishedDate': widget.article.publishedDate.toIso8601String(),
        'content': widget.article.content,
      });
      await _storageService.saveBookmarks(bookmarks);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Added to bookmarks'),
          duration: Duration(seconds: 2),
        ),
      );
    }

    setState(() {
      _isBookmarked = !_isBookmarked;
    });
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  void _toggleLike() {
    setState(() {
      _isLiked = !_isLiked;
      _likeCount = _isLiked ? _likeCount + 1 : _likeCount - 1;
    });

    context.read<ArticleBloc>().add(
      LikeArticleEvent(articleId: widget.article.id, token: 'demo_token'),
    );
  }

  void _showShareBottomSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Share Article',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildShareOption(
                    icon: Icons.send,
                    label: 'WhatsApp',
                    onTap: () async {
                      try {
                        await ShareHelper.shareToWhatsApp(
                          title: widget.article.title,
                          url: widget.article.url ?? '',
                        );
                        Navigator.pop(context);
                      } catch (e) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Error: ${e.toString()}')),
                        );
                      }
                    },
                  ),
                  _buildShareOption(
                    icon: Icons.language,
                    label: 'Telegram',
                    onTap: () async {
                      try {
                        await ShareHelper.shareToTelegram(
                          title: widget.article.title,
                          url: widget.article.url ?? '',
                        );
                        Navigator.pop(context);
                      } catch (e) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Error: ${e.toString()}')),
                        );
                      }
                    },
                  ),
                  _buildShareOption(
                    icon: Icons.link,
                    label: 'Copy Link',
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Link copied!')),
                      );
                      Navigator.pop(context);
                    },
                  ),
                ],
              ),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }

  Widget _buildShareOption({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: AppColors.primary, size: 28),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return DateFormat('d MMMM yyyy, HH:mm').format(date);
  }

  String _getTimeAgo(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays > 0) {
      return '${difference.inDays}d';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m';
    } else {
      return 'now';
    }
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;

    return BlocListener<ArticleBloc, ArticleState>(
      listener: (context, state) {
        if (state is ArticleLiked) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Article liked!'),
              duration: Duration(seconds: 2),
            ),
          );
        } else if (state is ArticleCommentCreated) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Comment posted!'),
              duration: Duration(seconds: 2),
            ),
          );
          if (widget.article.url != null && widget.article.url!.isNotEmpty) {
            context.read<ArticleBloc>().add(
              GetArticleCommentsEvent(articleUrl: widget.article.url!),
            );
          }
        } else if (state is ArticleActionError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: AppColors.error,
            ),
          );
        }
      },
      child: Scaffold(
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          elevation: 0,
          backgroundColor: Colors.transparent,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.share, color: Colors.white),
              onPressed: _showShareBottomSheet,
            ),
            IconButton(
              icon: const Icon(Icons.more_vert, color: Colors.white),
              onPressed: () {},
            ),
          ],
        ),
        body: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: double.infinity,
                      height: 250,
                      color: AppColors.grey300,
                      child: Stack(
                        children: [
                          Image.network(
                            widget.article.image,
                            fit: BoxFit.cover,
                            width: double.infinity,
                            height: 250,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                color: AppColors.grey300,
                                child: Icon(
                                  Icons.image_not_supported,
                                  color: AppColors.grey600,
                                  size: 80,
                                ),
                              );
                            },
                            loadingBuilder: (context, child, loadingProgress) {
                              if (loadingProgress == null) return child;
                              return Center(
                                child: CircularProgressIndicator(
                                  value:
                                      loadingProgress.expectedTotalBytes != null
                                      ? loadingProgress.cumulativeBytesLoaded /
                                            loadingProgress.expectedTotalBytes!
                                      : null,
                                ),
                              );
                            },
                          ),
                          Positioned(
                            right: 16,
                            bottom: 16,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.6),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.favorite,
                                    color: AppColors.error,
                                    size: 16,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    '$_likeCount',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.all(isMobile ? 16 : 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.error.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.circle,
                                      size: 8,
                                      color: AppColors.error,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      widget.article.category,
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.error,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                _getTimeAgo(widget.article.publishedDate),
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.grey600,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            widget.article.title,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 20,
                              color: AppColors.black,
                              height: 1.4,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            '${widget.article.author} • ${_formatDate(widget.article.publishedDate)}',
                            style: TextStyle(
                              fontSize: 13,
                              color: AppColors.grey600,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            widget.article.content,
                            style: TextStyle(
                              fontSize: 15,
                              color: AppColors.textPrimary,
                              height: 1.6,
                            ),
                          ),
                          const SizedBox(height: 24),
                          Row(
                            children: [
                              GestureDetector(
                                onTap: _toggleLike,
                                child: Row(
                                  children: [
                                    Icon(
                                      _isLiked
                                          ? Icons.favorite
                                          : Icons.favorite_border,
                                      color: _isLiked
                                          ? AppColors.error
                                          : AppColors.grey600,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      '$_likeCount',
                                      style: TextStyle(
                                        color: AppColors.grey600,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 24),
                              Icon(
                                Icons.mode_comment_outlined,
                                color: AppColors.grey600,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '1K',
                                style: TextStyle(
                                  color: AppColors.grey600,
                                  fontSize: 13,
                                ),
                              ),
                              const SizedBox(width: 24),
                              GestureDetector(
                                onTap: _toggleBookmark,
                                child: Icon(
                                  _isBookmarked
                                      ? Icons.bookmark
                                      : Icons.bookmark_border,
                                  color: _isBookmarked
                                      ? AppColors.primary
                                      : AppColors.grey600,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
                          Divider(color: AppColors.borderColor),
                          const SizedBox(height: 24),
                          Text(
                            'Comments',
                            style: TextStyle(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 16),
                          BlocBuilder<ArticleBloc, ArticleState>(
                            builder: (context, state) {
                              if (state is ArticleCommentsLoading) {
                                return const Center(
                                  child: CircularProgressIndicator(),
                                );
                              } else if (state is ArticleCommentsLoaded) {
                                if (state.comments.isEmpty) {
                                  return Center(
                                    child: Text(
                                      'No comments yet',
                                      style: TextStyle(
                                        color: AppColors.grey600,
                                      ),
                                    ),
                                  );
                                }
                                return Column(
                                  children: state.comments.map((comment) {
                                    return Padding(
                                      padding: const EdgeInsets.only(
                                        bottom: 16,
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              CircleAvatar(
                                                radius: 20,
                                                backgroundColor:
                                                    AppColors.primary,
                                                child: Text(
                                                  comment
                                                      .userName
                                                      .characters
                                                      .first
                                                      .toUpperCase(),
                                                  style: const TextStyle(
                                                    color: Colors.white,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      comment.userName,
                                                      style: TextStyle(
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        fontSize: 13,
                                                        color: AppColors.black,
                                                      ),
                                                    ),
                                                    Text(
                                                      _getTimeAgo(
                                                        comment.createdAt,
                                                      ),
                                                      style: TextStyle(
                                                        fontSize: 11,
                                                        color:
                                                            AppColors.grey500,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 8),
                                          Text(
                                            comment.content,
                                            style: TextStyle(
                                              fontSize: 13,
                                              color: AppColors.textPrimary,
                                              height: 1.5,
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  }).toList(),
                                );
                              }
                              return const SizedBox.shrink();
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: isMobile ? 12 : 16,
                vertical: 12,
              ),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: AppColors.borderColor)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(color: AppColors.borderColor),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: TextField(
                        controller: _commentController,
                        decoration: InputDecoration(
                          hintText: 'Write a comment...',
                          border: InputBorder.none,
                          hintStyle: TextStyle(color: AppColors.grey500),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      icon: const Icon(
                        Icons.send,
                        color: Colors.white,
                        size: 18,
                      ),
                      onPressed: () {
                        final content = _commentController.text.trim();
                        if (content.isNotEmpty &&
                            widget.article.url != null &&
                            widget.article.url!.isNotEmpty) {
                          context.read<ArticleBloc>().add(
                            CreateArticleCommentEvent(
                              articleUrl: widget.article.url!,
                              content: content,
                              token: 'demo_token',
                            ),
                          );
                          _commentController.clear();
                        }
                      },
                      padding: const EdgeInsets.all(10),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
