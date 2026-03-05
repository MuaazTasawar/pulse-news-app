// lib/features/map/data/country_data.dart
import 'package:latlong2/latlong.dart';

class CountryInfo {
  final String name;
  final String code;
  final String flag;
  final LatLng latLng;

  const CountryInfo({
    required this.name,
    required this.code,
    required this.flag,
    required this.latLng,
  });
}

class CountryData {
  static const List<CountryInfo> countries = [
    CountryInfo(name: 'United States', code: 'us', flag: '🇺🇸', latLng: LatLng(39.5, -98.4)),
    CountryInfo(name: 'United Kingdom', code: 'gb', flag: '🇬🇧', latLng: LatLng(55.4, -3.4)),
    CountryInfo(name: 'Germany', code: 'de', flag: '🇩🇪', latLng: LatLng(51.2, 10.5)),
    CountryInfo(name: 'France', code: 'fr', flag: '🇫🇷', latLng: LatLng(46.2, 2.2)),
    CountryInfo(name: 'Russia', code: 'ru', flag: '🇷🇺', latLng: LatLng(61.5, 90.0)),
    CountryInfo(name: 'China', code: 'cn', flag: '🇨🇳', latLng: LatLng(35.9, 104.2)),
    CountryInfo(name: 'Japan', code: 'jp', flag: '🇯🇵', latLng: LatLng(36.2, 138.3)),
    CountryInfo(name: 'India', code: 'in', flag: '🇮🇳', latLng: LatLng(20.6, 79.1)),
    CountryInfo(name: 'Brazil', code: 'br', flag: '🇧🇷', latLng: LatLng(-14.2, -51.9)),
    CountryInfo(name: 'Australia', code: 'au', flag: '🇦🇺', latLng: LatLng(-25.3, 133.8)),
    CountryInfo(name: 'Canada', code: 'ca', flag: '🇨🇦', latLng: LatLng(56.1, -106.3)),
    CountryInfo(name: 'Israel', code: 'il', flag: '🇮🇱', latLng: LatLng(31.0, 35.0)),
    CountryInfo(name: 'Ukraine', code: 'ua', flag: '🇺🇦', latLng: LatLng(48.4, 31.2)),
    CountryInfo(name: 'Iran', code: 'ir', flag: '🇮🇷', latLng: LatLng(32.4, 53.7)),
    CountryInfo(name: 'Saudi Arabia', code: 'sa', flag: '🇸🇦', latLng: LatLng(24.0, 45.1)),
    CountryInfo(name: 'South Korea', code: 'kr', flag: '🇰🇷', latLng: LatLng(35.9, 127.8)),
    CountryInfo(name: 'North Korea', code: 'kp', flag: '🇰🇵', latLng: LatLng(40.3, 127.5)),
    CountryInfo(name: 'Pakistan', code: 'pk', flag: '🇵🇰', latLng: LatLng(30.4, 69.3)),
    CountryInfo(name: 'Turkey', code: 'tr', flag: '🇹🇷', latLng: LatLng(38.9, 35.2)),
    CountryInfo(name: 'South Africa', code: 'za', flag: '🇿🇦', latLng: LatLng(-30.6, 22.9)),
    CountryInfo(name: 'Mexico', code: 'mx', flag: '🇲🇽', latLng: LatLng(23.6, -102.6)),
    CountryInfo(name: 'Argentina', code: 'ar', flag: '🇦🇷', latLng: LatLng(-38.4, -63.6)),
    CountryInfo(name: 'Italy', code: 'it', flag: '🇮🇹', latLng: LatLng(41.9, 12.6)),
    CountryInfo(name: 'Spain', code: 'es', flag: '🇪🇸', latLng: LatLng(40.5, -3.7)),
    CountryInfo(name: 'Poland', code: 'pl', flag: '🇵🇱', latLng: LatLng(51.9, 19.1)),
    CountryInfo(name: 'Netherlands', code: 'nl', flag: '🇳🇱', latLng: LatLng(52.1, 5.3)),
    CountryInfo(name: 'Sweden', code: 'se', flag: '🇸🇪', latLng: LatLng(60.1, 18.6)),
    CountryInfo(name: 'Nigeria', code: 'ng', flag: '🇳🇬', latLng: LatLng(9.1, 8.7)),
    CountryInfo(name: 'Egypt', code: 'eg', flag: '🇪🇬', latLng: LatLng(26.8, 30.8)),
    CountryInfo(name: 'Ethiopia', code: 'et', flag: '🇪🇹', latLng: LatLng(9.1, 40.5)),
    CountryInfo(name: 'Indonesia', code: 'id', flag: '🇮🇩', latLng: LatLng(-0.8, 113.9)),
    CountryInfo(name: 'Vietnam', code: 'vn', flag: '🇻🇳', latLng: LatLng(14.1, 108.3)),
    CountryInfo(name: 'Venezuela', code: 've', flag: '🇻🇪', latLng: LatLng(6.4, -66.6)),
    CountryInfo(name: 'Colombia', code: 'co', flag: '🇨🇴', latLng: LatLng(4.6, -74.1)),
    CountryInfo(name: 'Taiwan', code: 'tw', flag: '🇹🇼', latLng: LatLng(23.7, 121.0)),
    CountryInfo(name: 'Philippines', code: 'ph', flag: '🇵🇭', latLng: LatLng(12.9, 121.8)),
    CountryInfo(name: 'Afghanistan', code: 'af', flag: '🇦🇫', latLng: LatLng(33.9, 67.7)),
    CountryInfo(name: 'Syria', code: 'sy', flag: '🇸🇾', latLng: LatLng(34.8, 38.9)),
    CountryInfo(name: 'Iraq', code: 'iq', flag: '🇮🇶', latLng: LatLng(33.2, 43.7)),
    CountryInfo(name: 'Libya', code: 'ly', flag: '🇱🇾', latLng: LatLng(26.3, 17.2)),
  ];
}
