// lib/app_shell.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'core/theme/app_theme.dart';
import 'features/news/screens/news_screen.dart';
import 'features/map/screens/map_screen.dart';
import 'features/markets/screens/markets_screen.dart';
import 'features/ai_chat/screens/chat_screen.dart';
import 'features/bookmarks/screens/bookmarks_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});
  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _currentIndex = 0;

  final List<Widget> _screens = const [
    NewsScreen(),
    MapScreen(),
    MarketsScreen(),
    ChatScreen(),
    BookmarksScreen(),
  ];

  @override
  void initState() {
    super.initState();
    // Transparent status bar so each screen's bg colour shows through cleanly
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    // Height of the system gesture bar / hardware nav buttons at the bottom
    final bottomInset = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      // Allows each screen to draw behind the bottom nav bar so there is no
      // colour gap on gesture-navigation phones.
      extendBody: true,
      // Allows content to draw under the status bar. Each screen handles its
      // own top inset via SliverAppBar (which is pinned) or SafeArea.
      extendBodyBehindAppBar: true,
      body: IndexedStack(index: _currentIndex, children: _screens),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
          border: Border(
            top: BorderSide(
              color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
              width: 1,
            ),
          ),
        ),
        // Pad below the items so they sit above the system gesture/nav bar
        child: Padding(
          padding: EdgeInsets.only(bottom: bottomInset),
          child: BottomNavigationBar(
            currentIndex: _currentIndex,
            onTap: (i) => setState(() => _currentIndex = i),
            elevation: 0,
            backgroundColor: Colors.transparent,
            items: [
              _navItem(Icons.newspaper_rounded, 'News', 0),
              _navItem(Icons.public_rounded, 'World', 1),
              _navItem(Icons.show_chart_rounded, 'Markets', 2),
              _navItem(Icons.auto_awesome_rounded, 'AI', 3),
              _navItem(Icons.bookmark_rounded, 'Saved', 4),
            ],
          ),
        ),
      ),
    );
  }

  BottomNavigationBarItem _navItem(IconData icon, String label, int index) {
    final isSelected = _currentIndex == index;
    return BottomNavigationBarItem(
      icon: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.cyanGlow : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Icon(icon),
      ),
      label: label,
    );
  }
}