# Jewelwise — Play Console setup

## App
| Field | Value |
|---|---|
| App name (30 max) | **Jewelwise: Gem Sort Puzzle** (26) |
| Package name | `io.github.shahzaibyy.jewelwise` |
| Default language | English (United States) |
| App or game | Game · Category **Puzzle** |
| Free or paid | Free · **Contains ads: Yes** · In-app purchases: **No** |
| Privacy policy | https://shahzaibyy.github.io/jewelwise/privacy-policy/ |
| Website | https://shahzaibyy.github.io/ (hosts app-ads.txt for AdMob) |
| Contact email | info@zenithpulse.uk |

## Store listing
**Short description (80 max)**
> Sort gems by color in 150 brain puzzles. Relax, think smart & feel like a genius!

**Full description**
> Sort smart, feel genius! 💎
>
> Jewelwise is a calm, satisfying gem sort puzzle that sharpens your mind. Tap a gem and watch it fly home to its color. Chain moves for combos, clear every color and crush the board in a sparkling finale.
>
> 🧠 EASY TO LEARN, HARD TO MASTER
> Every color has a home on the board. Tap a gem in the wrong color and it flies to its home — or to the tray if there's no room yet. Keep the tray from filling up and beat the par to earn 3 stars.
>
> 💎 FEATURES
> • 150 hand-tuned levels, from relaxing starts to true genius puzzles
> • Beautiful boards: hearts, stars, diamonds, butterflies and pixel-art shapes
> • Combos and voice callouts cheer your smartest moves
> • Stones, tight trays and move limits for a real brain workout
> • Helpful boosters: Hint, Undo, +4 Slots, Magnet and Hammer
> • Collect shapes and gemstones, open star chests, spin the Lucky wheel
> • Daily rewards and free bonuses
> • Colorblind symbols mode
> • Play offline, anytime — no Wi-Fi needed, no account
>
> Perfect for a 5-minute brain break or a long relaxing session. Download Jewelwise and become a sorting genius!

**Graphics** (branding/store_screens/final)
- App icon: `play_icon_512.png`
- Feature graphic: `feature_graphic_1024x500.png`
- Phone screenshots (1080×1920, in this order): `01.png` … `08.png`

## App content
- **Ads**: Yes, contains ads (Google AdMob).
- **App access**: all functionality available without special access.
- **Content rating** (IARC questionnaire): puzzle game, no violence, no user interaction, no gambling. Note: the Lucky wheel uses in-game gems only; no real money, no purchasable chance items → answer "No" to simulated gambling with real money.
- **Target audience**: 13+ (not designed for children; avoids Families policy requirements while ads are not certified as family-safe).
- **Data safety** (AdMob SDK, as Google documents it):
  - Data collected: **Yes**. Shared: **Yes** (with Google for advertising).
  - Device or other IDs → collected & shared, purpose: Advertising or marketing, Fraud prevention/security, Analytics. Not optional (required for ads); processed ephemerally: No.
  - App info and performance → Crash logs / Diagnostics: collected & shared, purpose: Analytics, Fraud prevention.
  - App activity → App interactions (ad interactions): collected & shared, purpose: Advertising, Analytics.
  - Location → Approximate location (derived from IP): collected & shared, purpose: Advertising, Fraud prevention.
  - Data encrypted in transit: **Yes**. Users can request deletion: **Yes** (Settings → Delete My Data for game data; advertising ID reset in Android settings).
- **Government / financial / health features**: none.

## AdMob (before the production release)
1. In AdMob, add app **Jewelwise** (Android, not yet listed → link after publishing).
2. Create ad units: Rewarded, Interstitial, Banner.
3. Put the app id in `android/gradle.properties`: `admobAppId=ca-app-pub-4247365943227107~XXXXXXXXXX`.
4. Put the three unit ids in `lib/services/ads/admob_ad_service.dart` (`realRewarded`, `realInterstitial`, `realBanner`).
5. Build production with `flutter build appbundle --release --dart-define=ADS_LIVE=true`.
Until then every build shows Google **test** ads (safe for closed testing).

## Release
- Upload key: `~/keys/jewelwise-upload.jks` (+ `~/keys/jewelwise-key.properties`, copy to `android/key.properties`). **Back it up off this laptop.** Enroll in Play App Signing when creating the app.
- `flutter build appbundle --release` → `build/app/outputs/bundle/release/app-release.aab`.
