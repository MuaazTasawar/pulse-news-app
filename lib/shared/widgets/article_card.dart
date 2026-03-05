// lib/shared/widgets/article_card.dart
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import 'package:timeago/timeago.dart' as timeago;
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_theme.dart';
import '../../features/news/models/article_model.dart';
import '../../features/news/screens/article_webview_screen.dart';
import '../../features/bookmarks/providers/bookmarks_provider.dart';

class ArticleCard extends StatelessWidget {
  final Article article;
  final bool isHero;
  const ArticleCard({super.key, required this.article, this.isHero = false});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textTheme = Theme.of(context).textTheme;
    return GestureDetector(
      onTap: () => Navigator.push(context,
          MaterialPageRoute(builder: (_) => ArticleWebviewScreen(article: article))),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkCard : AppColors.lightCard,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(11),
          child: isHero
              ? _buildHeroCard(context, isDark, textTheme)
              : _buildCompactCard(context, isDark, textTheme),
        ),
      ),
    );
  }

  Widget _buildHeroCard(BuildContext context, bool isDark, TextTheme textTheme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.max,
      children: [
        // Image - fixed height
        if (article.imageUrl != null)
          CachedNetworkImage(
            imageUrl: article.imageUrl!,
            height: 155,
            width: double.infinity,
            fit: BoxFit.cover,
            errorWidget: (_, __, ___) => _imagePlaceholder(isDark, height: 155),
          )
        else
          _imagePlaceholder(isDark, height: 155),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                _sourceRow(context, isDark, textTheme),
                const SizedBox(height: 6),
                Text(
                  article.title,
                  style: textTheme.titleMedium?.copyWith(
                    fontSize: 13,
                    height: 1.3,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCompactCard(BuildContext context, bool isDark, TextTheme textTheme) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            _sourceRow(context, isDark, textTheme),
            const SizedBox(height: 6),
            Text(article.title, style: textTheme.titleMedium?.copyWith(height: 1.35),
                maxLines: 3, overflow: TextOverflow.ellipsis),
          ]),
        ),
        if (article.imageUrl != null) ...[
          const SizedBox(width: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: CachedNetworkImage(
              imageUrl: article.imageUrl!, width: 80, height: 80, fit: BoxFit.cover,
              errorWidget: (_, __, ___) => Container(width: 80, height: 80,
                  color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                  child: const Icon(Icons.image_not_supported_outlined, size: 24)),
            ),
          ),
        ],
      ]),
    );
  }

  Widget _sourceRow(BuildContext context, bool isDark, TextTheme textTheme) {
    return Row(children: [
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: AppColors.cyanGlow, borderRadius: BorderRadius.circular(4),
          border: Border.all(color: AppColors.cyan.withOpacity(0.3)),
        ),
        child: Text(article.sourceName.toUpperCase(),
            style: GoogleFonts.spaceMono(color: AppColors.cyan, fontSize: 9, fontWeight: FontWeight.bold)),
      ),
      const Spacer(),
      Text(timeago.format(article.publishedAt),
          style: textTheme.bodySmall?.copyWith(fontSize: 11)),
      const SizedBox(width: 6),
      Consumer<BookmarksProvider>(
        builder: (context, bookmarks, _) {
          final saved = bookmarks.isBookmarked(article.id);
          return GestureDetector(
            onTap: () => bookmarks.toggle(article),
            child: Icon(
              saved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
              size: 18,
              color: saved ? AppColors.cyan
                  : (isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted),
            ),
          );
        },
      ),
    ]);
  }

  Widget _imagePlaceholder(bool isDark,
      {double height = 155, BorderRadius? radius}) {
    return Container(
      height: height, width: double.infinity,
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
        borderRadius: radius,
      ),
      child: Center(child: Icon(Icons.newspaper_rounded, size: 36,
          color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted)),
    );
  }
}