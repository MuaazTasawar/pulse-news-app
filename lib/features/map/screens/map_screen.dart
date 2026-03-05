// lib/features/map/screens/map_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/providers/theme_provider.dart';
import '../../news/providers/news_provider.dart';
import '../../news/models/article_model.dart';
import '../../../shared/widgets/article_card.dart';
import '../data/country_data.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final MapController _mapController = MapController();
  CountryInfo? _selectedCountry;
  List<Article> _countryArticles = [];
  bool _isLoadingNews = false;

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeProvider>().isDark;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: Stack(
        children: [
          // ── Map ─────────────────────────────────────────────────────────────
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: const LatLng(20, 0),
              initialZoom: 2.0,
              minZoom: 1.5,
              maxZoom: 8,
              backgroundColor:
                  isDark ? const Color(0xFF060A0F) : const Color(0xFFE8F0F8),
            ),
            children: [
              TileLayer(
                urlTemplate: isDark
                    ? AppConstants.mapTileUrl
                    : AppConstants.mapTileUrlLight,
                subdomains: const ['a', 'b', 'c'],
                userAgentPackageName: 'com.pulse.newsai',
              ),
              // Country markers
              MarkerLayer(
                markers: CountryData.countries.map((country) {
                  final isSelected =
                      _selectedCountry?.code == country.code;
                  return Marker(
                    point: country.latLng,
                    width: isSelected ? 120 : 100,
                    height: isSelected ? 36 : 30,
                    child: GestureDetector(
                      onTap: () => _selectCountry(context, country),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.cyan
                              : (isDark
                                  ? AppColors.darkCard.withOpacity(0.9)
                                  : Colors.white.withOpacity(0.9)),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: isSelected
                                ? AppColors.cyan
                                : AppColors.darkBorder,
                            width: isSelected ? 2 : 1,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: isSelected
                                  ? AppColors.cyan.withOpacity(0.4)
                                  : Colors.black26,
                              blurRadius: isSelected ? 12 : 4,
                            ),
                          ],
                        ),
                        child: Text(
                          '${country.flag} ${country.name}',
                          style: GoogleFonts.dmSans(
                            fontSize: isSelected ? 11 : 9,
                            fontWeight: isSelected
                                ? FontWeight.bold
                                : FontWeight.w500,
                            color: isSelected
                                ? Colors.black
                                : (isDark
                                    ? AppColors.darkText
                                    : AppColors.lightText),
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),

          // ── Top bar ─────────────────────────────────────────────────────────
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.darkCard.withOpacity(0.95)
                          : Colors.white.withOpacity(0.95),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                          color: isDark
                              ? AppColors.darkBorder
                              : AppColors.lightBorder),
                    ),
                    child: Text(
                      '🌍  TAP A COUNTRY FOR NEWS',
                      style: GoogleFonts.spaceMono(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.2,
                        color: isDark
                            ? AppColors.darkTextSub
                            : AppColors.lightTextSub,
                      ),
                    ),
                  ),
                  const Spacer(),
                  // Zoom controls
                  _buildMapControl(
                      isDark, Icons.add, () => _mapController.move(
                          _mapController.camera.center,
                          _mapController.camera.zoom + 1)),
                  const SizedBox(width: 4),
                  _buildMapControl(
                      isDark, Icons.remove, () => _mapController.move(
                          _mapController.camera.center,
                          _mapController.camera.zoom - 1)),
                ],
              ),
            ),
          ),

          // ── Country news bottom sheet ────────────────────────────────────
          if (_selectedCountry != null)
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: _buildCountryNewsSheet(context, isDark, textTheme),
            ),
        ],
      ),
    );
  }

  Widget _buildMapControl(bool isDark, IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: isDark
              ? AppColors.darkCard.withOpacity(0.95)
              : Colors.white.withOpacity(0.95),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
              color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
        ),
        child: Icon(icon,
            size: 18,
            color: isDark ? AppColors.darkText : AppColors.lightText),
      ),
    );
  }

  Widget _buildCountryNewsSheet(
      BuildContext context, bool isDark, TextTheme textTheme) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
      constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.55),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        border: Border(
          top: BorderSide(
              color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
          left: BorderSide(
              color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
          right: BorderSide(
              color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Handle
          Center(
            child: Container(
              margin: const EdgeInsets.only(top: 12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Row(
              children: [
                Text(
                  _selectedCountry!.flag,
                  style: const TextStyle(fontSize: 28),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _selectedCountry!.name.toUpperCase(),
                        style: GoogleFonts.spaceMono(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 2,
                          color: AppColors.cyan,
                        ),
                      ),
                      Text(
                        'Latest news & developments',
                        style: textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => setState(() => _selectedCountry = null),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          // Articles
          Expanded(
            child: _isLoadingNews
                ? const Center(
                    child: CircularProgressIndicator(color: AppColors.cyan))
                : _countryArticles.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.newspaper_outlined,
                                size: 40, color: AppColors.darkTextMuted),
                            const SizedBox(height: 8),
                            Text('No recent news found',
                                style: textTheme.bodyMedium),
                          ],
                        ),
                      )
                    : ListView.builder(
                        itemCount: _countryArticles.length,
                        itemBuilder: (context, i) =>
                            ArticleCard(article: _countryArticles[i]),
                      ),
          ),
        ],
      ),
    );
  }

  Future<void> _selectCountry(
      BuildContext context, CountryInfo country) async {
    setState(() {
      _selectedCountry = country;
      _isLoadingNews = true;
      _countryArticles = [];
    });

    // Fly to country
    _mapController.move(country.latLng, 4.0);

    try {
      final articles = await context
          .read<NewsProvider>()
          .getCountryNews(country.name, country.code);
      if (mounted) {
        setState(() {
          _countryArticles = articles;
          _isLoadingNews = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoadingNews = false);
    }
  }
}
