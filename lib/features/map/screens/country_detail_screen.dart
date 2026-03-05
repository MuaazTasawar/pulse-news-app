// lib/features/map/screens/country_detail_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_theme.dart';
import '../data/country_data.dart';
import '../data/country_stats.dart';
import '../../news/models/article_model.dart';
import '../../news/providers/news_provider.dart';
import '../../news/screens/article_webview_screen.dart';
import '../../watchlist/providers/watchlist_provider.dart';
import '../../ai_chat/services/gemini_service.dart';
import 'package:timeago/timeago.dart' as timeago;

class CountryDetailScreen extends StatefulWidget {
  final CountryInfo country;
  final List<Article> initialArticles;

  const CountryDetailScreen({
    super.key,
    required this.country,
    required this.initialArticles,
  });

  @override
  State<CountryDetailScreen> createState() => _CountryDetailScreenState();
}

class _CountryDetailScreenState extends State<CountryDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String? _aiSummary;
  bool _loadingAi = false;
  List<Article> _articles = [];
  bool _loadingArticles = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _articles = widget.initialArticles;
    if (_articles.isEmpty) _loadArticles();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final stats = CountryStats.get(widget.country.code);
    final watchlistProvider = context.watch<WatchlistProvider>();
    final isWatching =
        watchlistProvider.isWatching(widget.country.code);

    return Scaffold(
      body: NestedScrollView(
        headerSliverBuilder: (context, _) => [
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            backgroundColor:
                isDark ? AppColors.darkBg : AppColors.lightBg,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      AppColors.cyan.withOpacity(0.15),
                      isDark
                          ? AppColors.darkBg
                          : AppColors.lightBg,
                    ],
                  ),
                ),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 40),
                      Text(widget.country.flag,
                          style: const TextStyle(fontSize: 64)),
                      const SizedBox(height: 8),
                      Text(
                        widget.country.name,
                        style: Theme.of(context)
                            .textTheme
                            .displaySmall
                            ?.copyWith(fontSize: 24),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            actions: [
              IconButton(
                icon: Icon(
                  isWatching
                      ? Icons.visibility
                      : Icons.visibility_outlined,
                  color: isWatching ? AppColors.cyan : null,
                ),
                tooltip: isWatching
                    ? 'Remove from watchlist'
                    : 'Add to watchlist',
                onPressed: () =>
                    watchlistProvider.toggle(widget.country),
              ),
            ],
            bottom: TabBar(
              controller: _tabController,
              indicatorColor: AppColors.cyan,
              indicatorWeight: 2,
              labelStyle: GoogleFonts.spaceMono(
                  fontSize: 11, fontWeight: FontWeight.bold),
              tabs: const [
                Tab(text: 'NEWS'),
                Tab(text: 'STATS'),
                Tab(text: 'AI BRIEF'),
              ],
            ),
          ),
        ],
        body: TabBarView(
          controller: _tabController,
          children: [
            _buildNewsTab(context, isDark),
            _buildStatsTab(context, stats, isDark),
            _buildAiBriefTab(context, isDark),
          ],
        ),
      ),
    );
  }

  // ── NEWS TAB ────────────────────────────────────────────────────────────────
  Widget _buildNewsTab(BuildContext context, bool isDark) {
    if (_loadingArticles) {
      return const Center(
          child: CircularProgressIndicator(color: AppColors.cyan));
    }
    if (_articles.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.newspaper_outlined,
                size: 48, color: AppColors.darkTextMuted),
            const SizedBox(height: 12),
            Text('No news found for ${widget.country.name}',
                style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 12),
            TextButton.icon(
              icon: const Icon(Icons.refresh, color: AppColors.cyan),
              label: const Text('Retry',
                  style: TextStyle(color: AppColors.cyan)),
              onPressed: _loadArticles,
            ),
          ],
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: _articles.length,
      itemBuilder: (context, i) {
        final a = _articles[i];
        return GestureDetector(
          onTap: () => Navigator.push(context,
              MaterialPageRoute(
                  builder: (_) => ArticleWebviewScreen(article: a))),
          child: Container(
            margin: const EdgeInsets.symmetric(
                horizontal: 16, vertical: 5),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkCard : AppColors.lightCard,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                  color: isDark
                      ? AppColors.darkBorder
                      : AppColors.lightBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(a.sourceName.toUpperCase(),
                        style: GoogleFonts.spaceMono(
                            color: AppColors.cyan,
                            fontSize: 9,
                            fontWeight: FontWeight.bold)),
                    const Spacer(),
                    Text(timeago.format(a.publishedAt),
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(fontSize: 11)),
                  ],
                ),
                const SizedBox(height: 6),
                Text(a.title,
                    style: Theme.of(context).textTheme.titleMedium,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
        );
      },
    );
  }

  // ── STATS TAB ───────────────────────────────────────────────────────────────
  Widget _buildStatsTab(
      BuildContext context, CountryStat? stats, bool isDark) {
    if (stats == null) {
      return Center(
          child: Text('No statistics available for ${widget.country.name}',
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center));
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _statGrid(context, isDark, [
            _StatItem('🌍 Region', stats.region),
            _StatItem('👥 Population', stats.population),
            _StatItem('💰 GDP', stats.gdp),
            _StatItem('📊 GDP/Capita', stats.gdpPerCapita),
            _StatItem('🗣️ Language', stats.language),
            _StatItem('💵 Currency', stats.currency),
            _StatItem('🏛️ Government', stats.government),
            _StatItem('🌐 UN Member', stats.unMember ? 'Yes' : 'No'),
          ]),
          const SizedBox(height: 20),
          _sectionHeader(context, '🔑 KEY FACTS', isDark),
          const SizedBox(height: 8),
          ...stats.keyFacts.map((fact) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('• ',
                        style: TextStyle(color: AppColors.cyan)),
                    Expanded(
                        child: Text(fact,
                            style: Theme.of(context).textTheme.bodyMedium)),
                  ],
                ),
              )),
          const SizedBox(height: 20),
          if (stats.geopoliticalRisk != null) ...[
            _sectionHeader(
                context, '⚠️ GEOPOLITICAL RISK', isDark),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: _riskColor(stats.geopoliticalRisk!)
                    .withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                    color: _riskColor(stats.geopoliticalRisk!)
                        .withOpacity(0.4)),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: _riskColor(stats.geopoliticalRisk!),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      stats.geopoliticalRisk!.toUpperCase(),
                      style: GoogleFonts.spaceMono(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      stats.riskDescription ?? '',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ── AI BRIEF TAB ─────────────────────────────────────────────────────────
  Widget _buildAiBriefTab(BuildContext context, bool isDark) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_aiSummary == null && !_loadingAi)
            Center(
              child: Column(
                children: [
                  const SizedBox(height: 40),
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: AppColors.cyanGlow,
                      shape: BoxShape.circle,
                      border:
                          Border.all(color: AppColors.cyan.withOpacity(0.4)),
                    ),
                    child: const Icon(Icons.auto_awesome_rounded,
                        color: AppColors.cyan, size: 30),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Generate AI Brief',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Get a Gemini-powered geopolitical summary\nfor ${widget.country.name} based on current news.',
                    style: Theme.of(context).textTheme.bodySmall,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.cyan,
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 24, vertical: 12),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8)),
                    ),
                    icon: const Icon(Icons.bolt_rounded),
                    label: Text('Generate Brief',
                        style: GoogleFonts.spaceMono(
                            fontWeight: FontWeight.bold)),
                    onPressed: _generateAiBrief,
                  ),
                ],
              ),
            )
          else if (_loadingAi)
            const Center(
              child: Column(
                children: [
                  SizedBox(height: 60),
                  CircularProgressIndicator(color: AppColors.cyan),
                  SizedBox(height: 16),
                  Text('Analyzing current events...'),
                ],
              ),
            )
          else ...[
            Row(
              children: [
                const Icon(Icons.auto_awesome_rounded,
                    color: AppColors.cyan, size: 16),
                const SizedBox(width: 6),
                Text(
                  'AI GEOPOLITICAL BRIEF',
                  style: GoogleFonts.spaceMono(
                      color: AppColors.cyan,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.5),
                ),
                const Spacer(),
                TextButton(
                  onPressed: _generateAiBrief,
                  child: Text('Refresh',
                      style: TextStyle(
                          color: isDark
                              ? AppColors.darkTextSub
                              : AppColors.lightTextSub,
                          fontSize: 12)),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkCard : AppColors.lightCard,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                    color: AppColors.cyan.withOpacity(0.2)),
              ),
              child: Text(
                _aiSummary!,
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(height: 1.7),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _statGrid(BuildContext context, bool isDark,
      List<_StatItem> items) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 2.2,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
      ),
      itemCount: items.length,
      itemBuilder: (context, i) {
        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkCard : AppColors.lightCard,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
                color: isDark
                    ? AppColors.darkBorder
                    : AppColors.lightBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(items[i].label,
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(fontSize: 10)),
              const SizedBox(height: 4),
              Text(items[i].value,
                  style: Theme.of(context)
                      .textTheme
                      .titleSmall
                      ?.copyWith(
                          color: isDark
                              ? AppColors.darkText
                              : AppColors.lightText),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis),
            ],
          ),
        );
      },
    );
  }

  Widget _sectionHeader(BuildContext context, String title, bool isDark) {
    return Text(
      title,
      style: GoogleFonts.spaceMono(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.5,
          color: isDark ? AppColors.darkTextSub : AppColors.lightTextSub),
    );
  }

  Color _riskColor(String risk) {
    switch (risk.toLowerCase()) {
      case 'critical':
        return AppColors.red;
      case 'high':
        return AppColors.orange;
      case 'medium':
        return AppColors.yellow;
      case 'low':
        return AppColors.green;
      default:
        return AppColors.cyan;
    }
  }

  Future<void> _loadArticles() async {
    setState(() => _loadingArticles = true);
    try {
      final articles = await context
          .read<NewsProvider>()
          .getCountryNews(widget.country.name, widget.country.code);
      setState(() => _articles = articles);
    } finally {
      setState(() => _loadingArticles = false);
    }
  }

  Future<void> _generateAiBrief() async {
    setState(() {
      _loadingAi = true;
      _aiSummary = null;
    });
    _tabController.animateTo(2);

    final prompt =
        'Provide a concise, factual geopolitical intelligence brief for ${widget.country.name}. '
        'Include: current political situation, key ongoing conflicts or tensions, '
        'economic outlook, regional relationships, and any notable recent developments. '
        'Keep it under 400 words. Be objective and analytical.';

    final summary = await GeminiService()
        .askWithContext(prompt, _articles);
    setState(() {
      _aiSummary = summary;
      _loadingAi = false;
    });
  }
}

class _StatItem {
  final String label;
  final String value;
  _StatItem(this.label, this.value);
}
