# Kenz

Kenz is a shopping app built with Flutter for Android and iOS. It was our graduation project: seven students, one app, from the first screen to checkout.

The app covers the usual path through a store. Create an account, browse categories, search, open a product, add it to the cart, and place an order, in English or Arabic, in light or dark mode.

Products and categories come from the public [DummyJSON](https://dummyjson.com) API, so the catalog is demo data rather than a real store, and checkout runs the full order flow without taking payment. The [Notes](#notes) section lists what is real and what is mocked.

## Features

**Accounts**
- Sign up and sign in with an email and password, stored on the device.
- The session is remembered: the splash screen skips onboarding and opens the home screen for a signed-in user.
- Google sign-in through `google_sign_in` (it needs an OAuth client ID, see [Notes](#notes)).
- Profile editing: first and last name, username, email, phone with a country code, date of birth, gender, location, and a photo from the gallery or camera or one of the built-in avatar presets.

**Browsing**
- Home screen with a greeting header, a promo banner carousel, a horizontal category row, and Featured, Most Popular and Best Deals rails.
- Categories fetched from the API and grouped into Women, Men, Beauty, Tech, Home and Sport, with a screen per group and a screen per category.
- Product details with image, price, rating, stock state and description, and add to cart and favourite from the same screen.
- Pull to refresh on the home screen.

**Search**
- Search against the DummyJSON product search endpoint, debounced at 400 ms, with loading, empty, error and retry states. Responses that arrive out of order are discarded.

**Cart and checkout**
- Add from a product card or the details screen, change the quantity, remove an item, with running totals.
- Checkout with a delivery address, an order summary (subtotal, discount, delivery charges, total) and a payment method selector: credit card, PayPal or cash on delivery, plus an add-card sheet.
- Confirming an order shows a success dialog, adds an in-app notification and clears the cart.

**Favourites and notifications**
- Toggle a favourite from any product card, with a dedicated favourites screen.
- In-app notifications with an unread count, mark one or all as read, and clear.

**Look and feel**
- Light and dark themes with the toggle in the side drawer, and a glassmorphism surface used across the screens.
- English and Arabic with a right-to-left layout, switched from the drawer. The chosen language is saved between launches.

## Tech stack

| Area | What it uses |
| --- | --- |
| Language and framework | Dart, Flutter (SDK `^3.11.0-200.1.beta`, beta channel) |
| State management | `flutter_bloc` Cubits for auth, products, categories, theme and locale; `provider` with `ChangeNotifier` for navigation, cart, favourites and notifications |
| Networking | `dio` against the DummyJSON REST API |
| Local storage | `shared_preferences` for the account, the session and the language; `crypto` for the SHA-256 password hash |
| UI | `crystal_navigation_bar` for the bottom bar, `flutter_glass_morphism` for the glass surfaces |
| Device | `image_picker` for the profile photo, `google_sign_in` for Google accounts |
| Localization | `flutter_localizations` and `intl` with `.arb` files and `flutter gen-l10n` |

`flutter_svg`, `fluttertoast` and `bloc` are listed in `pubspec.yaml` but are not imported anywhere in `lib/` yet.

## Project structure

```
lib/
├── main.dart                app entry: providers, routes, theme and locale
├── core/
│   ├── localization/        AppLocaleCubit, English and Arabic, saved
│   └── theme/               theme cubit, light and dark themes, glass widgets
├── features/
│   ├── auth/                auth data source, AuthCubit, login and sign-up screens
│   ├── products/            models, product data source, ProductCubit, product screens
│   ├── profile/             profile and edit-profile screens
│   └── notifications/       notifications screen
├── l10n/                    app_en.arb, app_ar.arb and the generated localizations
├── screens/                 splash, onboarding and the shell with the bottom bar
├── services/                api service, auth service, Google auth, local user store
├── view_models/             cart, favourites, notifications, navigation, category cubit
├── widgets/                 drawer, product card, text fields, avatar, Google button
├── string_manager.dart      form and validation messages
└── validator.dart           field validators
assets/images/               app icon
```

The codebase carries two layouts: the newer feature-first folders under `lib/features` and the earlier shared folders at the top of `lib/` (`screens`, `view_models`, `services`, `widgets`). State follows the same split, Cubits for the data-driven parts and `ChangeNotifier` for the local screen state.

## Getting started

You need Flutter on the **beta** channel, since the project pins Dart `^3.11.0-200.1.beta`, and an Android emulator or device, or Xcode for iOS.

```bash
git clone https://github.com/laylaalaa/Kenz.git
cd Kenz
flutter --version        # confirm the beta channel
flutter pub get
flutter gen-l10n         # regenerate lib/l10n from the .arb files
flutter run
```

`pubspec.yaml` sets `generate: true`, so `flutter pub get` and `flutter run` also generate the localizations. `flutter gen-l10n` just makes that step explicit.

The app needs no API key. If the network is unavailable, the product list falls back to a small set of six hardcoded products so the screens still render.

## Screenshots

Drop the images in `docs/screenshots/` with the names below, then uncomment the block underneath. Nothing is committed there yet.

| Screen | File |
| --- | --- |
| Splash | `docs/screenshots/01-splash.png` |
| Onboarding | `docs/screenshots/02-onboarding.png` |
| Home | `docs/screenshots/03-home.png` |
| Categories | `docs/screenshots/04-categories.png` |
| Product details | `docs/screenshots/05-product-details.png` |
| Search | `docs/screenshots/06-search.png` |
| Cart | `docs/screenshots/07-cart.png` |
| Checkout | `docs/screenshots/08-checkout.png` |
| Favourites | `docs/screenshots/09-favourites.png` |
| Drawer, dark mode | `docs/screenshots/10-drawer-dark.png` |
| Arabic, right to left | `docs/screenshots/11-arabic-rtl.png` |

<!--
<p align="center">
  <img src="docs/screenshots/03-home.png" width="200" alt="Home screen">
  <img src="docs/screenshots/04-categories.png" width="200" alt="Categories">
  <img src="docs/screenshots/05-product-details.png" width="200" alt="Product details">
</p>
<p align="center">
  <img src="docs/screenshots/07-cart.png" width="200" alt="Cart">
  <img src="docs/screenshots/08-checkout.png" width="200" alt="Checkout">
  <img src="docs/screenshots/11-arabic-rtl.png" width="200" alt="Arabic interface">
</p>
-->

## Team

Graduation project by seven students:

- Layla Alaa El-Dien Abdal-Fttah
- Marina Maheb
- Fatma Kamal
- Ibrahim Mohamed
- Nahar Khaled
- Iman Khaled
- Basmala Ahmed

## Notes

- **Catalog.** Products and categories are DummyJSON demo data, so prices, stock and images are not ours. The fallback list in `lib/features/products/data/dataSources/data_source.dart` keeps the UI usable offline.
- **Accounts.** Sign-up and sign-in write to `shared_preferences` on the device through `LocalUserStore`, with the password stored as a SHA-256 hash. There is no auth server behind it, so an account exists only on the phone it was created on.
- **Payments.** Checkout does not charge anything. Choosing a method and confirming an order shows the success dialog, adds a notification and clears the cart.
- **Cart and favourites.** Both live in memory for the session. They are not saved, so a restart starts with an empty cart.
- **Theme.** The theme toggle works but is not persisted, so the app opens on the system theme each launch. The language is persisted.
- **Google sign-in.** `lib/services/google_auth_service.dart` leaves the server client ID empty, so Google sign-in fails until an OAuth client ID is created in the Google Cloud console and added there.
- **Tests.** `test/widget_test.dart` is still the Flutter template test and does not match this app, so `flutter test` does not pass. The screens have not been covered by tests yet.
