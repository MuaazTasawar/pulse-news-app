// lib/features/markets/screens/markets_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../core/theme/app_theme.dart';
import '../providers/markets_provider.dart';
import '../models/market_model.dart';
import 'alerts_screen.dart';

class MarketsScreen extends StatefulWidget {
  const MarketsScreen({super.key});

  @override
  State<MarketsScreen> createState() => _MarketsScreenState();
}

class _MarketsScreenState extends State<MarketsScreen>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<MarketsProvider>().loadMarkets();
    });
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textTheme = Theme.of(context).textTheme;
    final provider = context.watch<MarketsProvider>();

    return Scaffold(
      body: RefreshIndicator(
        color: AppColors.cyan,
        onRefresh: () => context.read<MarketsProvider>().refreshMarkets(),
        child: CustomScrollView(
          slivers: [
            // ── App Bar ─────────────────────────────────────────────────────
            SliverAppBar(
              floating: true,
              snap: true,
              backgroundColor:
              isDark ? AppColors.darkBg : AppColors.lightBg,
              title: Text(
                'MARKETS',
                style: GoogleFonts.spaceMono(
                  color: AppColors.cyan,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 4,
                ),
              ),
              actions: [
                IconButton(
                  icon: const Icon(Icons.add_alarm_rounded),
                  color: AppColors.cyan,
                  tooltip: 'Price Alerts',
                  onPressed: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const AlertsScreen())),
                ),
                IconButton(
                  icon: const Icon(Icons.refresh_rounded),
                  onPressed: () =>
                      context.read<MarketsProvider>().refreshMarkets(),
                ),
              ],
            ),

            // ── Summary Bar ─────────────────────────────────────────────────
            SliverToBoxAdapter(
              child: _buildSummaryBar(context, provider, isDark),
            ),

            // ── Filter Chips ────────────────────────────────────────────────
            SliverToBoxAdapter(
              child: _buildFilterChips(context, provider, isDark),
            ),

            // ── Market List ─────────────────────────────────────────────────
            if (provider.isLoading)
              SliverFillRemaining(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const CircularProgressIndicator(
                          color: AppColors.cyan),
                      const SizedBox(height: 16),
                      Text('Loading market data...',
                          style: textTheme.bodyMedium),
                    ],
                  ),
                ),
              )
            else
              SliverList(
                delegate: SliverChildBuilderDelegate(
                      (context, i) =>
                      _buildMarketCard(context, provider.quotes[i], isDark),
                  childCount: provider.quotes.length,
                ),
              ),

            const SliverToBoxAdapter(child: SizedBox(height: 20)),
            SliverToBoxAdapter(
              child: SizedBox(
                height: MediaQuery.of(context).padding.bottom + 80,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryBar(
      BuildContext context, MarketsProvider provider, bool isDark) {
    if (provider.allQuotes.isEmpty) return const SizedBox();

    final gainers =
        provider.allQuotes.where((q) => q.isPositive).length;
    final losers = provider.allQuotes.length - gainers;

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.lightCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
            color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _summaryItem('GAINERS', gainers.toString(), AppColors.green),
          Container(width: 1, height: 30,
              color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
          _summaryItem('LOSERS', losers.toString(), AppColors.red),
          Container(width: 1, height: 30,
              color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
          _summaryItem('TRACKED', provider.allQuotes.length.toString(),
              AppColors.cyan),
        ],
      ),
    );
  }

  Widget _summaryItem(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: GoogleFonts.spaceMono(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: GoogleFonts.spaceMono(
            fontSize: 9,
            letterSpacing: 1.5,
            color: AppColors.darkTextSub,
          ),
        ),
      ],
    );
  }

  Widget _buildFilterChips(
      BuildContext context, MarketsProvider provider, bool isDark) {
    final filters = ['all', 'stock', 'commodity', 'crypto'];
    final labels = {'all': 'All', 'stock': '📈 Stocks', 'commodity': '🏅 Commodities', 'crypto': '₿ Crypto'};

    return SizedBox(
      height: 48,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        children: filters.map((f) {
          final isSelected = provider.filter == f;
          return GestureDetector(
            onTap: () => provider.setFilter(f),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.cyan
                    : (isDark ? AppColors.darkCard : AppColors.lightCard),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isSelected
                      ? AppColors.cyan
                      : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
                ),
              ),
              child: Text(
                labels[f]!,
                style: GoogleFonts.spaceMono(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: isSelected
                      ? Colors.black
                      : (isDark ? AppColors.darkTextSub : AppColors.lightTextSub),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildMarketCard(
      BuildContext context, MarketQuote quote, bool isDark) {
    final textTheme = Theme.of(context).textTheme;
    final isPos = quote.isPositive;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.lightCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            // Icon + Symbol
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: _typeColor(quote.type).withOpacity(0.12),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                    color: _typeColor(quote.type).withOpacity(0.3)),
              ),
              child: Center(
                child: Text(
                  _typeIcon(quote.type),
                  style: const TextStyle(fontSize: 20),
                ),
              ),
            ),
            const SizedBox(width: 12),
            // Name + Symbol
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(quote.name, style: textTheme.titleMedium),
                  Text(
                    quote.symbol,
                    style: textTheme.labelSmall?.copyWith(
                      color: isDark
                          ? AppColors.darkTextMuted
                          : AppColors.lightTextMuted,
                    ),
                  ),
                ],
              ),
            ),
            // Mini sparkline (simulated)
            SizedBox(
              width: 50,
              height: 30,
              child: _buildMiniChart(quote, isDark),
            ),
            const SizedBox(width: 12),
            // Price + Change
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  _formatPrice(quote.currentPrice, quote.type),
                  style: GoogleFonts.spaceMono(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: isDark ? AppColors.darkText : AppColors.lightText,
                  ),
                ),
                Container(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: (isPos ? AppColors.green : AppColors.red)
                        .withOpacity(0.15),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    '${isPos ? '+' : ''}${quote.changePercent.toStringAsFixed(2)}%',
                    style: GoogleFonts.spaceMono(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: isPos ? AppColors.green : AppColors.red,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMiniChart(MarketQuote quote, bool isDark) {
    // Generate simulated sparkline data
    final seed = quote.symbol.hashCode;
    final spots = List.generate(8, (i) {
      final variance = ((seed + i * 7919) % 100 - 50) / 500;
      return FlSpot(i.toDouble(), 100 + variance * 100);
    });

    return LineChart(
      LineChartData(
        gridData: const FlGridData(show: false),
        titlesData: const FlTitlesData(show: false),
        borderData: FlBorderData(show: false),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            color: quote.isPositive ? AppColors.green : AppColors.red,
            barWidth: 1.5,
            dotData: const FlDotData(show: false),
            belowBarData: BarAreaData(
              show: true,
              color: (quote.isPositive ? AppColors.green : AppColors.red)
                  .withOpacity(0.1),
            ),
          ),
        ],
      ),
    );
  }

  Color _typeColor(String type) {
    switch (type) {
      case 'stock':
        return AppColors.cyan;
      case 'commodity':
        return AppColors.yellow;
      case 'crypto':
        return AppColors.orange;
      default:
        return AppColors.cyan;
    }
  }

  String _typeIcon(String type) {
    switch (type) {
      case 'stock':
        return '📊';
      case 'commodity':
        return '🏅';
      case 'crypto':
        return '₿';
      default:
        return '📈';
    }
  }

  String _formatPrice(double price, String type) {
    if (type == 'crypto' && price > 1000) {
      return '\$${(price / 1000).toStringAsFixed(1)}K';
    }
    if (price > 1000) return '\$${price.toStringAsFixed(0)}';
    return '\$${price.toStringAsFixed(2)}';
  }
}