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
> Gem color sort puzzle! Relax, train your brain & sort every jewel to its home.

**Full description**
> Sort smart, feel genius! 💎 Jewelwise is a relaxing gem sort puzzle and brain game where every jewel has a home color. Tap a gem, watch it fly home, chain moves into combos and clear the board in a sparkling crush finale.
>
> 💎 HOW TO PLAY THIS SORT PUZZLE
> • Every color has its own area on the board.
> • Tap a gem sitting in the wrong color: it flies straight to its home, or into the tray if there is no room yet.
> • Keep the tray from filling up and finish within the move limit.
> • Beat the par to earn 3 stars.
>
> It is easy to learn and hard to master: a color sort game that starts calm and grows into a real brain teaser.
>
> 🧠 TRAIN YOUR BRAIN
> Every level is a small logic puzzle. Plan ahead, think a few taps forward and find the smartest order. Stones lock colors until enough gems are sorted home, small trays punish careless taps, and move limits reward clever play. Perfect daily brain training for puzzle lovers of every age.
>
> ✨ SATISFYING AND RELAXING
> • Smooth gem physics, glowing combos and a candy-style crush when you win
> • Voice callouts cheer your smartest moves: Nice! Great! Brilliant! Genius!
> • Calm music and satisfying sounds (switch voice, sound or music off any time)
> • No timers: take a 5-minute break or a long, cozy puzzle session
>
> 🌟 FEATURES
> • 150 gem sorting levels, from relaxing warm-ups to genius puzzles
> • Beautiful boards: hearts, stars, diamonds, butterflies, crowns and pixel-art shapes
> • Special levels that add shapes to your jewel collection
> • Boosters when you're stuck: Hint, Undo, +4 Slots, Magnet and Hammer
> • Star chests on the level map, daily rewards and a Lucky wheel
> • Colorblind mode with a symbol on every gem
> • Play offline: no Wi-Fi needed, no account, no sign-up
>
> 👑 WHO IS IT FOR?
> If you enjoy color sort games, ball sort, water sort, jewel puzzles, match puzzles or logic games, Jewelwise brings them together in one calm, colorful gem puzzle. It is a brain game you can play anytime: on the bus, on a coffee break or before bed.
>
> Sort every gem, collect every shape and become a sorting genius. Download Jewelwise: Gem Sort Puzzle and start your first level now!
>
> Jewelwise is supported by ads. Privacy policy: https://shahzaibyy.github.io/jewelwise/privacy-policy/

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
