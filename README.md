# Avec

Avec is a small shop app written in Flutter. You can browse products, keep favourites, fill a bag, place orders and look back at them later. A separate Manage tab lets you add, edit and delete the products in the shop.

I first built it while learning Flutter and state management with Provider. I have since come back to it to fix the bugs, bring it up to date with Flutter 3 and Dart 3, and give it a proper design.

## Screenshots

| Shop | Product | Bag |
| :---: | :---: | :---: |
| <img src="docs/screenshots/shop.png" width="240" alt="Shop page with the product grid"> | <img src="docs/screenshots/product.png" width="240" alt="Product detail page"> | <img src="docs/screenshots/bag.png" width="240" alt="Bag with quantities and total"> |

| Orders | Manage | Edit product |
| :---: | :---: | :---: |
| <img src="docs/screenshots/orders.png" width="240" alt="Order history with one order opened"> | <img src="docs/screenshots/manage.png" width="240" alt="List of products to manage"> | <img src="docs/screenshots/edit.png" width="240" alt="Form for editing a product"> |

The screenshots are generated from the app itself (see [Updating the screenshots](#updating-the-screenshots)).

## What it does

- **Shop.** Products are shown in a grid that adds columns on wider screens. Each product has a heart for favourites and a button that adds it to the bag, with an Undo option in case you tap by mistake.
- **Favourites.** A filter at the top shows only the products you have marked.
- **Product page.** A large photo, the price, the description and an "Add to bag" bar that tells you how many are already in your bag.
- **Bag.** Change quantities with the stepper or swipe a line away. The total is always visible at the bottom, next to the "Place order" button.
- **Orders.** Every order is listed with its total, date and number of items. Tap one to see what was in it.
- **Manage.** Add new products, edit existing ones, or delete them. The edit form checks the input and shows a live preview of the image link.
- **Missing images** are replaced by a tinted tile with the product's first letter, so the layout never breaks.

## Built with

- Flutter 3 and Dart 3 (null safety)
- [provider](https://pub.dev/packages/provider) for state management
- [http](https://pub.dev/packages/http) for the Firebase Realtime Database REST API
- [intl](https://pub.dev/packages/intl) for prices and dates
- Lato and Anton fonts, bundled in `lib/assets/fonts`

## Getting started

You need the Flutter SDK (3.22 or newer). Check your setup with `flutter doctor`.

```bash
git clone https://github.com/muhammedrishadpe/Avec_Shop.git
cd Avec_Shop
flutter pub get
flutter run
```

That starts the app in **demo mode**. It comes with six sample products and keeps every change in memory, so you can try everything without setting up a backend. Closing the app resets it.

### Using your own Firebase database

1. Create a project in the [Firebase console](https://console.firebase.google.com/) and add a **Realtime Database**.
2. While you are developing, set the database rules so the app can read and write:

   ```json
   {
     "rules": {
       ".read": true,
       ".write": true
     }
   }
   ```

   These rules let anyone change your data. Use them only for testing and add authentication before you share the app.

3. Copy `env.example.json` to `env.json`, put your database URL in it, and start the app:

   ```bash
   cp env.example.json env.json
   flutter run --dart-define-from-file=env.json
   ```

   `env.json` is listed in `.gitignore`, so your URL stays on your machine. The same goes for `google-services.json`, signing keys and `local.properties`.

Products are stored under `/productsprovider` and orders under `/orders`. Favourites are saved on each product.

## Project structure

```
lib/
├── main.dart              App entry, providers and routes
├── config.dart            Reads FIREBASE_DB_URL; no URL means demo mode
├── data/                  Sample products for demo mode
├── models/                HttpException
├── providers/             Product, ProductsProvider, Cart, Orders
├── screens/               One file per screen, plus the bottom navigation shell
├── theme/                 Colours, type styles and the app theme
├── utils/                 Price and date formatting
└── widgets/               Product tile, bag line, order card, empty states and more
test/                      Unit and widget tests
tool/screenshots_test.dart Renders the README screenshots
```

## Tests

```bash
flutter test
```

The tests cover the cart maths, reading products from Firebase data (including whole-number prices and missing fields) and a widget test that opens the shop and adds a product to the bag.

## Updating the screenshots

```bash
flutter test --update-goldens tool/screenshots_test.dart
```

This renders each screen at iPhone 14 size (390 × 844) and saves the images to `docs/screenshots`. Tests can't load images from the internet, so the products appear with their letter tiles instead of photos.

## What changed in version 1.1

The old version no longer built on a current Flutter SDK, and a few things were broken even on the version it was written for.

**Fixes**

- `main.dart` imported `../providers/product.dart`, a path outside `lib`, which stopped the app from compiling.
- The fonts were set in the theme but commented out in `pubspec.yaml`, so Lato was never actually used.
- The grid set `mainAxisExtent: 100`, which squashed every product tile to 100 pixels high.
- An empty database returns `null`, which crashed the product list. Whole-number prices such as `29` were stored as `int` and crashed it as well.
- If loading failed, the spinner kept turning forever. There is now an error message with a "Try again" button.
- Saving a product always closed the form, even when saving failed, and editing had no error handling at all.
- The image URL check only accepted links that end in `.png`, `.jpg` or `.jpeg`, which rejected most links from image hosts.
- Editing a product reset its favourite flag.
- Favourites and orders were only kept in memory, even with Firebase connected. Both are saved now.
- You could place an order with an empty bag.
- Deleting a product left it in the bag.
- Delete had no confirmation, and a failed delete crashed if the product had already gone.
- Release builds on Android had no internet permission, so images and Firebase would not have worked there.
- The default counter test from `flutter create` was still in place and always failed.
- Typos in the interface ("Hello Frind!", "the tem", "somthing").

**Upgrades**

- Migrated to null safety and Dart 3. Removed APIs that no longer exist (`FlatButton`, `accentColor`, `Scaffold.of(context).showSnackBar`, `errorColor`).
- Renamed the custom `Badge` widget to `CartBadge`, since Flutter now ships its own `Badge`.
- `http` 1.x, `provider` 6.1, `intl` 0.19, `flutter_lints` 4.
- Android build moved to the declarative Gradle plugin setup (AGP 8.7, Kotlin 2.1, Gradle 8.10). The web page now uses `flutter_bootstrap.js`.
- The Firebase URL is no longer hard-coded in three places. It is set once at build time.

**Design**

- A new look based on a printed shop catalogue: bottle green on a cool paper grey, with a brass accent for favourites and the bag count. Anton is used for prices and the logo, and Lato for everything else.
- The side drawer was replaced by a bottom navigation bar with Shop, Orders and Manage.
- Quantity stepper in the bag, total and checkout always visible, and empty screens that tell you what to do next.

## Ideas for later

- Sign-in with Firebase Authentication, so each user has their own favourites and orders
- Search and categories
- Uploading product photos instead of pasting links
- A dark theme

## Author

Muhammed Rishad, trainee software developer (Fachinformatiker für Anwendungsentwicklung) in Germany.
GitHub: [@muhammedrishadpe](https://github.com/muhammedrishadpe)
