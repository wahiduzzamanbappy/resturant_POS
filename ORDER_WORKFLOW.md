# Order lifecycle update
- Draft cancellation requires reason in UI, releases reserved menu stock, clears selected order after save, retains ID and audit fields.
- Preparing/Ready cancellation does not automatically restock food; persistent local Kitchen alert requires acknowledgement.
- Full refund records a manually completed refund only, with reason, amount, original payment method and timestamp; no payment gateway, partial refunds, user authentication or manager approval system.
- Gross sales retain original sale date; refunds use actual refund date; net = gross minus refunds. Cancelled orders are excluded.
- Order History includes search, status filter and expandable details.
- Existing storage key retained; older orders may have no cancellation audit fields.
- Kitchen/Menu undefined s and sidebar invalid icon fixed.
- Flutter SDK unavailable in build environment; tests added but not executed. Run flutter pub get, dart format lib test, flutter analyze, flutter test and flutter run locally.
