import 'package:dali_alsham/core/error/failures.dart';
import 'package:dali_alsham/core/error/result.dart';
import 'package:dali_alsham/di/injection.dart';
import 'package:dali_alsham/features/events/domain/entities/week_event.dart';
import 'package:dali_alsham/features/events/domain/repositories/event_repository.dart';
import 'package:dali_alsham/features/events/presentation/widgets/week_events_carousel.dart';
import 'package:dali_alsham/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _EventsRepository implements EventRepository {
  Result<WeekEventPage> result = const Success(WeekEventPage(
    events: [], hasMore: false, total: 0,
  ));
  int calls = 0;

  @override
  Future<Result<WeekEventPage>> list({
    int page = 1, int perPage = 20, required String locale,
  }) async {
    calls++;
    return result;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late _EventsRepository repository;

  setUp(() {
    repository = _EventsRepository();
    getIt.registerSingleton<EventRepository>(repository);
  });

  tearDown(() async => getIt.unregister<EventRepository>());

  Widget app({Locale locale = const Locale('en'), double textScale = 1, bool reduceMotion = false, double topSpace = 0}) =>
      MaterialApp(
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(textScale),
            disableAnimations: reduceMotion,
          ),
          child: child!,
        ),
        home: Scaffold(
          body: SingleChildScrollView(
            key: const ValueKey('events-test-scroll'),
            child: Column(children: [
              SizedBox(height: topSpace),
              const WeekEventsCarousel(),
            ]),
          ),
        ),
      );

  testWidgets('shows an empty state when there are no events', (tester) async {
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    expect(find.text('No events this week. Check back soon.'), findsOneWidget);
  });

  testWidgets('offers retry after a failure', (tester) async {
    repository.result = const FailureResult(ServerFailure());
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    expect(find.text('Something went wrong while loading events'), findsOneWidget);
    repository.result = const Success(WeekEventPage(events: [], hasMore: false, total: 0));
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(repository.calls, 2);
    expect(find.text('No events this week. Check back soon.'), findsOneWidget);
  });

  testWidgets('fireworks play briefly without blocking the booking button', (tester) async {
    repository.result = Success(WeekEventPage(events: [
      WeekEvent(id: 10, title: 'Concert', startsAt: DateTime(2026, 12, 8),
          endsAt: DateTime(2026, 12, 8, 23), acceptsBookings: true,
          remainingBookingSlots: 5),
    ], hasMore: false, total: 1));
    await tester.pumpWidget(app());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byKey(const ValueKey('event-fireworks')), findsOneWidget);
    expect(find.byKey(const ValueKey('event-card-shine')), findsOneWidget);
    final button = tester.widget<FilledButton>(find.byKey(const ValueKey('week-event-book-10')));
    expect(button.onPressed, isNotNull);
    await tester.pump(const Duration(seconds: 3));
    await tester.pump();
    expect(find.byKey(const ValueKey('event-fireworks')), findsNothing);
    expect(find.byKey(const ValueKey('event-card-shine')), findsNothing);
  });

  testWidgets('fireworks wait for visibility and replay after scrolling back', (tester) async {
    repository.result = Success(WeekEventPage(events: [
      WeekEvent(id: 12, title: 'Festival', startsAt: DateTime(2026, 12, 8),
          endsAt: DateTime(2026, 12, 8, 23)),
    ], hasMore: false, total: 1));
    await tester.pumpWidget(app(topSpace: 1200));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('event-fireworks')), findsNothing);

    final scroll = find.byKey(const ValueKey('events-test-scroll'));
    await tester.drag(scroll, const Offset(0, -1100));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byKey(const ValueKey('event-fireworks')), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('event-fireworks')), findsNothing);

    await tester.drag(scroll, const Offset(0, 1100));
    await tester.pumpAndSettle();
    await tester.drag(scroll, const Offset(0, -1100));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byKey(const ValueKey('event-fireworks')), findsOneWidget);
  });

  testWidgets('fireworks respect reduced-motion settings', (tester) async {
    repository.result = Success(WeekEventPage(events: [
      WeekEvent(id: 11, title: 'Concert', startsAt: DateTime(2026, 12, 8),
          endsAt: DateTime(2026, 12, 8, 23)),
    ], hasMore: false, total: 1));
    await tester.pumpWidget(app(reduceMotion: true));
    await tester.pumpAndSettle();
    expect(find.text('Concert'), findsOneWidget);
    expect(find.byKey(const ValueKey('event-fireworks')), findsNothing);
    expect(find.byKey(const ValueKey('event-card-shine')), findsNothing);
  });

  testWidgets('renders Arabic event and accessible booking at larger text size', (tester) async {
    repository.result = Success(WeekEventPage(events: [
      WeekEvent(id: 7, title: 'حفلة موسيقية', startsAt: DateTime(2026, 12, 8),
          endsAt: DateTime(2026, 12, 8, 23), acceptsBookings: true,
          remainingBookingSlots: 5),
    ], hasMore: false, total: 1));
    await tester.pumpWidget(app(locale: const Locale('ar'), textScale: 1.5));
    await tester.pumpAndSettle();
    expect(find.text('حفلة موسيقية'), findsOneWidget);
    final button = tester.widget<FilledButton>(find.byKey(const ValueKey('week-event-book-7')));
    expect(button.onPressed, isNotNull);
    expect(tester.takeException(), isNull);
  });
  testWidgets('long event content fits a narrow screen with large text', (tester) async {
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    repository.result = Success(WeekEventPage(events: [
      WeekEvent(
        id: 8,
        title: 'أمسية موسيقية رائعة في قلب مدينة دمشق القديمة',
        startsAt: DateTime(2026, 12, 8, 18),
        endsAt: DateTime(2026, 12, 8, 23),
        price: 50000,
        service: const WeekEventService(id: 1, name: 'مكان طويل الاسم في دمشق القديمة'),
        acceptsBookings: true,
        remainingBookingSlots: 5,
      ),
    ], hasMore: false, total: 1));
    await tester.pumpWidget(app(locale: const Locale('ar'), textScale: 2));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('week-event-8')), findsOneWidget);
    expect(find.byKey(const ValueKey('week-event-book-8')), findsOneWidget);
    final price = find.byKey(const ValueKey('week-event-price-8'));
    expect(price, findsOneWidget);
    expect(tester.getTopLeft(price).dy,
        greaterThan(tester.getTopLeft(find.text('أمسية موسيقية رائعة في قلب مدينة دمشق القديمة')).dy));
    expect(tester.takeException(), isNull);
  });

}
