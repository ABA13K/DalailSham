import 'package:equatable/equatable.dart';

/// Promotional banner served by the Dalil Dimashq API.
///
/// A banner can be a picture only: the backend stores uploaded artwork with no
/// caption, so [text] is empty for those and the image carries the message.
class BannerAd extends Equatable {
  const BannerAd({required this.id, this.text = '', this.imageUrl});

  final int id;
  final String text;
  final String? imageUrl;

  @override
  List<Object?> get props => [id, text, imageUrl];
}
