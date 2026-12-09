/// The Hero tag a service picture carries from the card that was tapped to the
/// cover of its profile, or null when the service has no URL identifier to
/// pair the two by.
///
/// The surface is part of the tag because the same service can be listed more
/// than once on one screen (the feed under two rails, for instance), and Flutter
/// refuses two heroes with one tag inside a route.
String? servicePhotoTag(String? slug, {String surface = 'card'}) {
  final value = slug?.trim();
  if (value == null || value.isEmpty) return null;
  return 'service-photo-$surface-$value';
}

/// What a listing hands the profile it opens: the picture to fly and the tag it
/// flies under, plus the name to show until the record arrives.
class ServiceProfileRouteArgs {
  const ServiceProfileRouteArgs({this.heroTag, this.imageUrl, this.name});

  final String? heroTag;
  final String? imageUrl;
  final String? name;
}
