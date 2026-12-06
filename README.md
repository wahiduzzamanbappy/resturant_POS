# Restaurant POS

Flutter conversion of the supplied supershop application. The original package name and platform project identifiers are retained for compatibility. The retail UI and in-memory store were replaced; this is not a migration of existing business records.

## Run
Install Flutter with Dart 3.6 or newer and the SDK for your target platform. From this directory:

```sh
flutter doctor
flutter pub get
dart format lib test
flutter analyze
flutter test
flutter run -d chrome
```

The supplied Android project lacks Gradle wrapper scripts and JAR. If Android tooling does not regenerate them, back up your project and run `flutter create --platforms=android .` before building; review generated Android configuration and configure a real application ID/signing for release. Platform builds require their respective SDKs. Dependency lockfile was removed to allow resolution of the new dependency; commit the regenerated lockfile after validation.

## Workflow
Create order (dine-in, takeaway or delivery), choose menu items, set a discount/note, send to kitchen, mark ready, collect payment, and print/reprint the receipt. Tables view resumes open orders. Menu screen changes names, prices and available portions. Stock is reserved when adding items, released when removing or cancelling drafts, and remains consumed after payment. Prices are captured on order lines. Sales tab lists paid orders and totals. Settings changes restaurant name and default VAT for new orders. VAT starts at zero: configure the applicable rate yourself.

## Audit and changes
- Original store used subtotal before discount for VAT while the PDF used subtotal after discount. One integer-minor-unit calculation now serves both UI and PDF.
- Original checkout cleared cart after printing without recording a sale or deducting inventory. Orders now persist locally, payment is recorded before printing, and repeat payment is blocked.
- Original cart allowed unlimited quantity and excessive discounts; new draft operations reserve available portions and validate discounts and payments.
- Original product references were mutable; new order lines snapshot prices/names.
- Original widget test was the Flutter counter template; replaced with POS and business-rule tests.
- Original mobile POS fixed 420-pixel cart height; replaced with responsive split layout and scrollable cart.
- Removed retail supplier/loyalty screens from the active application; not implemented as restaurant ingredient purchasing or CRM.

## Limits and verification
Source inspection and archive integrity checks only. Flutter/Dart SDK unavailable in the execution environment, so analyzer, tests, dependency resolution, UI rendering and platform builds were not executed. Do not treat this as production-certified or a compiled APK. Sample menu and 12 tables are assumptions. Local SharedPreferences storage is appropriate for a prototype, not durable accounting: use transactional database, backups and authentication before live operation. No multi-terminal synchronization, ingredient recipes, refunds, post-kitchen voids, audit roles, payment gateway or certified fiscal invoice integration. Card/bKash/Nagad selections record payments collected externally. PDF printing requires OS/browser printer support and testing. Paid records are not editable from the UI.

## Version 2 — Restaurant setup and printing
Open **Setup** to enter restaurant name, address, phone, receipt footer and default VAT. Choose 58 or 80 mm paper, system PDF or Android Bluetooth, and automatic printing after payment. Paid orders retain the restaurant profile at checkout (older v1 orders retain only the original name). PDF uses a 297 mm page height and can paginate; actual roll cutting depends on the printer driver. Built-in PDF fonts and Bluetooth text mode have limited character support; use ASCII/English for reliable results. No Bangla font or raster printing is included.

For Android Classic Bluetooth SPP ESC/POS: pair the printer in Android settings, grant Nearby Devices permission if requested, open Setup, select the paired printer, choose Bluetooth and the paper size, then run a test print. BLE-only, proprietary protocols, iOS Bluetooth and desktop/web direct Bluetooth are not supported. System PDF remains available on supported platforms. A successful send is not proof of physical printing. Printer-specific column widths, connection behavior and print quality require hardware testing. Reprint from Sales without charging again. Use the PDF option on an open paid order or kitchen ticket if Bluetooth fails.

Quick billing: create an order, select menu items or use Manual / custom item to enter a name, unit price and quantity without creating stock. Click Quick bill / collect payment to skip the kitchen, or send to kitchen as before. Custom lines do not alter menu stock.

**Android regeneration caution:** If you regenerate missing Gradle wrapper files using Flutter tooling, preserve and reapply the custom MainActivity.kt and Bluetooth manifest permissions. Verify the package namespace matches MainActivity. Android SDK 31+ compilation is required for the Bluetooth permission API. Source only; Flutter and hardware tests were not run. Test cases added for custom billing, receipt branding, settings persistence and ESC/POS payload. Do not use for live accounting without end-to-end testing and durable storage.

## MISE / POS visual refresh (v3)
Forest green, warm ivory and copper-inspired design; responsive sidebar on wide screens, bottom navigation on smaller screens, menu cards, emphasized payable total and live sample receipt preview in Setup. Existing storage, billing and printer implementations are retained. Flutter SDK and physical printers are required to validate the build and printing. Design uses built-in Material icons, no external image or font assets.
