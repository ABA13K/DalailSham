import 'package:dali_alsham/core/icons/app_icons.dart';
import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/service_detail.dart';
import 'service_gallery_strip.dart';
import 'service_profile_shared.dart';

/// The gradient that keeps the cover's title and back arrow readable.
const _coverScrim = BoxDecoration(
  gradient: LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0x66000000), Color(0x00000000), Color(0x99000000)],
    stops: [0, 0.35, 1],
  ),
);

/// Flies the picture the card already had loaded, so the cover's own photo —
/// which may be a different, still-loading URL — does not pop in mid-flight.
Widget _flightShuttle(
  BuildContext flightContext,
  Animation<double> animation,
  HeroFlightDirection direction,
  BuildContext fromContext,
  BuildContext toContext,
) {
  final hero = switch (direction) {
    HeroFlightDirection.push => fromContext.widget as Hero,
    HeroFlightDirection.pop => toContext.widget as Hero,
  };
  return hero.child;
}

/// The cover of a service profile: the main photo, plus a small vertical rail
/// of the service's other pictures on the trailing edge, which opens the
/// gallery at the tapped image.
class ServiceHero extends StatelessWidget {
  const ServiceHero({
    super.key,
    required this.detail,
    required this.images,
    this.heroTag,
    this.fallbackUrl,
  });

  final ServiceDetail detail;
  final List<String> images;

  /// The tag the listing's picture flew under; without one the cover simply
  /// appears.
  final String? heroTag;

  /// The picture the listing had, kept under the full photo until it loads.
  final String? fallbackUrl;

  /// How many small pictures the rail shows before it folds the rest into a
  /// single "+N" tile.
  static const int railLimit = 2;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final thumbs = images.take(railLimit).toList();
    final extra = images.length - thumbs.length;
    final tag = heroTag;
    final main = detail.mainImage ?? fallbackUrl;
    // Tapping the cover opens the picture on its own, then the rest after it.
    final allImages = <String>[?main, ...images.where((url) => url != main)];
    final photo = ServicePhoto(
      url: detail.mainImage,
      fallbackUrl: fallbackUrl,
      icon: AppIcons.storefront_rounded,
    );
    final cover = main == null
        ? photo
        : Semantics(
            button: true,
            label: l10n.viewPhoto,
            child: GestureDetector(
              key: const ValueKey('service-hero-photo'),
              behavior: HitTestBehavior.opaque,
              onTap: () => showServiceGalleryViewer(context, images: allImages),
              child: photo,
            ),
          );

    return Stack(
      fit: StackFit.expand,
      children: [
        if (tag == null)
          cover
        else
          Hero(tag: tag, flightShuttleBuilder: _flightShuttle, child: cover),
        // The scrim is only paint; taps belong to the picture underneath.
        const IgnorePointer(child: DecoratedBox(decoration: _coverScrim)),
        if (thumbs.isNotEmpty || extra > 0)
          PositionedDirectional(
            end: 10,
            bottom: 40,
            child: _HeroRail(images: images, thumbs: thumbs, extra: extra),
          ),
      ],
    );
  }
}

/// The cover shown until the record arrives: the picture the listing already
/// handed over, under the same scrim and the same Hero tag, so the picture has
/// somewhere to land and can fly in from the card that was tapped.
class ServiceHeroPlaceholder extends StatelessWidget {
  const ServiceHeroPlaceholder({super.key, this.imageUrl, this.heroTag});

  final String? imageUrl;
  final String? heroTag;

  @override
  Widget build(BuildContext context) {
    final tag = heroTag;
    final photo = ServicePhoto(
      url: imageUrl,
      icon: AppIcons.storefront_rounded,
    );

    return Stack(
      fit: StackFit.expand,
      children: [
        if (tag == null)
          photo
        else
          Hero(tag: tag, flightShuttleBuilder: _flightShuttle, child: photo),
        // The scrim is only paint; taps belong to the picture underneath.
        const IgnorePointer(child: DecoratedBox(decoration: _coverScrim)),
      ],
    );
  }
}

class _HeroRail extends StatelessWidget {
  const _HeroRail({
    required this.images,
    required this.thumbs,
    required this.extra,
  });

  final List<String> images;
  final List<String> thumbs;
  final int extra;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey('service-hero-rail'),
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .78),
        borderRadius: BorderRadius.circular(30),
        boxShadow: [BoxShadow(
          color: Colors.black.withValues(alpha: .18),
          blurRadius: 12, offset: const Offset(0, 4),
        )],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var index = 0; index < thumbs.length; index++)
            _HeroThumb(url: thumbs[index], index: index, images: images),
          if (extra > 0)
            _HeroMore(count: extra, index: thumbs.length, images: images),
        ],
      ),
    );
  }
}

class _HeroThumb extends StatelessWidget {
  const _HeroThumb({
    required this.url,
    required this.index,
    required this.images,
  });

  final String url;
  final int index;
  final List<String> images;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Semantics(
      button: true,
      label: '${l10n.viewPhoto}, ${l10n.galleryPosition(index + 1, images.length)}',
      child: GestureDetector(
        key: ValueKey('hero-photo-$index'),
        behavior: HitTestBehavior.opaque,
        onTap: () => showServiceGalleryViewer(
          context, images: images, initialIndex: index,
        ),
        child: SizedBox.square(
          dimension: 44,
          child: Center(
            child: Container(
              width: 38, height: 38,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
              ),
              child: ServicePhoto(url: url, icon: AppIcons.photo_rounded),
            ),
          ),
        ),
      ),
    );
  }
}

class _HeroMore extends StatelessWidget {
  const _HeroMore({
    required this.count,
    required this.index,
    required this.images,
  });

  final int count;
  final int index;
  final List<String> images;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Semantics(
      button: true,
      label: '${l10n.viewPhoto}, ${l10n.photosCount(count)}',
      child: GestureDetector(
        key: const ValueKey('hero-photo-more'),
        behavior: HitTestBehavior.opaque,
        onTap: () => showServiceGalleryViewer(
          context, images: images, initialIndex: index,
        ),
        child: SizedBox.square(
          dimension: 44,
          child: Center(
            child: Container(
              width: 38, height: 38,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ServicePhoto(url: images[index], icon: AppIcons.photo_rounded),
                  ColoredBox(color: Colors.black.withValues(alpha: .62)),
                  Center(child: Text(
                    '+$count',
                    maxLines: 1,
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 11),
                  )),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
