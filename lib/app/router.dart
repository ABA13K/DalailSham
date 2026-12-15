import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../core/widgets/radial_reveal.dart';
import '../features/chat/presentation/pages/chat_page.dart';
import '../features/auth/domain/entities/otp_challenge.dart';
import '../features/auth/presentation/pages/forgot_password_page.dart';
import '../features/auth/presentation/pages/login_page.dart';
import '../features/auth/presentation/pages/otp_verification_page.dart';
import '../features/auth/presentation/pages/register_page.dart';
import '../features/auth/presentation/pages/reset_password_page.dart';
import '../features/onboarding/domain/onboarding_repository.dart';
import '../features/onboarding/presentation/onboarding_page.dart';
import '../features/conversations/presentation/pages/conversation_page.dart';
import '../features/conversations/presentation/pages/conversations_page.dart';
import '../features/dev/presentation/pages/icon_browser_page.dart';
import '../features/info/presentation/pages/info_pages.dart';
import '../features/events/presentation/pages/my_event_bookings_page.dart';
import '../features/notifications/presentation/pages/notifications_page.dart';
import '../features/categories/presentation/pages/categories_page.dart';
import '../features/places/domain/entities/place.dart';
import '../features/places/presentation/pages/home_page.dart';
import '../features/places/presentation/pages/place_details_page.dart';
import '../features/places/presentation/pages/stories_page.dart';
import '../features/profile/presentation/pages/change_password_page.dart';
import '../features/profile/presentation/pages/profile_page.dart';
import '../features/regions/presentation/pages/regions_page.dart';
import '../features/service_profile/presentation/pages/my_reviews_page.dart';
import '../features/service_profile/presentation/pages/service_profile_page.dart';
import '../features/services/domain/entities/service_scope.dart';
import '../features/services/presentation/service_photo_tag.dart';
import '../features/services/presentation/pages/services_page.dart';
import '../features/services/presentation/pages/services_search_page.dart';
import '../features/stories/presentation/pages/service_story_list_page.dart';
import '../features/stories/presentation/pages/service_stories_page.dart';
import '../features/vendor/presentation/pages/vendor_join_page.dart';
import '../features/vendor/presentation/pages/vendor_amenity_form_page.dart';
import '../features/vendor/presentation/pages/vendor_amenities_page.dart';
import '../features/vendor/presentation/pages/vendor_contact_form_page.dart';
import '../features/vendor/presentation/pages/vendor_contacts_page.dart';
import '../features/vendor/presentation/pages/vendor_images_page.dart';
import '../features/vendor/presentation/pages/vendor_password_page.dart';
import '../features/vendor/presentation/pages/vendor_product_form_page.dart';
import '../features/vendor/presentation/pages/vendor_products_page.dart';
import '../features/vendor/presentation/pages/vendor_page.dart';
import '../features/vendor/presentation/pages/vendor_service_page.dart';
import '../features/vendor/presentation/pages/vendor_working_hours_page.dart';
import '../features/vendor/domain/entities/vendor_event.dart';
import '../features/vendor/presentation/pages/vendor_event_form_page.dart';
import '../features/vendor/presentation/pages/vendor_events_page.dart';
import '../features/vendor/presentation/pages/vendor_event_bookings_page.dart';
import '../features/vendor/presentation/pages/vendor_story_form_page.dart';
import '../features/service_chat/presentation/pages/service_chat_conversations_page.dart';
import '../features/service_chat/presentation/pages/service_chat_page.dart';
import '../features/service_chat/presentation/pages/vendor_service_chat_conversations_page.dart';
import '../features/service_chat/presentation/pages/vendor_service_chat_page.dart';
import '../l10n/generated/app_localizations.dart';
import 'app_bottom_bar.dart';
import 'app_drawer.dart';
import 'splash_page.dart';

/// App navigation graph. Every screen past the splash/onboarding carries the
/// bottom bar: the shell wraps the whole app, so the bar is present on the
/// listings, the profiles, the chats and the forms alike.
GoRouter createRouter({required OnboardingRepository onboarding}) => GoRouter(
  initialLocation: '/splash',
  routes: [
    GoRoute(
      path: '/splash',
      name: 'splash',
      builder: (context, state) => SplashPage(onboarding: onboarding),
    ),
    GoRoute(
      path: '/onboarding',
      name: 'onboarding',
      builder: (context, state) => OnboardingPage(repository: onboarding),
    ),
    ShellRoute(
      builder: (context, state, child) {
        final path = state.uri.path;
        // The browsing screens carry the bar; details, chats and forms use the
        // whole screen instead.
        final showsBar = _showsBottomBar(path);
        return Scaffold(
          // The drawer belongs to the shell, so it slides over the whole
          // screen — the blue bar included — instead of stopping above it.
          drawer: showsBar ? const AppDrawer() : null,
          body: showsBar
              ? Builder(
                  builder: (context) => AppShellDrawer(
                    openDrawer: () => Scaffold.of(context).openDrawer(),
                    child: child,
                  ),
                )
              : child,
          bottomNavigationBar: showsBar
              ? AppBottomBar(
                  currentIndex: _barIndexFor(path),
                  onItemSelected: (index) => _goFromBar(context, index),
                )
              : null,
        );
      },
      routes: [
        // The five destinations the bar switches between live in their own
        // branches, so moving from one to another keeps the page — and the
        // data it already fetched — alive instead of rebuilding it each time.
        StatefulShellRoute.indexedStack(
          builder: (context, state, navigationShell) => navigationShell,
          branches: [
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/',
                  name: 'home',
                  builder: (context, state) => const HomePage(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/categories',
                  name: 'categories',
                  builder: (context, state) => const CategoriesPage(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/favorites',
                  name: 'favorites',
                  builder: (context, state) => ServicesPage(
                    scope: ServiceScope.favorites,
                    title: AppLocalizations.of(context).favoritesTitle,
                  ),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/chat/conversations',
                  name: 'conversations',
                  builder: (context, state) => const ConversationsPage(),
                  routes: [
                    GoRoute(
                      path: ':id',
                      name: 'conversation',
                      builder: (context, state) => ConversationPage(
                        id: int.tryParse(state.pathParameters['id'] ?? '') ?? 0,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/profile',
                  name: 'profile',
                  builder: (context, state) => const ProfilePage(),
                  routes: [
                    GoRoute(
                      path: 'reviews',
                      name: 'my-reviews',
                      builder: (context, state) => const MyReviewsPage(),
                    ),
                    GoRoute(
                      path: 'password',
                      name: 'change-password',
                      builder: (context, state) => const ChangePasswordPage(),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
        GoRoute(
          path: '/regions',
          name: 'regions',
          builder: (context, state) => const RegionsPage(),
        ),
        GoRoute(
          path: '/search',
          name: 'search',
          builder: (context, state) {
            final extra = state.extra;
            return ServicesSearchPage(
              initialQuery: extra is String
                  ? extra
                  : (state.uri.queryParameters['q'] ?? ''),
            );
          },
        ),
        GoRoute(
          path: '/login',
          name: 'login',
          builder: (context, state) => const LoginPage(),
        ),
        GoRoute(
          path: '/register',
          name: 'register',
          builder: (context, state) => const RegisterPage(),
        ),
        GoRoute(
          path: '/forgot-password',
          name: 'forgot-password',
          builder: (context, state) => const ForgotPasswordPage(),
        ),
        GoRoute(
          path: '/verify-otp',
          name: 'verify-otp',
          builder: (context, state) {
            final extra = state.extra;
            final challenge = extra is OtpChallenge
                ? extra
                : const OtpChallenge(
                    mobile: '',
                    purpose: '',
                    expiresIn: 300,
                    otpLength: 6,
                    requiresOtp: true,
                  );
            return OtpVerificationPage(challenge: challenge);
          },
        ),
        GoRoute(
          path: '/reset-password',
          name: 'reset-password',
          builder: (context, state) {
            final extra = state.extra;
            final args = extra is ResetPasswordArgs
                ? extra
                : const ResetPasswordArgs(mobile: '', otp: '');
            return ResetPasswordPage(args: args);
          },
        ),
        GoRoute(
          path: '/vendor/join-request',
          name: 'vendor-join-request',
          builder: (context, state) => const VendorJoinPage(),
        ),
        GoRoute(
          path: '/vendor',
          name: 'vendor',
          builder: (context, state) => const VendorPage(),
        ),
        GoRoute(
          path: '/vendor/service',
          name: 'vendor-service',
          builder: (context, state) => const VendorServicePage(),
        ),
        GoRoute(
          path: '/vendor/contacts',
          name: 'vendor-contacts',
          builder: (context, state) => const VendorContactsPage(),
        ),
        GoRoute(
          path: '/vendor/images',
          name: 'vendor-images',
          builder: (context, state) => const VendorImagesPage(),
        ),
        GoRoute(
          path: '/vendor/products',
          name: 'vendor-products',
          builder: (context, state) => const VendorProductsPage(),
        ),
        GoRoute(
          path: '/vendor/amenities',
          name: 'vendor-amenities',
          builder: (context, state) => const VendorAmenitiesPage(),
        ),
        GoRoute(
          path: '/vendor/working-hours',
          name: 'vendor-working-hours',
          builder: (context, state) => const VendorWorkingHoursPage(),
        ),
        GoRoute(
          path: '/vendor/events',
          name: 'vendor-events',
          builder: (context, state) => const VendorEventsPage(),
          routes: [
            GoRoute(
              path: 'form',
              name: 'vendor-event-form',
              builder: (context, state) {
                final event = state.extra;
                return VendorEventFormPage(
                  event: event is VendorEvent ? event : null,
                );
              },
            ),
            GoRoute(
              path: 'bookings',
              name: 'vendor-event-bookings',
              builder: (context, state) {
                final event = state.extra;
                if (event is! VendorEvent) return const VendorEventsPage();
                return VendorEventBookingsPage(
                  eventId: event.id,
                  eventTitle: event.title,
                );
              },
            ),
          ],
        ),
        GoRoute(
          path: '/vendor/service/password',
          name: 'vendor-change-password',
          builder: (context, state) => const VendorPasswordPage(),
        ),
        GoRoute(
          path: '/vendor/products/form',
          name: 'vendor-product-form',
          builder: (context, state) {
            final args = state.extra;
            // Deep link without the cubit to write through: go back home.
            if (args is! VendorProductFormArgs) return const HomePage();
            return VendorProductFormPage(args: args);
          },
        ),
        GoRoute(
          path: '/vendor/contacts/form',
          name: 'vendor-contact-form',
          builder: (context, state) {
            final args = state.extra;
            // Deep link without the cubit to write through: go back home.
            if (args is! VendorContactFormArgs) return const HomePage();
            return VendorContactFormPage(args: args);
          },
        ),
        GoRoute(
          path: '/vendor/story',
          name: 'vendor-story',
          builder: (context, state) => const VendorStoryFormPage(),
        ),
        GoRoute(
          path: '/vendor/amenities/form',
          name: 'vendor-amenity-form',
          builder: (context, state) {
            final args = state.extra;
            // Deep link without the cubit to write through: go back home.
            if (args is! VendorAmenityFormArgs) return const HomePage();
            return VendorAmenityFormPage(args: args);
          },
        ),
        GoRoute(
          path: '/notifications',
          name: 'notifications',
          builder: (context, state) => const NotificationsPage(),
        ),
        GoRoute(
          path: '/events/bookings',
          name: 'my-event-bookings',
          builder: (context, state) => const MyEventBookingsPage(),
        ),
        GoRoute(
          path: '/about',
          name: 'about',
          builder: (context, state) => const AboutPage(),
        ),
        GoRoute(
          path: '/privacy',
          name: 'privacy',
          builder: (context, state) => const PrivacyPage(),
        ),
        GoRoute(
          path: '/terms',
          name: 'terms',
          builder: (context, state) => const TermsPage(),
        ),
        GoRoute(
          path: '/dev/icons',
          name: 'dev-icons',
          builder: (context, state) => const IconBrowserPage(),
        ),
        GoRoute(
          path: '/service-chat',
          name: 'service-chat',
          builder: (context, state) => const ServiceChatConversationsPage(),
        ),
        GoRoute(
          path: '/service-chat/:id',
          name: 'service-chat-conversation',
          builder: (context, state) {
            final args = state.extra;
            return ServiceChatPage(
              conversationId:
                  int.tryParse(state.pathParameters['id'] ?? '') ?? 0,
              title: args is ServiceChatRouteArgs ? args.title : '',
              slug: args is ServiceChatRouteArgs ? args.slug : null,
            );
          },
        ),
        GoRoute(
          path: '/vendor/service-chat',
          name: 'vendor-service-chat',
          builder: (context, state) =>
              const VendorServiceChatConversationsPage(),
        ),
        GoRoute(
          path: '/vendor/service-chat/:id',
          name: 'vendor-service-chat-conversation',
          builder: (context, state) {
            final args = state.extra;
            return VendorServiceChatPage(
              conversationId:
                  int.tryParse(state.pathParameters['id'] ?? '') ?? 0,
              title: args is VendorServiceChatRouteArgs ? args.userName : '',
            );
          },
        ),
        GoRoute(
          path: '/service/:slug',
          name: 'service-profile',
          pageBuilder: (context, state) {
            final extra = state.extra;
            final args = extra is ServiceProfileRouteArgs ? extra : null;
            // A plain fade under the picture: the layout does not slide while
            // the photo is flying, so the two motions do not fight.
            return CustomTransitionPage<Object?>(
              key: state.pageKey,
              transitionDuration: const Duration(milliseconds: 380),
              reverseTransitionDuration: const Duration(milliseconds: 300),
              transitionsBuilder:
                  (context, animation, secondaryAnimation, child) =>
                      FadeTransition(opacity: animation, child: child),
              child: ServiceProfilePage(
                slug: state.pathParameters['slug']!,
                initialName: args?.name ?? state.uri.queryParameters['name'],
                initialImageUrl: args?.imageUrl,
                heroTag: args?.heroTag,
              ),
            );
          },
        ),
        GoRoute(
          path: '/services',
          name: 'services',
          pageBuilder: (context, state) {
            final args = state.extra;
            // Deep link without a listing payload: go back home.
            if (args is! ServicesRouteArgs) {
              return MaterialPage<Object?>(
                key: state.pageKey,
                child: const HomePage(),
              );
            }
            return radialRevealPage(
              key: state.pageKey,
              origin: args.origin,
              child: ServicesPage(
                scope: args.scope,
                scopeId: args.id,
                title: args.title,
              ),
            );
          },
        ),
        GoRoute(
          path: '/stories',
          name: 'stories',
          builder: (context, state) {
            final args = state.extra;
            if (args is! StoriesArgs || args.places.isEmpty) {
              // Deep link without payload: go back home.
              return const HomePage();
            }
            return StoriesPage(
              places: args.places,
              initialIndex: args.initialIndex,
            );
          },
        ),
        GoRoute(
          path: '/service-stories',
          name: 'service-stories',
          builder: (context, state) {
            final args = state.extra;
            if (args is! ServiceStoriesArgs || args.stories.isEmpty) {
              // Deep link without payload: go back home.
              return const HomePage();
            }
            return ServiceStoriesPage(
              stories: args.stories,
              initialIndex: args.initialIndex,
            );
          },
        ),
        GoRoute(
          path: '/service-stories/list',
          name: 'service-stories-list',
          builder: (context, state) {
            final args = state.extra;
            if (args is! ServiceStoryListArgs) {
              return const HomePage();
            }
            return ServiceStoryListPage(
              serviceId: args.serviceId,
              serviceName: args.serviceName,
            );
          },
        ),
        GoRoute(
          path: '/place',
          name: 'place-details',
          builder: (context, state) {
            final place = state.extra;
            if (place is! Place) {
              // Deep link without payload: go back home.
              return const HomePage();
            }
            return PlaceDetailsPage(place: place);
          },
        ),
        GoRoute(
          path: '/chat',
          name: 'place-chat',
          builder: (context, state) {
            final place = state.extra;
            if (place is! Place) {
              // Deep link without payload: go back home.
              return const HomePage();
            }
            return ChatPage(place: place);
          },
        ),
      ],
    ),
  ],
);

/// Which bottom-bar destination a location belongs to; detail screens keep the
/// home destination lit, and the sign-in screens keep the account one lit
/// because that is the button that opened them.
int _barIndexFor(String path) {
  if (path == '/categories') return 3;
  if (path == '/favorites') return 1;
  if (path.startsWith('/profile') || path == '/login' || path == '/register') {
    return 0;
  }
  if (path.startsWith('/chat/conversations')) return 2;
  return 4;
}

/// The bar belongs to the pages a reader browses with it: the five destinations
/// plus the listings that hang off them. Details, chats, forms and the sign-in
/// screens get the whole screen.
bool _showsBottomBar(String path) {
  if (path == '/' ||
      path == '/categories' ||
      path == '/regions' ||
      path == '/favorites' ||
      path == '/search' ||
      path == '/services' ||
      path == '/chat/conversations') {
    return true;
  }
  return path == '/profile' || path.startsWith('/profile/');
}

/// Switches to the destination the bar item names.
void _goFromBar(BuildContext context, int index) {
  switch (index) {
    case 0:
      context.go('/profile');
      break;
    case 1:
      context.go('/favorites');
      break;
    case 2:
      context.go('/chat/conversations');
      break;
    case 3:
      context.go('/categories');
      break;
    case 4:
      context.go('/');
      break;
  }
}
