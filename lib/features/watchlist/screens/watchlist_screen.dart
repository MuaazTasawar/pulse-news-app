// lib/features/watchlist/screens/watchlist_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_theme.dart';
import '../providers/watchlist_provider.dart';
import '../../map/screens/country_detail_screen.dart';
import '../../news/providers/news_provider.dart';

class WatchlistScreen extends StatelessWidget {
  const WatchlistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final watchlist = context.watch<WatchlistProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text('WATCHLIST',
            style: GoogleFonts.spaceMono(
                color: AppColors.cyan,
                fontSize: 16,
                fontWeight: FontWeight.bold,
                letterSpacing: 3)),
      ),
      body: watchlist.watchlist.isEmpty
          ? Center(
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Icon(Icons.visibility_off_outlined, size: 64,
                    color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted),
                const SizedBox(height: 16),
                Text('No countries watched', style: Theme.of(context).textTheme.headlineSmall),
                const SizedBox(height: 8),
                Text('Tap the 👁 icon on any country\ndetail page to watch it.',
                    style: Theme.of(context).textTheme.bodySmall, textAlign: TextAlign.center),
              ]),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: watchlist.watchlist.length,
              itemBuilder: (context, i) {
                final country = watchlist.watchlist[i];
                return Dismissible(
                  key: Key(country.code),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    decoration: BoxDecoration(
                        color: AppColors.red.withOpacity(0.8),
                        borderRadius: BorderRadius.circular(12)),
                    child: const Icon(Icons.visibility_off_outlined, color: Colors.white, size: 24),
                  ),
                  onDismissed: (_) => watchlist.toggle(country),
                  child: GestureDetector(
                    onTap: () async {
                      final articles = await context
                          .read<NewsProvider>()
                          .getCountryNews(country.name, country.code);
                      if (context.mounted) {
                        Navigator.push(context, MaterialPageRoute(
                          builder: (_) => CountryDetailScreen(
                              country: country, initialArticles: articles)));
                      }
                    },
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.darkCard : AppColors.lightCard,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.cyan.withOpacity(0.25)),
                      ),
                      child: Row(children: [
                        Text(country.flag, style: const TextStyle(fontSize: 32)),
                        const SizedBox(width: 14),
                        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(country.name, style: Theme.of(context).textTheme.titleMedium),
                          Text(country.code.toUpperCase(),
                              style: GoogleFonts.spaceMono(color: AppColors.cyan, fontSize: 10)),
                        ])),
                        const Icon(Icons.arrow_forward_rounded, size: 16),
                      ]),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
