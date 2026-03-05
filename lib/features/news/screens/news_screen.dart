// lib/features/news/screens/news_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/providers/theme_provider.dart';
import '../providers/news_provider.dart';
import '../../../shared/widgets/article_card.dart';
import '../../../shared/widgets/ai_summary_banner.dart';
import '../../settings/screens/settings_screen.dart';

class NewsScreen extends StatefulWidget {
  const NewsScreen({super.key});

  @override
  State<NewsScreen> createState() => _NewsScreenState();
}

class _NewsScreenState extends State<NewsScreen>
    with AutomaticKeepAliveClientMixin {
  final ScrollController _scrollController = ScrollController();

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<NewsProvider>().loadHomeNews();
      context.read<NewsProvider>().selectCategory('general');
    });
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final themeProvider = context.watch<ThemeProvider>();

    return Scaffold(
      body: NestedScrollView(
        controller: _scrollController,
        headerSliverBuilder: (context, innerScrolled) => [
          SliverAppBar(
            floating: true,
            snap: true,
            backgroundColor:
            isDark ? AppColors.darkBg : AppColors.lightBg,
            title: Row(
              children: [
                Text(
                  AppConstants.appName,
                  style: GoogleFonts.spaceMono(
                    color: AppColors.cyan,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 4,
                  ),
                ),
                const SizedBox(width: 4),
                Container(
                  width: 6,
                  height: 6,
                  decoration: const BoxDecoration(
                    color: AppColors.cyan,
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ),
            actions: [
              IconButton(
                icon: Icon(
                  themeProvider.isDark
                      ? Icons.light_mode_rounded
                      : Icons.dark_mode_rounded,
                ),
                onPressed: () => themeProvider.toggleTheme(),
              ),
              IconButton(
                icon: const Icon(Icons.settings_outlined),
                onPressed: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const SettingsScreen())),
              ),
              IconButton(
                icon: const Icon(Icons.search_rounded),
                onPressed: () => _showSearch(context),
              ),
            ],
          ),
        ],
        body: RefreshIndicator(
          color: AppColors.cyan,
          onRefresh: () => context.read<NewsProvider>().loadHomeNews(),
          child: CustomScrollView(
            slivers: [
              // Live ticker strip
              SliverToBoxAdapter(child: _buildTickerStrip(context, isDark)),

              // Breaking News Section
              SliverToBoxAdapter(
                child: _buildSectionHeader(context, '🔴 BREAKING NEWS', isDark),
              ),
              _buildBreakingNews(context),

              // Category Tabs
              SliverToBoxAdapter(
                child: _buildCategoryTabs(context, isDark),
              ),

              // AI Category Summary Banner
              SliverToBoxAdapter(
                child: Consumer<NewsProvider>(
                  builder: (context, provider, _) {
                    final articles = provider.currentCategoryNews.isNotEmpty
                        ? provider.currentCategoryNews
                        : provider.topStories;
                    return AiSummaryBanner(
                      category: provider.selectedCategory,
                      articles: articles,
                    );
                  },
                ),
              ),

              // Top Stories
              SliverToBoxAdapter(
                child: _buildSectionHeader(context, '📰 TOP STORIES', isDark),
              ),
              _buildTopStories(context),

              const SliverToBoxAdapter(child: SizedBox(height: 20)),
              // Extra bottom padding so last article clears the bottom nav bar
              SliverToBoxAdapter(
                child: SizedBox(
                  height: MediaQuery.of(context).padding.bottom + 80,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTickerStrip(BuildContext context, bool isDark) {
    return Container(
      height: 36,
      color: AppColors.cyan.withOpacity(0.08),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            color: AppColors.cyan,
            child: Text(
              'LIVE',
              style: GoogleFonts.spaceMono(
                color: Colors.black,
                fontSize: 10,
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
              ),
            ),
          ),
          Expanded(
            child: Consumer<NewsProvider>(
              builder: (context, provider, _) {
                if (provider.breakingNews.isEmpty) {
                  return const Center(child: SizedBox());
                }
                return ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: provider.breakingNews.length,
                  itemBuilder: (context, i) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      child: Text(
                        '${provider.breakingNews[i].title}   •',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: isDark
                              ? AppColors.darkTextSub
                              : AppColors.lightTextSub,
                          fontSize: 10,
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title, bool isDark) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
      child: Row(
        children: [
          Text(
            title,
            style: GoogleFonts.spaceMono(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.5,
              color: isDark ? AppColors.darkTextSub : AppColors.lightTextSub,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Divider(
              color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBreakingNews(BuildContext context) {
    return Consumer<NewsProvider>(
      builder: (context, provider, _) {
        if (provider.isLoading) {
          return SliverToBoxAdapter(child: _buildShimmerList(3));
        }

        if (provider.breakingNews.isEmpty) {
          return const SliverToBoxAdapter(child: SizedBox());
        }

        return SliverToBoxAdapter(
          child: SizedBox(
            height: 290,
            child: PageView.builder(
              controller: PageController(viewportFraction: 0.9),
              itemCount: provider.breakingNews.length,
              itemBuilder: (context, i) {
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: ArticleCard(
                    article: provider.breakingNews[i],
                    isHero: true,
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }

  Widget _buildCategoryTabs(BuildContext context, bool isDark) {
    return Consumer<NewsProvider>(
      builder: (context, provider, _) {
        return SizedBox(
          height: 48,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            itemCount: AppConstants.newsCategories.length,
            itemBuilder: (context, i) {
              final cat = AppConstants.newsCategories[i];
              final isSelected = provider.selectedCategory == cat;
              return GestureDetector(
                onTap: () => provider.selectCategory(cat),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.only(right: 8),
                  padding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.cyan
                        : (isDark ? AppColors.darkCard : AppColors.lightCard),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isSelected
                          ? AppColors.cyan
                          : (isDark
                          ? AppColors.darkBorder
                          : AppColors.lightBorder),
                    ),
                  ),
                  child: Text(
                    cat[0].toUpperCase() + cat.substring(1),
                    style: GoogleFonts.spaceMono(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: isSelected
                          ? Colors.black
                          : (isDark
                          ? AppColors.darkTextSub
                          : AppColors.lightTextSub),
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildTopStories(BuildContext context) {
    return Consumer<NewsProvider>(
      builder: (context, provider, _) {
        if (provider.isLoading || provider.isLoadingCategory) {
          return SliverToBoxAdapter(child: _buildShimmerList(5));
        }

        final articles = provider.currentCategoryNews.isNotEmpty
            ? provider.currentCategoryNews
            : provider.topStories;

        if (articles.isEmpty) {
          return SliverToBoxAdapter(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(40),
                child: Text('No articles found',
                    style: Theme.of(context).textTheme.bodyMedium),
              ),
            ),
          );
        }

        return SliverList(
          delegate: SliverChildBuilderDelegate(
                (context, i) => ArticleCard(article: articles[i]),
            childCount: articles.length,
          ),
        );
      },
    );
  }

  Widget _buildShimmerList(int count) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Shimmer.fromColors(
      baseColor: isDark ? AppColors.darkCard : const Color(0xFFE0E0E0),
      highlightColor: isDark ? AppColors.darkBorder : const Color(0xFFF5F5F5),
      child: Column(
        children: List.generate(
          count,
              (i) => Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            height: 100,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ),
    );
  }

  void _showSearch(BuildContext context) {
    showSearch(context: context, delegate: _NewsSearchDelegate(context));
  }
}

class _NewsSearchDelegate extends SearchDelegate<String> {
  final BuildContext parentContext;
  _NewsSearchDelegate(this.parentContext);

  @override
  ThemeData appBarTheme(BuildContext context) {
    return Theme.of(context);
  }

  @override
  List<Widget> buildActions(BuildContext context) => [
    IconButton(
      icon: const Icon(Icons.clear),
      onPressed: () => query = '',
    )
  ];

  @override
  Widget buildLeading(BuildContext context) => IconButton(
    icon: const Icon(Icons.arrow_back),
    onPressed: () => close(context, ''),
  );

  @override
  Widget buildResults(BuildContext context) {
    return FutureBuilder(
      future: context.read<NewsProvider>().searchNews(query),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
              child: CircularProgressIndicator(color: AppColors.cyan));
        }
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(child: Text('No results found'));
        }
        return ListView(
          children: snapshot.data!
              .map((a) => ArticleCard(article: a))
              .toList(),
        );
      },
    );
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    final suggestions = [
      'Geopolitics',
      'Ukraine',
      'Middle East',
      'US Economy',
      'AI Technology',
      'Climate Change',
    ];
    return ListView(
      children: suggestions
          .where((s) => s.toLowerCase().contains(query.toLowerCase()))
          .map((s) => ListTile(
        leading: const Icon(Icons.search, color: AppColors.cyan),
        title: Text(s),
        onTap: () {
          query = s;
          showResults(context);
        },
      ))
          .toList(),
    );
  }
}