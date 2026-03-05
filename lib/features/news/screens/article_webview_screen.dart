// lib/features/news/screens/article_webview_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:share_plus/share_plus.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_theme.dart';
import '../models/article_model.dart';
import '../../bookmarks/providers/bookmarks_provider.dart';

class ArticleWebviewScreen extends StatefulWidget {
  final Article article;
  const ArticleWebviewScreen({super.key, required this.article});

  @override
  State<ArticleWebviewScreen> createState() => _ArticleWebviewScreenState();
}

class _ArticleWebviewScreenState extends State<ArticleWebviewScreen> {
  late final WebViewController _controller;
  bool _isLoading = true;
  int _loadingProgress = 0;
  bool _showReaderMode = false;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(NavigationDelegate(
        onProgress: (p) => setState(() => _loadingProgress = p),
        onPageStarted: (_) => setState(() => _isLoading = true),
        onPageFinished: (_) => setState(() => _isLoading = false),
        onWebResourceError: (error) => setState(() => _isLoading = false),
      ))
      ..loadRequest(Uri.parse(widget.article.url ?? 'about:blank'));
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bookmarksProvider = context.watch<BookmarksProvider>();
    final isBookmarked = bookmarksProvider.isBookmarked(widget.article.id);

    return Scaffold(
      backgroundColor:
          isDark ? AppColors.darkBg : AppColors.lightBg,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.article.sourceName.toUpperCase(),
              style: GoogleFonts.spaceMono(
                  color: AppColors.cyan,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.5),
            ),
            Text(
              widget.article.title,
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(fontSize: 11),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
        actions: [
          // Reader Mode toggle
          IconButton(
            icon: Icon(
              _showReaderMode
                  ? Icons.chrome_reader_mode
                  : Icons.chrome_reader_mode_outlined,
              color: _showReaderMode ? AppColors.cyan : null,
            ),
            tooltip: 'Reader mode',
            onPressed: _toggleReaderMode,
          ),
          // Bookmark
          IconButton(
            icon: Icon(
              isBookmarked
                  ? Icons.bookmark_rounded
                  : Icons.bookmark_border_rounded,
              color: isBookmarked ? AppColors.cyan : null,
            ),
            tooltip: isBookmarked ? 'Remove bookmark' : 'Bookmark',
            onPressed: () =>
                bookmarksProvider.toggle(widget.article),
          ),
          // Share
          IconButton(
            icon: const Icon(Icons.share_outlined),
            tooltip: 'Share',
            onPressed: () => _share(),
          ),
        ],
        bottom: _isLoading
            ? PreferredSize(
                preferredSize: const Size.fromHeight(3),
                child: LinearProgressIndicator(
                  value: _loadingProgress / 100,
                  backgroundColor: Colors.transparent,
                  color: AppColors.cyan,
                  minHeight: 3,
                ),
              )
            : null,
      ),
      body: _showReaderMode
          ? _buildReaderMode(context, isDark)
          : WebViewWidget(controller: _controller),
    );
  }

  Widget _buildReaderMode(BuildContext context, bool isDark) {
    final article = widget.article;
    final textTheme = Theme.of(context).textTheme;
    final bg = isDark ? AppColors.darkBg : AppColors.lightBg;
    final textColor = isDark ? AppColors.darkText : AppColors.lightText;

    return Container(
      color: bg,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Source + date
            Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.cyanGlow,
                    borderRadius: BorderRadius.circular(4),
                    border:
                        Border.all(color: AppColors.cyan.withOpacity(0.4)),
                  ),
                  child: Text(
                    article.sourceName.toUpperCase(),
                    style: GoogleFonts.spaceMono(
                        color: AppColors.cyan,
                        fontSize: 10,
                        fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  _formatDate(article.publishedAt),
                  style: textTheme.bodySmall,
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Title
            Text(
              article.title,
              style: textTheme.displaySmall?.copyWith(
                  fontSize: 26,
                  height: 1.3,
                  color: textColor,
                  fontWeight: FontWeight.w900),
            ),
            if (article.author != null) ...[
              const SizedBox(height: 12),
              Text('By ${article.author}',
                  style: textTheme.bodySmall?.copyWith(
                      fontStyle: FontStyle.italic)),
            ],
            const SizedBox(height: 20),
            Divider(
                color:
                    isDark ? AppColors.darkBorder : AppColors.lightBorder),
            const SizedBox(height: 20),
            // Description
            if (article.description != null)
              Text(
                article.description!,
                style: textTheme.bodyLarge?.copyWith(
                    fontSize: 18,
                    height: 1.7,
                    fontWeight: FontWeight.w500,
                    color: textColor),
              ),
            const SizedBox(height: 16),
            // Content
            if (article.content != null) ...[
              Text(
                article.content!
                    .replaceAll(RegExp(r'\[\+\d+ chars\]'), '')
                    .trim(),
                style: textTheme.bodyLarge?.copyWith(
                    fontSize: 17, height: 1.8, color: textColor),
              ),
              const SizedBox(height: 24),
            ],
            // Read full article button
            if (article.url != null)
              GestureDetector(
                onTap: () => setState(() => _showReaderMode = false),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 20, vertical: 12),
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.cyan),
                    borderRadius: BorderRadius.circular(8),
                    color: AppColors.cyanGlow,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.open_in_browser_rounded,
                          color: AppColors.cyan, size: 18),
                      const SizedBox(width: 8),
                      Text('Read full article on ${article.sourceName}',
                          style: GoogleFonts.dmSans(
                              color: AppColors.cyan,
                              fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _toggleReaderMode() {
    setState(() => _showReaderMode = !_showReaderMode);
  }

  void _share() {
    final article = widget.article;
    Share.share(
      '${article.title}\n\n${article.url ?? ''}',
      subject: article.title,
    );
  }

  String _formatDate(DateTime dt) {
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${months[dt.month - 1]} ${dt.day}, ${dt.year}';
  }
}
