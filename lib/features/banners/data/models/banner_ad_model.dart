import 'package:dali_alsham/core/network/remote_image.dart';
import 'package:dali_alsham/features/banners/domain/entities/banner_ad.dart';

/// JSON/DTO representation of [BannerAd].
class BannerAdModel extends BannerAd {
  const BannerAdModel({required super.id, required super.text, super.imageUrl});

  factory BannerAdModel.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final rawText = json['text'];
    if (id is! num || (rawText != null && rawText is! String)) {
      throw const FormatException('Invalid banner payload');
    }
    final text = (rawText as String?)?.trim() ?? '';
    final imageUrl = normalizeRemoteImageUrl(json['image']);
    // A banner needs a picture or a caption; one with neither is unusable.
    if (text.isEmpty && imageUrl == null) {
      throw const FormatException('Invalid banner payload');
    }

    return BannerAdModel(id: id.toInt(), text: text, imageUrl: imageUrl);
  }
}
