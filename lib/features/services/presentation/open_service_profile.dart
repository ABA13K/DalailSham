import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../domain/entities/service_summary.dart';
import 'service_photo_tag.dart';

/// Opens the profile of [service] when the listing gave it a slug. Listings
/// that only carry a name (no URL identifier) stay where they are.
///
/// [heroTag] is the tag the card's picture carries; the card passes its own so
/// the picture lands on the cover it came from, even when the same service is
/// listed more than once on one screen.
void openServiceProfile(
  BuildContext context,
  ServiceSummary service, {
  String? heroTag,
}) {
  final slug = service.slug;
  if (slug == null || slug.trim().isEmpty) return;
  final name = Uri.encodeComponent(service.name);
  context.push(
    '/service/${Uri.encodeComponent(slug)}?name=$name',
    extra: ServiceProfileRouteArgs(
      heroTag: heroTag ?? servicePhotoTag(slug),
      imageUrl: service.imageUrl,
      name: service.name,
    ),
  );
}
