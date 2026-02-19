import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/article_bloc.dart';
import '../bloc/article_event.dart';
import '../../core/theme/app_colors.dart';
import 'dart:async';

const List<String> defaultCategories = [
  'Technology',
  'Business',
  'Finance',
  'Sport',
  'Health',
  'Entertainment',
];

class SearchAndFilterBar extends StatefulWidget {
  final String? selectedCategory;
  final void Function(String category)? onCategoryChanged;
  final void Function(String keyword)? onSearchChanged;
  final bool realTimeSearch;
  final Duration debounceDelay;

  const SearchAndFilterBar({
    Key? key,
    this.selectedCategory,
    this.onCategoryChanged,
    this.onSearchChanged,
    this.realTimeSearch = true,
    this.debounceDelay = const Duration(milliseconds: 500),
  }) : super(key: key);

  @override
  State<SearchAndFilterBar> createState() => _SearchAndFilterBarState();
}

class _SearchAndFilterBarState extends State<SearchAndFilterBar> {
  late TextEditingController _searchController;
  late String _selectedCategory;
  bool _showFilters = false;
  Timer? _debounceTimer;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    _selectedCategory = widget.selectedCategory ?? '';
  }

  @override
  void dispose() {
    _searchController.dispose();
    _debounceTimer?.cancel();
    super.dispose();
  }

  void _handleSearch(String keyword) {
    if (keyword.isEmpty) {
      context.read<ArticleBloc>().add(const ClearSearchAndFilter());
    } else {
      context.read<ArticleBloc>().add(
        SearchArticlesEvent(
          keyword,
          category: _selectedCategory.isEmpty ? null : _selectedCategory,
        ),
      );
    }
    widget.onSearchChanged?.call(keyword);
  }

  void _handleCategoryFilter(String category) {
    setState(() {
      _selectedCategory = _selectedCategory == category ? '' : category;
    });

    if (_selectedCategory.isEmpty) {
      if (_searchController.text.isEmpty) {
        context.read<ArticleBloc>().add(const ClearSearchAndFilter());
      } else {
        _handleSearch(_searchController.text);
      }
    } else {
      if (_searchController.text.isEmpty) {
        context.read<ArticleBloc>().add(FilterByCategory(_selectedCategory));
      } else {
        _handleSearch(_searchController.text);
      }
    }

    widget.onCategoryChanged?.call(_selectedCategory);
  }

  void _clearAllFilters() {
    setState(() {
      _searchController.clear();
      _selectedCategory = '';
      _showFilters = false;
    });
    context.read<ArticleBloc>().add(const ClearSearchAndFilter());
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search news...',
                    prefixIcon: Icon(Icons.search, color: AppColors.grey600),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: Icon(Icons.clear, color: AppColors.grey600),
                            onPressed: () {
                              setState(() => _searchController.clear());
                              _handleSearch('');
                            },
                          )
                        : null,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: AppColors.grey300),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: AppColors.primary),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                  ),
                  onChanged: (value) {
                    setState(() {});
                    if (widget.realTimeSearch) {
                      _debounceTimer?.cancel();
                      _debounceTimer = Timer(widget.debounceDelay, () {
                        _handleSearch(value);
                      });
                    }
                  },
                  onSubmitted: (value) {
                    if (!widget.realTimeSearch) {
                      _handleSearch(value);
                    }
                  },
                ),
              ),
              const SizedBox(width: 12),
              Container(
                decoration: BoxDecoration(
                  color: _showFilters ? AppColors.primary : AppColors.grey100,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: IconButton(
                  icon: Icon(
                    Icons.filter_list,
                    color: _showFilters ? Colors.white : AppColors.grey600,
                  ),
                  onPressed: () {
                    setState(() => _showFilters = !_showFilters);
                  },
                ),
              ),
            ],
          ),
        ),
        if (_showFilters) ...[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Categories',
                  style: Theme.of(
                    context,
                  ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: defaultCategories.map((category) {
                    final isSelected = _selectedCategory == category;
                    return FilterChip(
                      label: Text(category),
                      selected: isSelected,
                      onSelected: (_) => _handleCategoryFilter(category),
                      backgroundColor: AppColors.grey100,
                      selectedColor: AppColors.primary.withValues(alpha: 0.2),
                      labelStyle: TextStyle(
                        color: isSelected
                            ? AppColors.primary
                            : AppColors.textPrimary,
                        fontWeight: isSelected
                            ? FontWeight.w600
                            : FontWeight.w500,
                      ),
                      side: BorderSide(
                        color: isSelected
                            ? AppColors.primary
                            : AppColors.grey300,
                        width: isSelected ? 2 : 1,
                      ),
                    );
                  }).toList(),
                ),
                if (_selectedCategory.isNotEmpty ||
                    _searchController.text.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _clearAllFilters,
                      icon: const Icon(Icons.clear),
                      label: const Text('Clear Filters'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.error.withValues(alpha: 0.1),
                        foregroundColor: AppColors.error,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class ActiveFiltersBadge extends StatelessWidget {
  final String? searchKeyword;
  final String? category;
  final VoidCallback onClear;

  const ActiveFiltersBadge({
    Key? key,
    this.searchKeyword,
    this.category,
    required this.onClear,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (searchKeyword == null && category == null) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Active Filters',
            style: Theme.of(
              context,
            ).textTheme.labelSmall?.copyWith(color: AppColors.grey600),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (searchKeyword != null && searchKeyword!.isNotEmpty)
                Chip(
                  label: Text('Search: "$searchKeyword"'),
                  onDeleted: onClear,
                  backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                  labelStyle: TextStyle(color: AppColors.primary),
                  deleteIcon: Icon(
                    Icons.close,
                    color: AppColors.primary,
                    size: 18,
                  ),
                ),
              if (category != null && category!.isNotEmpty)
                Chip(
                  label: Text(category!),
                  onDeleted: onClear,
                  backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                  labelStyle: TextStyle(color: AppColors.primary),
                  deleteIcon: Icon(
                    Icons.close,
                    color: AppColors.primary,
                    size: 18,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
