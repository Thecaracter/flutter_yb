import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

class ExploreAndTrendingPage extends StatefulWidget {
  const ExploreAndTrendingPage({super.key});

  @override
  State<ExploreAndTrendingPage> createState() => _ExploreAndTrendingPageState();
}

class _ExploreAndTrendingPageState extends State<ExploreAndTrendingPage> {
  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          elevation: 1,
          backgroundColor: Colors.white,
          title: Text(
            'Explore',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 24,
              color: AppColors.black,
            ),
          ),
          bottom: TabBar(
            labelColor: AppColors.primary,
            unselectedLabelColor: AppColors.grey600,
            indicatorColor: AppColors.primary,
            tabs: const [
              Tab(text: 'Latest'),
              Tab(text: 'Trending'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            ListView.builder(
              itemCount: 10,
              itemBuilder: (context, index) {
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
                            child: Icon(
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
                                  'Ukraine\'s President Zelens... to BBC',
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
                                  'Europe',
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
                                      color: AppColors.error,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      'BBC News',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: AppColors.grey600,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      '4h ago',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: AppColors.grey500,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            ListView.builder(
              itemCount: 8,
              itemBuilder: (context, index) {
                return Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          width: double.infinity,
                          height: isMobile ? 200 : 250,
                          color: AppColors.grey300,
                          child: Icon(
                            Icons.image_not_supported,
                            color: AppColors.grey600,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Russian warship: Moskva sinks in Black Sea',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                          color: AppColors.black,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(Icons.circle, size: 6, color: AppColors.error),
                          const SizedBox(width: 6),
                          Text(
                            'Ukraine',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.grey600,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Icon(Icons.circle, size: 6, color: AppColors.error),
                          const SizedBox(width: 6),
                          Text(
                            'BBC News',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.grey600,
                            ),
                          ),
                          const SizedBox(width: 12),
                          if (index == 0) ...[
                            Icon(
                              Icons.circle,
                              size: 6,
                              color: AppColors.grey500,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              '4h ago',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.grey500,
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
