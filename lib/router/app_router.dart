import 'package:auto_route/auto_route.dart';
import 'package:flutter/cupertino.dart';

import '../screens/onboarding/onboarding_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/cats/cats_screen.dart';
import '../screens/shows/shows_screen.dart';
import '../screens/preparation/preparation_screen.dart';
import '../screens/notes/notes_screen.dart';
import '../screens/cat_detail/cat_detail_screen.dart';
import '../screens/show_detail/show_detail_screen.dart';
import '../screens/note_detail/note_detail_screen.dart';
import '../screens/settings/settings_screen.dart';

part 'app_router.gr.dart';

@AutoRouterConfig()
class AppRouter extends _$AppRouter {
  @override
  RouteType get defaultRouteType => const RouteType.cupertino();

  @override
  List<AutoRoute> get routes => [
    // Onboarding
    AutoRoute(
      page: OnboardingRoute.page,
    ),
    
    // Main navigation
    AutoRoute(
      page: HomeRoute.page,
      initial: true,
    ),
    
    // Cats
    AutoRoute(
      page: CatsRoute.page,
    ),
    AutoRoute(
      page: CatDetailRoute.page,
    ),
    
    // Shows
    AutoRoute(
      page: ShowsRoute.page,
    ),
    AutoRoute(
      page: ShowDetailRoute.page,
    ),
    
    // Preparation
    AutoRoute(
      page: PreparationRoute.page,
    ),
    
    // Notes
    AutoRoute(
      page: NotesRoute.page,
    ),
    AutoRoute(
      page: NoteDetailRoute.page,
    ),
    
    // Settings
    AutoRoute(
      page: SettingsRoute.page,
    ),
  ];
}
