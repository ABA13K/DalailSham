# Place Details Page — Redesign Handoff

## Context
- **Project:** Flutter app (`dali_alsham`), Material 3, Arabic + English (RTL for `ar`).
- **Target screen:** `lib/features/places/presentation/pages/place_details_page.dart`
- **Design source:** the screenshot must be attached for the coding AI (it is vision-based). This document lists every file that will likely need to change.
- **Run after changes:** `flutter gen-l10n` (for locale keys), then `flutter analyze` and `flutter test`.

> Important: the current `Place` model is built from **OpenStreetMap (Overpass)** and only has
> `id, name, nameAr, category, latitude, longitude, address, phone, website, openingHours, distanceMeters`.
> It does **not** have rating, review count, gallery images, description, email, amenities, or a nearby list.
> If the design shows those, the data model + data source must be extended first (see §4/§5), or the
> data must come from the Dalil Alsham API instead.

---

## 1. Main page (must edit)
- `lib/features/places/presentation/pages/place_details_page.dart`
  - Structure/section order, `CustomScrollView` + `SliverAppBar`/collapsing hero.
  - Quick actions (call / directions / website / chat), story button, photo dialog.
  - Insert the new sections in the order shown in the design.

## 2. Detail widgets (edit)
- `lib/features/places/presentation/widgets/place_profile_hero.dart` — cover image, avatar/logo, name, category/status/distance chips, overlaid controls (back, favorite, photo count).
- `lib/features/places/presentation/widgets/place_profile_body.dart` — body sections (contact card, distance, address, hours). Add description/amenities/restaurants/nearby sections here or in new widgets.
- `lib/features/places/presentation/widgets/place_logo_mark.dart` — circular logo/initial avatar styling.
- `lib/features/places/presentation/widgets/place_photo_view.dart` — full-screen photo view/dialog.
- `lib/features/places/presentation/widgets/category_info.dart` — category icon/gradient/label mapping (extend if the design adds icons or colors).
- `lib/features/places/presentation/widgets/company_profile.dart` — open/closed status logic used by badges.

## 3. New widgets to add (recommended, under `lib/features/places/presentation/widgets/`)
Create as needed by the design (or keep them inside `place_profile_body.dart`):
- `place_quick_actions.dart` — the row/grid of action buttons (icon + label).
- `place_gallery_strip.dart` — "More photos" horizontal thumbnail strip.
- `place_contact_card.dart` — phone / email / website / address rows with icons.
- `place_description.dart` — summary/description paragraph.
- `place_amenities.dart` — amenity chips/icons.
- `place_restaurants.dart` — restaurants section (if shown).
- `place_nearby_section.dart` — "Nearby places" cards.

## 4. Domain model + data (only if the design needs extra fields)
- `lib/features/places/domain/entities/place.dart` — add fields (rating, reviewsCount, description, imageUrls/gallery, email, amenities, etc.).
- `lib/features/places/data/models/place_model.dart` — parse the new JSON/Overpass fields.
- `lib/features/places/data/datasources/places_remote_datasource.dart` — populate new fields from Overpass tags (email, image, description).
- `lib/features/places/data/datasources/overpass_query.dart` — request extra tags if needed.
- `lib/features/places/domain/entities/place_category.dart` — add categories if the design introduces them.
- `lib/features/places/data/repositories/places_repository_impl.dart` — derived fields / image normalization / sorting.

## 5. "Nearby places" section
The design shows nearby places. Two options:
- **Recommended (OSM, reuses existing feature):** use `GetNearbyPlaces` with this place's lat/lng.
  - `lib/features/places/domain/usecases/get_nearby_places.dart` (exists)
  - `lib/features/places/domain/repositories/places_repository.dart` (exists)
  - `lib/di/injection.dart` (already registers `GetNearbyPlaces`)
  - Add a small cubit + `place_nearby_section.dart` under `places/presentation/`.
- **Alternative (Dalil service API `/services/{slug}/nearby`):** already implemented for the service profile at
  - `lib/features/services/domain/usecases/get_nearby_services.dart`
  - `lib/features/service_profile/presentation/cubit/service_nearby_cubit.dart`
  - `lib/features/service_profile/presentation/widgets/service_nearby_section.dart`
  - Requires a service `slug`, which `Place` does not have — only use if places are Dalil services.

## 6. Localization (AR/EN)
- `lib/l10n/app_en.arb` — add/rename English labels.
- `lib/l10n/app_ar.arb` — add/rename Arabic labels.
- Regenerate (do not hand-edit if possible):
  - `lib/l10n/generated/app_localizations.dart`
  - `lib/l10n/generated/app_localizations_en.dart`
  - `lib/l10n/generated/app_localizations_ar.dart`
- Config: `l10n.yaml` (only change if adding new options).

## 7. Theme / shared building blocks
- `lib/core/theme/app_theme.dart` — colors, typography, card/chip styles if the design changes them.
- `lib/core/widgets/centered_content.dart` — max-width content wrapper.
- `lib/core/widgets/shimmer.dart` — loading placeholders.
- `lib/core/utils/distance_formatter.dart` — distance label formatting (e.g. "3.2 كم").

## 8. Routing / navigation
- `lib/app/router.dart` — the `/place` route (`PlaceDetailsPage`) and any new routes (e.g. full gallery, "all restaurants", "all nearby").

## 9. Related screens to keep consistent
- `lib/features/places/presentation/pages/stories_page.dart` — uses the same `Place` + category styling.
- `lib/features/chat/presentation/pages/chat_page.dart` — opened from the details page, uses `Place`.
- `lib/features/places/presentation/pages/home_page.dart` — opens `/place`; pass new args if needed.
- `lib/features/places/presentation/widgets/place_stories_bar.dart` — uses `Place`.

## 10. Tests
- `test/responsive_test.dart` — already references `PlaceDetailsPage`; update if layout/keys change.
- Add `test/features/places/place_details_page_test.dart` (widget/golden tests) if the project expects tests.
- Update any `places` model/datasource tests if `Place`/`PlaceModel` changes.

---

## Existing API surface you can reuse in this page
- `Place` entity: `lib/features/places/domain/entities/place.dart`
- `PlaceModel`: `lib/features/places/data/models/place_model.dart`
- `CategoryInfo` (icon/gradient/label): `lib/features/places/presentation/widgets/category_info.dart`
- `PlaceLogoMark`: `lib/features/places/presentation/widgets/place_logo_mark.dart`
- `formatDistance`: `lib/core/utils/distance_formatter.dart`
- `CompanyProfile.openingStatus`: `lib/features/places/presentation/widgets/company_profile.dart`

## Suggested implementation order
1. Decide the data source for rating/gallery/description/nearby (extend `Place` or use Dalil API).
2. Extend `Place` + `PlaceModel` + datasource (if needed).
3. Add l10n keys (AR/EN) and run `flutter gen-l10n`.
4. Build the new widgets/hero/body.
5. Rewire `PlaceDetailsPage` and `router.dart`.
6. Update related screens (stories/chat/home) if the entity changed.
7. `flutter analyze` + `flutter test`.
