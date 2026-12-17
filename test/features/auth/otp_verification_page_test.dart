import 'package:dali_alsham/core/error/result.dart';
import 'package:dali_alsham/core/settings/domain/locale_repository.dart';
import 'package:dali_alsham/core/settings/domain/token_repository.dart';
import 'package:dali_alsham/core/settings/presentation/locale_cubit.dart';
import 'package:dali_alsham/core/settings/presentation/token_cubit.dart';
import 'package:dali_alsham/features/auth/domain/entities/otp_challenge.dart';
import 'package:dali_alsham/features/auth/domain/entities/otp_verification.dart';
import 'package:dali_alsham/features/auth/domain/repositories/auth_repository.dart';
import 'package:dali_alsham/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:dali_alsham/features/auth/presentation/pages/otp_verification_page.dart';
import 'package:dali_alsham/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

class _MockTokenRepository extends Mock implements TokenRepository {}

class _MockLocaleRepository extends Mock implements LocaleRepository {}

const _challenge = OtpChallenge(
  mobile: '963995935986',
  purpose: OtpPurpose.register,
  expiresIn: 1,
  otpLength: 6,
  requiresOtp: true,
);

void main() {
  late _MockAuthRepository repository;
  late _MockTokenRepository tokenRepository;
  late _MockLocaleRepository localeRepository;
  late TokenCubit tokens;
  late LocaleCubit locale;
  late AuthCubit auth;

  setUpAll(() {
    registerFallbackValue(_challenge);
    registerFallbackValue(
      const OtpVerification(
        mobile: '963995935986',
        otp: '123456',
        purpose: OtpPurpose.register,
      ),
    );
  });

  setUp(() async {
    repository = _MockAuthRepository();
    tokenRepository = _MockTokenRepository();
    localeRepository = _MockLocaleRepository();
    tokens = TokenCubit(tokenRepository);
    locale = LocaleCubit(localeRepository);
    auth = AuthCubit(repository, tokens);

    when(() => localeRepository.getLocaleCode()).thenAnswer((_) async => 'en');
    when(() => localeRepository.saveLocaleCode(any())).thenAnswer((_) async {});
    await locale.load();
  });

  tearDown(() async {
    await auth.close();
    await tokens.close();
    await locale.close();
  });

  Widget app(OtpChallenge challenge) {
    final router = GoRouter(
      initialLocation: '/verify',
      routes: [
        GoRoute(
          path: '/verify',
          builder: (context, state) =>
              OtpVerificationPage(challenge: challenge),
        ),
        GoRoute(
          path: '/',
          builder: (context, state) => const SizedBox.shrink(),
        ),
      ],
    );
    addTearDown(router.dispose);
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: auth),
        BlocProvider.value(value: locale),
      ],
      child: MaterialApp.router(
        locale: locale.state,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        routerConfig: router,
      ),
    );
  }

  testWidgets('a wrong code never reports too many attempts', (tester) async {
    await tester.pumpWidget(app(_challenge.copyWith(localOtpCode: '123456')));
    await tester.pump(const Duration(seconds: 1));

    await tester.enterText(find.byType(TextField), '654321');
    await tester.pump();
    expect(find.text('Enter the full verification code'), findsOneWidget);
    expect(
      find.text('Too many resend attempts. Please try again later.'),
      findsNothing,
    );

    await tester.enterText(find.byType(TextField), '654322');
    await tester.pump();
    expect(find.text('Enter the full verification code'), findsOneWidget);
    expect(
      find.text('Too many resend attempts. Please try again later.'),
      findsNothing,
    );

    verifyNever(() => repository.verifyOtp(any()));
    verifyNever(
      () => repository.resendOtp(
        mobile: _challenge.mobile,
        purpose: _challenge.purpose,
        userId: null,
      ),
    );
  });

  testWidgets('resending is limited to two successful attempts', (
    tester,
  ) async {
    when(
      () => repository.resendOtp(
        mobile: _challenge.mobile,
        purpose: _challenge.purpose,
        userId: null,
      ),
    ).thenAnswer((_) async => Success(_challenge));
    when(
      () => repository.sendOtpSms(any()),
    ).thenAnswer((_) async => const Success<String?>('123456'));

    await tester.pumpWidget(app(_challenge.copyWith(localOtpCode: '123456')));
    await tester.pump(const Duration(seconds: 1));

    Future<void> resend() async {
      await tester.tap(find.byKey(const ValueKey('otp-resend')));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 1));
    }

    await resend();
    await resend();

    verify(
      () => repository.resendOtp(
        mobile: _challenge.mobile,
        purpose: _challenge.purpose,
        userId: null,
      ),
    ).called(2);
    verify(() => repository.sendOtpSms(any())).called(2);

    await tester.tap(find.byKey(const ValueKey('otp-resend')));
    await tester.pumpAndSettle();

    expect(
      find.text('Too many resend attempts. Please try again later.'),
      findsOneWidget,
    );
    verifyNoMoreInteractions(repository);
  });
}
