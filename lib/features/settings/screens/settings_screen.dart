// lib/features/settings/screens/settings_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/providers/theme_provider.dart';
import '../../../core/services/notification_service.dart';
import '../../offline/services/offline_service.dart';
import '../../markets/screens/alerts_screen.dart';
import '../../watchlist/screens/watchlist_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _dailyDigest = false;
  bool _breakingAlertsEnabled = true;
  int _cachedArticles = 0;

  late final OfflineService _offlineService;
  late final NotificationService _notificationService;

  @override
  void initState() {
    super.initState();
    _offlineService = OfflineService();
    _notificationService = NotificationService();
    _initialize();
  }

  Future<void> _initialize() async {
    await _loadPrefs();
    await _loadCacheCount();
  }

  Future<void> _loadPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;

    setState(() {
      _dailyDigest = prefs.getBool('daily_digest') ?? false;
      _breakingAlertsEnabled = prefs.getBool('breaking_alerts') ?? true;
    });
  }

  Future<void> _loadCacheCount() async {
    final count = await _offlineService.getCachedCount();
    if (!mounted) return;

    setState(() => _cachedArticles = count);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final themeProvider = context.watch<ThemeProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'SETTINGS',
          style: GoogleFonts.spaceMono(
            color: AppColors.cyan,
            fontSize: 16,
            fontWeight: FontWeight.bold,
            letterSpacing: 3,
          ),
        ),
      ),
      body: ListView(
        children: [
          _sectionHeader(context, '🎨 APPEARANCE', isDark),
          _settingsTile(
            context,
            isDark,
            icon: themeProvider.isDark
                ? Icons.light_mode_rounded
                : Icons.dark_mode_rounded,



            title: 'Dark Mode',
            subtitle:
            themeProvider.isDark ? 'Currently dark' : 'Currently light',
            trailing: Switch(
              value: themeProvider.isDark,
              onChanged: (_) => themeProvider.toggleTheme(),
              activeColor: AppColors.cyan,
            ), iconColor: AppColors.cyan,
          ),

          _sectionHeader(context, '🔔 NOTIFICATIONS', isDark),
          _settingsTile(
            context,
            isDark,
            icon: Icons.notifications_active_outlined,
            iconColor: AppColors.orange,
            title: 'Breaking News Alerts',
            subtitle: 'Get notified on major stories',
            trailing: Switch(
              value: _breakingAlertsEnabled,
              onChanged: (v) async {
                final prefs = await SharedPreferences.getInstance();
                await prefs.setBool('breaking_alerts', v);
                if (!mounted) return;
                setState(() => _breakingAlertsEnabled = v);
              },
              activeColor: AppColors.cyan,
            ),
          ),

          _settingsTile(
            context,
            isDark,
            icon: Icons.wb_sunny_outlined,
            iconColor: AppColors.yellow,
            title: 'Daily Morning Digest',
            subtitle: 'Top stories delivered at 8:00 AM',
            trailing: Switch(
              value: _dailyDigest,
              onChanged: (v) async {
                final prefs = await SharedPreferences.getInstance();
                await prefs.setBool('daily_digest', v);

                if (v) {
                  await _notificationService.scheduleDailyDigest();
                } else {
                  await _notificationService.cancelDailyDigest();
                }

                if (!mounted) return;
                setState(() => _dailyDigest = v);
              },
              activeColor: AppColors.cyan,
            ),
          ),

          _sectionHeader(context, '📈 MARKETS', isDark),
          _settingsTile(
            context,
            isDark,
            icon: Icons.add_alarm_rounded,
            iconColor: AppColors.green,
            title: 'Price Alerts',
            subtitle: 'Manage stock & commodity alerts',
            trailing:
            const Icon(Icons.arrow_forward_rounded, size: 18),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const AlertsScreen(),
              ),
            ),
          ),

          _sectionHeader(context, '🌍 WORLD MAP', isDark),
          _settingsTile(
            context,
            isDark,
            icon: Icons.visibility_outlined,
            iconColor: AppColors.cyan,
            title: 'Country Watchlist',
            subtitle: 'Manage your watched countries',
            trailing:
            const Icon(Icons.arrow_forward_rounded, size: 18),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const WatchlistScreen(),
              ),
            ),
          ),

          _sectionHeader(context, '📥 OFFLINE', isDark),
          _settingsTile(
            context,
            isDark,
            icon: Icons.article_outlined,
            iconColor: AppColors.cyan,
            title: 'Cached Articles',
            subtitle: '$_cachedArticles articles stored offline',
            trailing: TextButton(
              onPressed: _clearCache,
              child: Text(
                'Clear',
                style: GoogleFonts.spaceMono(
                  color: AppColors.red,
                  fontSize: 11,
                ),
              ),
            ),
          ),

          _sectionHeader(context, 'ℹ️ ABOUT', isDark),
          _settingsTile(
            context,
            isDark,
            icon: Icons.info_outline_rounded,
            iconColor: AppColors.darkTextSub,
            title: 'PULSE v2.0',
            subtitle: 'AI-Powered Geopolitical News App',
          ),
          _settingsTile(
            context,
            isDark,
            icon: Icons.auto_awesome_outlined,
            iconColor: AppColors.cyan,
            title: 'Powered by Gemini AI',
            subtitle: 'RAG pipeline with real-time news context',
          ),

          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _sectionHeader(
      BuildContext context, String title, bool isDark) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 6),
      child: Text(
        title,
        style: GoogleFonts.spaceMono(
          fontSize: 10,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.5,
          color: isDark
              ? AppColors.darkTextSub
              : AppColors.lightTextSub,
        ),
      ),
    );
  }

  Widget _settingsTile(
      BuildContext context,
      bool isDark, {
        required IconData icon,
        required Color iconColor,
        required String title,
        required String subtitle,
        Widget? trailing,
        VoidCallback? onTap,
      }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin:
        const EdgeInsets.symmetric(horizontal: 16, vertical: 3),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color:
          isDark ? AppColors.darkCard : AppColors.lightCard,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isDark
                ? AppColors.darkBorder
                : AppColors.lightBorder,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: iconColor.withValues(alpha: 0.3),
                ),
              ),
              child: Icon(icon, color: iconColor, size: 18),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment:
                CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium),
                  Text(subtitle,
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall),
                ],
              ),
            ),
            if (trailing != null) trailing,
          ],
        ),
      ),
    );
  }

  Future<void> _clearCache() async {
    await _offlineService.clearCache();

    if (!mounted) return;

    setState(() => _cachedArticles = 0);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Offline cache cleared'),
      ),
    );
  }
}