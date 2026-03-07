# PULSE — AI-Powered Geopolitical News App


<p align="center">
  <strong>World Intelligence, Unified.</strong><br/>
  A Flutter app combining real-time news, RAG-powered Gemini AI, interactive world maps, live markets, and offline reading — all in one place.
</p>



---

## Table of Contents

- [Overview](#overview)
- [Features](#features)
- [Screenshots](#screenshots)
- [Architecture](#architecture)
- [Project Structure](#project-structure)
- [Getting Started](#getting-started)
    - [Prerequisites](#prerequisites)
    - [API Keys](#api-keys)
    - [Installation](#installation)
    - [Platform Setup](#platform-setup)
- [How It Works](#how-it-works)
    - [RAG Pipeline](#rag-pipeline)
    - [News Feed](#news-feed)
    - [World Map](#world-map)
    - [Markets](#markets)
    - [Offline Mode](#offline-mode)
- [Dependencies](#dependencies)
- [Design System](#design-system)
- [Roadmap](#roadmap)
- [License](#license)

---

## Overview

**PULSE** is a full-featured Flutter news intelligence app built for people who want to understand the world — not just read headlines. It combines:

- **Real-time news** crawled from NewsAPI across 8 categories
- **RAG (Retrieval-Augmented Generation)** — current articles are passed as context into Google Gemini so its answers are grounded in today's news, not stale training data
- **Interactive world map** — tap any of 40+ countries to fly to it, read country-specific news, view geopolitical stats, and generate a Gemini intelligence brief
- **Live markets** — stocks, gold, oil, silver, Bitcoin, Ethereum with price alert notifications
- **Full offline support** — articles cached in SQLite, reader mode works without internet

The app works immediately with mock/fallback data so you can see the full UI before adding API keys.

---

## Features

### 📰 News Feed
- Breaking news horizontal carousel with auto-paging
- Live ticker strip showing latest headlines
- 8 category tabs: General, World, Business, Technology, Science, Health, Sports, Entertainment
- Pull-to-refresh on all feeds
- Shimmer skeleton loaders while fetching
- Full-text search with suggested queries
- AI-generated category summary banner (Gemini-powered, one tap)

### 🌍 World Map
- Interactive dark/light map powered by `flutter_map` + OpenStreetMap tiles
- 40+ country pins with flag emoji labels
- Tap a country → map flies to it → preview sheet slides up
- Open full **Country Detail Page** with 3 tabs:
    - **News** — live articles for that country
    - **Stats** — population, GDP, government type, currency, language, key facts, geopolitical risk badge (Low / Medium / High / Critical)
    - **AI Brief** — one-tap Gemini geopolitical intelligence brief
- **Country Watchlist** — watch any country, pin glows cyan on map
- Watchlist filter toggle shows only your watched countries

### 📈 Markets
- Live quotes for: AAPL, GOOGL, TSLA, MSFT, AMZN, NVDA, Gold, Crude Oil, Silver, BTC, ETH
- Mini sparkline charts per asset
- Filter by type: All / Stocks / Commodities / Crypto
- Gainers / Losers / Tracked summary bar
- **Price Alerts** — set above/below targets for any asset, receive push notification when triggered
- Fallback to realistic mock data when no API key is configured

### 🤖 AI Chat (RAG + Gemini)
- Full RAG pipeline: loads latest news → injects as context → Gemini answers factually
- Fact-grounded responses with source attribution
- 6 pre-loaded suggested questions
- Typing indicator
- Clear chat history
- Works in demo mode without API key

### 🔖 Bookmarks / Reading List
- Tap the bookmark icon on any article card to save it
- Dedicated **Saved** tab in bottom navigation
- Swipe left to remove individual articles
- Clear all option
- Persisted across app restarts via SQLite

### 🌐 Article WebView
- Full article opens in an in-app browser
- Load progress bar in app bar
- **Reader Mode** — clean editorial typography view with title, byline, description and content
- Share button (native OS share sheet)
- Bookmark toggle in app bar
- Works offline in Reader Mode if article was previously cached

### 🔔 Push Notifications
- Breaking news alerts
- Stock / commodity price alert notifications (fires when your target is hit)
- Optional **Daily Morning Digest** at 8:00 AM
- All toggleable from Settings

### 📥 Offline Reading
- Articles automatically cached to SQLite as you browse
- Up to 200 most recent articles stored
- Reader Mode works fully offline
- Cache usage visible in Settings, one-tap clear

### ⚙️ Settings
- Dark / Light theme toggle (persisted)
- Breaking news alerts on/off
- Daily digest on/off
- Navigate to Price Alerts manager
- Navigate to Country Watchlist manager
- Offline cache count + clear

---

## Architecture

PULSE uses a clean **feature-first** architecture with the **Provider** pattern for state management.

```
┌─────────────────────────────────────────────────────┐
│                   Flutter UI Layer                  │
│  NewsScreen  MapScreen  MarketsScreen  ChatScreen   │
│  BookmarksScreen  CountryDetailScreen  Settings...  │
└────────────────────┬────────────────────────────────┘
                     │ Provider (ChangeNotifier)
┌────────────────────▼────────────────────────────────┐
│                  Provider Layer                     │
│  NewsProvider  MarketsProvider  ChatProvider        │
│  BookmarksProvider  WatchlistProvider  AlertsProvider│
│  SummariesProvider  ThemeProvider                   │
└──────┬─────────────────────────┬────────────────────┘
       │ Service calls           │ DB calls
┌──────▼──────┐         ┌────────▼────────┐
│  Services   │         │   SQLite (DB)   │
│  NewsAPI    │         │  bookmarks      │
│  Finnhub    │         │  offline_articles│
│  Gemini AI  │         │  stock_alerts   │
│  (REST)     │         │  country_watchlist│
└─────────────┘         └─────────────────┘
```

### RAG Pipeline Detail

```
User Question
     │
     ▼
Load latest articles from NewsAPI (cached or fresh)
     │
     ▼
Build context string (title + description + content × 10 articles)
     │
     ▼
Inject into Gemini prompt as "CURRENT NEWS CONTEXT"
     │
     ▼
Gemini 1.5 Flash generates grounded, cited response
     │
     ▼
Display in chat UI
```

---

## Project Structure

```
newsai_app/
├── pubspec.yaml
├── assets/
│   ├── fonts/          ← Space Mono (Regular, Bold, Italic, BoldItalic)
│   ├── images/         ← App images (Phase 3)
│   ├── icons/          ← App icons (Phase 3)
│   └── geojson/        ← Country polygons (Phase 3)
│
└── lib/
    ├── main.dart                          ← App entry point, MultiProvider setup
    ├── app_shell.dart                     ← Bottom nav shell (5 tabs)
    │
    ├── core/
    │   ├── constants/
    │   │   └── app_constants.dart         ← API keys, URLs, symbols, categories
    │   ├── database/
    │   │   └── db_helper.dart             ← SQLite schema & connection
    │   ├── providers/
    │   │   └── theme_provider.dart        ← Dark/light theme toggle + persistence
    │   ├── services/
    │   │   └── notification_service.dart  ← Local push notifications
    │   └── theme/
    │       └── app_theme.dart             ← Full dark + light ThemeData + AppColors
    │
    ├── features/
    │   ├── ai_chat/
    │   │   ├── models/chat_message.dart
    │   │   ├── providers/
    │   │   │   ├── chat_provider.dart      ← RAG chat state
    │   │   │   └── summaries_provider.dart ← Per-category AI summaries
    │   │   ├── screens/chat_screen.dart
    │   │   └── services/gemini_service.dart ← Gemini REST API + RAG context builder
    │   │
    │   ├── bookmarks/
    │   │   ├── providers/bookmarks_provider.dart
    │   │   ├── screens/bookmarks_screen.dart
    │   │   └── services/bookmarks_service.dart ← SQLite CRUD
    │   │
    │   ├── map/
    │   │   ├── data/
    │   │   │   ├── country_data.dart       ← 40 countries (name, code, flag, LatLng)
    │   │   │   └── country_stats.dart      ← GDP, population, risk level for 14 countries
    │   │   └── screens/
    │   │       ├── map_screen.dart         ← Interactive flutter_map + markers
    │   │       └── country_detail_screen.dart ← News/Stats/AI Brief tabs
    │   │
    │   ├── markets/
    │   │   ├── models/
    │   │   │   ├── alert_model.dart
    │   │   │   └── market_model.dart
    │   │   ├── providers/
    │   │   │   ├── alerts_provider.dart    ← Price checking + notification trigger
    │   │   │   └── markets_provider.dart
    │   │   ├── screens/
    │   │   │   ├── alerts_screen.dart      ← Create/manage price alerts
    │   │   │   └── markets_screen.dart
    │   │   └── services/
    │   │       ├── alerts_service.dart     ← SQLite CRUD for alerts
    │   │       └── markets_service.dart    ← Finnhub REST + mock fallback
    │   │
    │   ├── news/
    │   │   ├── models/article_model.dart
    │   │   ├── providers/news_provider.dart
    │   │   ├── screens/
    │   │   │   ├── article_webview_screen.dart ← WebView + Reader Mode + Share
    │   │   │   └── news_screen.dart
    │   │   └── services/news_service.dart  ← NewsAPI REST + mock fallback
    │   │
    │   ├── offline/
    │   │   └── services/offline_service.dart ← Article cache (SQLite, 200 limit)
    │   │
    │   ├── settings/
    │   │   └── screens/settings_screen.dart
    │   │
    │   └── watchlist/
    │       ├── providers/watchlist_provider.dart
    │       ├── screens/watchlist_screen.dart
    │       └── services/watchlist_service.dart ← SQLite CRUD
    │
    └── shared/
        └── widgets/
            ├── ai_summary_banner.dart      ← AI summary widget for news categories
            └── article_card.dart           ← Reusable news card (hero + compact)
```

---

## Getting Started

### Prerequisites

- Flutter SDK **3.0.0 or higher** — [Install Flutter](https://flutter.dev/docs/get-started/install)
- Dart SDK **3.0.0 or higher** (included with Flutter)
- Android Studio / Xcode for device emulation
- A physical or virtual device running Android 6.0+ or iOS 13+

Verify your Flutter installation:
```bash
flutter doctor
```

---

### API Keys

PULSE uses three external APIs. All have **free tiers** that are sufficient for development and personal use.

| Service | Purpose | Free Tier | Sign Up |
|---------|---------|-----------|---------|
| **NewsAPI** | News articles, headlines, search | 100 requests/day | [newsapi.org/register](https://newsapi.org/register) |
| **Google Gemini** | RAG AI chat, country briefs, summaries | Generous free quota | [aistudio.google.com](https://aistudio.google.com/app/apikey) |
| **Finnhub** | Stock & commodity quotes | 60 requests/minute | [finnhub.io/register](https://finnhub.io/register) |

> ⚠️ The app works **without any API keys** using built-in mock/fallback data. Add keys to unlock live data.

Once you have your keys, open:
```
lib/core/constants/app_constants.dart
```

Replace the placeholder strings:
```dart
static const String newsApiKey    = 'YOUR_NEWS_API_KEY';
static const String geminiApiKey  = 'YOUR_GEMINI_API_KEY';
static const String finnhubApiKey = 'YOUR_FINNHUB_API_KEY';
```

---

### Installation

**1. Clone or download the project**
```bash
git clone https://github.com/MuaazTasawar/pulse-news-app.git
cd newsai_app
```

**2. Create asset directories**
```bash
mkdir -p assets/fonts assets/images assets/icons assets/geojson
```

**3. Add Space Mono fonts**

Download [Space Mono](https://fonts.google.com/specimen/Space+Mono) from Google Fonts, then place these files in `assets/fonts/`:
```
assets/fonts/
├── SpaceMono-Regular.ttf
├── SpaceMono-Bold.ttf
├── SpaceMono-Italic.ttf
└── SpaceMono-BoldItalic.ttf
```

Or run the included setup script (Mac/Linux):
```bash
chmod +x setup_assets.sh
./setup_assets.sh
```

Windows (PowerShell):
```powershell
.\setup_assets.ps1
```

**4. Install Flutter dependencies**
```bash
flutter pub get
```

**5. Add your API keys** _(see above)_

**6. Run the app**
```bash
# Android
flutter run

# iOS (requires macOS + Xcode)
flutter run -d ios

# Specific device
flutter devices
flutter run -d <device_id>
```

---

### Platform Setup

#### Android

Add these permissions to `android/app/src/main/AndroidManifest.xml` inside `<manifest>`:

```xml
<uses-permission android:name="android.permission.INTERNET"/>
<uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED"/>
<uses-permission android:name="android.permission.VIBRATE"/>
<uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
<uses-permission android:name="android.permission.SCHEDULE_EXACT_ALARM"/>
```

Also inside `<application>`, add the notification receiver required by `flutter_local_notifications`:
```xml
<receiver android:exported="false"
    android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver">
    <intent-filter>
        <action android:name="com.dexterous.flutterlocalnotifications.SCHEDULE_NOTIFICATION"/>
    </intent-filter>
</receiver>
```

Minimum SDK version — in `android/app/build.gradle`:
```gradle
defaultConfig {
    minSdkVersion 21   // required for sqflite + webview
    ...
}
```

#### iOS

Add to `ios/Runner/Info.plist` inside `<dict>`:

```xml
<!-- Allow HTTP for map tiles and news images -->
<key>NSAppTransportSecurity</key>
<dict>
  <key>NSAllowsArbitraryLoads</key>
  <true/>
</dict>

<!-- WebView inline playback -->
<key>NSAllowsLocalNetworking</key>
<true/>
```

Minimum deployment target: **iOS 13.0**

In `ios/Podfile`:
```ruby
platform :ios, '13.0'
```

---

## How It Works

### RAG Pipeline

PULSE uses **Retrieval-Augmented Generation** to make Gemini's answers accurate and current:

1. When you open the AI Chat, the app fetches the latest 20 news articles from NewsAPI
2. These articles (title, description, content, source, date) are formatted into a structured context block
3. When you send a question, that context is prepended to the Gemini prompt as `CURRENT NEWS CONTEXT`
4. Gemini generates a response **grounded in today's actual news**, not just its training data
5. The same RAG approach powers Country AI Briefs and Category Summaries

This prevents hallucination on fast-moving events like elections, conflicts, and market moves.

### News Feed

- Articles are fetched from the **NewsAPI `/top-headlines`** and **`/everything`** endpoints
- Each category tab lazy-loads its own articles on first selection
- Articles are simultaneously cached to SQLite for offline access
- The breaking news ticker scrolls the 5 most recent headlines
- Pulling down triggers a full refresh

### World Map

- Built with `flutter_map` using CartoDB dark/light tile layers
- 40 country pins defined with flag emoji, ISO code, and `LatLng` coordinates
- Tapping a pin calls `NewsAPI /everything` with the country name as the query
- The map animates (`move()`) to the selected country at zoom level 4
- Country stats (for 14 major countries) are hardcoded in `country_stats.dart` for reliability and offline access
- The AI Brief calls Gemini with the country's articles as RAG context

### Markets

- Quotes are fetched from **Finnhub `/quote`** for each tracked symbol
- If Finnhub returns zero or the API key is missing, realistic mock prices are used
- Sparkline charts use `fl_chart` with seeded pseudo-random variance per symbol
- Price alerts are stored in SQLite and checked every time market data refreshes
- When a trigger condition is met, `flutter_local_notifications` fires a push notification

### Offline Mode

- Every time articles are loaded, `OfflineService.cacheArticles()` writes them to SQLite
- The `offline_articles` table is pruned to 200 records automatically
- **Reader Mode** in the WebView screen renders the cached `content` and `description` fields — no internet required
- Settings shows the current cached article count and provides a one-tap clear

---

## Dependencies

| Package | Version | Purpose |
|---------|---------|---------|
| `provider` | ^6.1.2 | State management |
| `http` | ^1.2.1 | REST API calls |
| `flutter_map` | ^6.1.0 | Interactive world map |
| `latlong2` | ^0.9.1 | Geographic coordinates |
| `google_fonts` | ^6.2.1 | Playfair Display, DM Sans, Space Mono |
| `cached_network_image` | ^3.3.1 | Async image loading + caching |
| `shimmer` | ^3.0.0 | Skeleton loading animations |
| `fl_chart` | ^0.68.0 | Market sparkline charts |
| `shared_preferences` | ^2.2.3 | Theme preference persistence |
| `sqflite` | ^2.3.3 | Local SQLite database |
| `path` | ^1.9.0 | File path utilities (SQLite) |
| `webview_flutter` | ^4.8.0 | In-app article browser |
| `flutter_local_notifications` | ^17.2.2 | Push notifications |
| `timezone` | ^0.9.4 | Scheduled notification timezone support |
| `intl` | ^0.19.0 | Date/number formatting |
| `timeago` | ^3.6.1 | Relative time strings ("2 hours ago") |
| `url_launcher` | ^6.3.0 | Open URLs in external browser |
| `share_plus` | ^9.0.0 | Native OS share sheet |
| `connectivity_plus` | ^6.0.3 | Network connectivity detection |

---

## Design System

PULSE uses a consistent, editorial design language across both themes.

### Color Palette

| Token | Dark Value | Light Value | Usage |
|-------|-----------|-------------|-------|
| `cyan` | `#00D4FF` | `#00D4FF` | Primary accent, links, highlights |
| `darkBg` | `#060A0F` | — | Dark mode background |
| `darkSurface` | `#0D1520` | — | Dark mode surface (bottom nav, sheets) |
| `darkCard` | `#111D2B` | — | Dark mode cards |
| `lightBg` | — | `#F0F4F8` | Light mode background |
| `lightSurface` | — | `#FFFFFF` | Light mode surface |
| `lightCard` | — | `#FAFCFF` | Light mode cards |
| `red` | `#FF3B5C` | `#FF3B5C` | Breaking news, negative, errors |
| `green` | `#00E676` | `#00E676` | Positive market movement |
| `orange` | `#FF9500` | `#FF9500` | Warnings, triggered alerts |
| `yellow` | `#FFD60A` | `#FFD60A` | Commodity accent |

### Typography

| Role | Font | Usage |
|------|------|-------|
| Display / Headlines | **Playfair Display** | Article titles, page headers |
| Body | **DM Sans** | Article text, descriptions, UI copy |
| Monospace | **Space Mono** | Tickers, labels, category tags, market data |

### Layout Principles
- 16px horizontal margins on all list content
- 12px border radius on cards, 20px on bottom sheets
- 1px border on all cards using `darkBorder` / `lightBorder`
- Electric cyan glow (`#2200D4FF`) used for selected states and badges

---

## Roadmap

### Phase 3 (Planned)
- [ ] GeoJSON country polygon fills on the map
- [ ] App icon + splash screen with PULSE branding
- [ ] Onboarding flow (API key entry in-app)
- [ ] Article image placeholder with gradient fallback
- [ ] Swipe gestures between news categories
- [ ] Haptic feedback on interactions

### Phase 4 (Future)
- [ ] User accounts + cloud sync of bookmarks/watchlist
- [ ] Trending topics word cloud
- [ ] Side-by-side country comparison view
- [ ] Portfolio tracker (add your holdings, track P&L)
- [ ] News sentiment analysis per country/category
- [ ] Background fetch for periodic news refresh
- [ ] Widget support (home screen news ticker)
- [ ] iPad / tablet optimized layout

---

## Troubleshooting

**`flutter pub get` fails**
- Ensure Flutter SDK ≥ 3.0.0: `flutter --version`
- Run `flutter clean` then `flutter pub get`

**App crashes on launch**
- Confirm `assets/fonts/` contains all 4 Space Mono `.ttf` files
- Check that asset directories exist: `assets/images/`, `assets/icons/`, `assets/geojson/`

**Map tiles not loading**
- Requires internet connection — CartoDB tiles are fetched at runtime
- On iOS, verify `NSAllowsArbitraryLoads` is set in `Info.plist`

**News not loading / showing mock data**
- Add your NewsAPI key to `app_constants.dart`
- NewsAPI free tier only allows `country=` filtering for English-language sources; `world` category searches use `/everything`

**Gemini AI returns errors**
- Verify key at [aistudio.google.com](https://aistudio.google.com)
- Gemini 1.5 Flash is used — ensure it's enabled on your project
- Check daily quota hasn't been exceeded

**Notifications not appearing on Android 13+**
- Grant `POST_NOTIFICATIONS` permission when prompted
- Check device notification settings for the app

---

## License

```
MIT License

Copyright (c) 2024 PULSE

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```

---

<p align="center">
  Built with Flutter &nbsp;•&nbsp; Powered by Gemini AI &nbsp;•&nbsp; News by NewsAPI &nbsp;•&nbsp; Markets by Finnhub
</p>