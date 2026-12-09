import 'package:dali_alsham/features/service_profile/presentation/widgets/service_profile_shared.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('a photo keeps the listing picture under the full one', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 200,
            height: 200,
            child: ServicePhoto(
              url: 'https://images.test/main.jpg',
              fallbackUrl: 'https://images.test/card.jpg',
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    final urls = tester
        .widgetList<Image>(find.byType(Image))
        .map((image) => (image.image as NetworkImage).url)
        .toList();

    expect(urls, contains('https://images.test/card.jpg'));
    expect(urls, contains('https://images.test/main.jpg'));
  });

  testWidgets('a photo without a fallback stays a single picture', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 200,
            height: 200,
            child: ServicePhoto(url: 'https://images.test/main.jpg'),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.byType(Image), findsOneWidget);
  });
}
