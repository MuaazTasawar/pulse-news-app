// lib/shared/widgets/ai_summary_banner.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_theme.dart';
import '../../features/ai_chat/providers/summaries_provider.dart';
import '../../features/news/models/article_model.dart';

class AiSummaryBanner extends StatelessWidget {
  final String category;
  final List<Article> articles;

  const AiSummaryBanner({
    super.key,
    required this.category,
    required this.articles,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final provider = context.watch<SummariesProvider>();
    final summary = provider.getSummary(category);
    final isLoading = provider.isLoading(category);

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.lightCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.cyan.withOpacity(0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header row
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 8, 0),
            child: Row(
              children: [
                const Icon(Icons.auto_awesome_rounded,
                    color: AppColors.cyan, size: 14),
                const SizedBox(width: 6),
                Text(
                  'AI SUMMARY',
                  style: GoogleFonts.spaceMono(
                    color: AppColors.cyan,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5,
                  ),
                ),
                const Spacer(),
                if (summary != null)
                  IconButton(
                    icon: Icon(Icons.refresh_rounded,
                        size: 16,
                        color: isDark
                            ? AppColors.darkTextMuted
                            : AppColors.lightTextMuted),
                    onPressed: () {
                      provider.clearSummary(category);
                      provider.generateSummary(category, articles);
                    },
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  )
                else if (!isLoading)
                  TextButton(
                    onPressed: articles.isNotEmpty
                        ? () => provider.generateSummary(category, articles)
                        : null,
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      foregroundColor: AppColors.cyan,
                    ),
                    child: Text('Generate',
                        style: GoogleFonts.spaceMono(
                            fontSize: 10,
                            fontWeight: FontWeight.bold)),
                  ),
              ],
            ),
          ),
          // Content
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 6, 12, 12),
            child: isLoading
                ? Row(
                    children: [
                      const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(
                              color: AppColors.cyan, strokeWidth: 2)),
                      const SizedBox(width: 10),
                      Text('Analyzing ${articles.length} stories...',
                          style: Theme.of(context).textTheme.bodySmall),
                    ],
                  )
                : summary != null
                    ? Text(summary,
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(height: 1.6))
                    : Text(
                        'Tap "Generate" for an AI-powered summary of the top ${category} stories.',
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(
                                color: isDark
                                    ? AppColors.darkTextMuted
                                    : AppColors.lightTextMuted),
                      ),
          ),
        ],
      ),
    );
  }
}
