import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terrava/features/auth/presentation/forgot_password_screen.dart';
import 'package:terrava/features/auth/presentation/sign_in_screen.dart';
import 'package:terrava/features/home/presentation/agent_profile_screen.dart';
import 'package:terrava/features/home/presentation/home_screen.dart';
import 'package:terrava/features/listings/presentation/create/create_listing_screen.dart';
import 'package:terrava/features/listings/presentation/listing_detail_screen.dart';
import 'package:terrava/features/listings/presentation/my_listings_screen.dart';
import 'package:terrava/features/map/presentation/map_home_screen.dart';
import 'package:terrava/features/onboarding/presentation/onboarding_screen.dart';
import 'package:terrava/features/onboarding/presentation/splash_screen.dart';
import 'package:terrava/features/messaging/presentation/conversation_screen.dart';
import 'package:terrava/features/messaging/presentation/messages_screen.dart';
import 'package:terrava/features/roommates/presentation/roommate_editor_screen.dart';
import 'package:terrava/features/roommates/presentation/roommate_list_screen.dart';
import 'package:terrava/features/roommates/presentation/roommate_profile_screen.dart';
import 'package:terrava/features/shell/presentation/main_shell_screen.dart';
import 'package:terrava/features/shell/presentation/profile_screen.dart';
import 'package:terrava/features/shell/presentation/saved_screen.dart';
import 'package:terrava/features/social_hub/presentation/social_composer_screen.dart';
import 'package:terrava/features/social_hub/presentation/social_hub_screen.dart';

part 'app_router.gr.dart';

final appRouterProvider = Provider<AppRouter>((ref) => AppRouter());

@AutoRouterConfig(replaceInRouteName: 'Screen,Route')
class AppRouter extends RootStackRouter {
  @override
  List<AutoRoute> get routes => [
    AutoRoute(page: SplashRoute.page, initial: true),
    AutoRoute(page: OnboardingRoute.page),
    AutoRoute(
      page: MainShellRoute.page,
      children: [
        AutoRoute(page: HomeRoute.page, initial: true),
        AutoRoute(page: MapHomeRoute.page),
        AutoRoute(page: SavedRoute.page),
        AutoRoute(page: MessagesRoute.page),
        AutoRoute(page: ProfileRoute.page),
      ],
    ),
    AutoRoute(page: ListingDetailRoute.page, path: '/listings/:id'),
    AutoRoute(page: AgentProfileRoute.page, path: '/agents/:id'),
    AutoRoute(page: RoommateListRoute.page, path: '/roommates'),
    AutoRoute(page: RoommateEditorRoute.page, path: '/roommate-profile'),
    AutoRoute(page: RoommateProfileRoute.page, path: '/roommates/:userId'),
    AutoRoute(page: ConversationRoute.page, path: '/conversations/:id'),
    AutoRoute(page: SignInRoute.page),
    AutoRoute(page: ForgotPasswordRoute.page),
    AutoRoute(page: MyListingsRoute.page),
    AutoRoute(page: CreateListingRoute.page, path: '/list-property'),
    AutoRoute(page: SocialHubRoute.page, path: '/social-hub'),
    AutoRoute(page: SocialComposerRoute.page, path: '/social-hub/compose'),
  ];
}
