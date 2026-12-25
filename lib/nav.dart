import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:harvestlist/models/saved_grocery_list.dart';
import 'package:harvestlist/screens/app_shell.dart';
import 'package:harvestlist/screens/auth_screen.dart';
import 'package:harvestlist/screens/groceries_compared_results_screen.dart';
import 'package:harvestlist/screens/grocery_list_screen.dart';
import 'package:harvestlist/screens/home_screen.dart';
import 'package:harvestlist/screens/onboarding_quiz_screen.dart';
import 'package:harvestlist/screens/premium_upgrade_screen.dart';
import 'package:harvestlist/screens/recipe_detail_screen.dart';
import 'package:harvestlist/screens/savings_screen.dart';
import 'package:harvestlist/screens/saved_collections_screen.dart';
import 'package:harvestlist/screens/saved_list_details_screen.dart';
import 'package:harvestlist/screens/weekly_meal_planner_screen.dart';

/// GoRouter configuration for app navigation
///
/// This uses go_router for declarative routing, which provides:
/// - Type-safe navigation
/// - Deep linking support (web URLs, app links)
/// - Easy route parameters
/// - Navigation guards and redirects
///
/// To add a new route:
/// 1. Add a route constant to AppRoutes below
/// 2. Add a GoRoute to the routes list
/// 3. Navigate using context.go() or context.push()
/// 4. Use context.pop() to go back.
class AppRouter {
  static final _rootNavigatorKey = GlobalKey<NavigatorState>();

  static final GoRouter router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: AppRoutes.home,
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) => AppShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.home,
                name: 'home',
                pageBuilder: (context, state) => const NoTransitionPage(child: HomeScreen()),
                routes: [
                  GoRoute(
                    path: 'saved',
                    name: 'savedCollections',
                    pageBuilder: (context, state) {
                      final tab = state.uri.queryParameters['tab'];
                      final initialTabIndex = tab == 'lists' ? 1 : 0;
                      return NoTransitionPage(child: SavedCollectionsScreen(initialTabIndex: initialTabIndex));
                    },
                    routes: [
                      GoRoute(
                        path: 'list-details',
                        name: 'savedListDetailsFromHome',
                        pageBuilder: (context, state) {
                          final extra = state.extra;
                          if (extra is SavedGroceryList) {
                            return NoTransitionPage(child: SavedListDetailsScreen(initialList: extra));
                          }
                          return const NoTransitionPage(child: MissingSavedListArgsScreen());
                        },
                      ),
                    ],
                  ),
                  GoRoute(
                    path: 'premium',
                    name: 'premiumUpgrade',
                    pageBuilder: (context, state) => const NoTransitionPage(child: PremiumUpgradeScreen()),
                  ),
                  GoRoute(
                    path: 'onboarding-quiz',
                    name: 'onboardingQuiz',
                    pageBuilder: (context, state) => const NoTransitionPage(child: OnboardingQuizScreen()),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.mealPlanner,
                name: 'mealPlanner',
                pageBuilder: (context, state) => const NoTransitionPage(child: WeeklyMealPlannerScreen()),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.groceries,
                name: 'groceries',
                pageBuilder: (context, state) => const NoTransitionPage(child: GroceryListScreen()),
                routes: [
                  GoRoute(
                    path: 'compared',
                    name: 'groceriesCompared',
                    pageBuilder: (context, state) => const NoTransitionPage(child: GroceriesComparedResultsScreen()),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.savings,
                name: 'savings',
                pageBuilder: (context, state) => const NoTransitionPage(child: SavingsScreen()),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.favorites,
                name: 'favorites',
                pageBuilder: (context, state) {
                  final tab = state.uri.queryParameters['tab'];
                  final initialTabIndex = tab == 'lists' ? 1 : 0;
                  return NoTransitionPage(child: SavedCollectionsScreen(initialTabIndex: initialTabIndex));
                },
                routes: [
                  GoRoute(
                    path: 'list-details',
                    name: 'savedListDetailsFromFavorites',
                    pageBuilder: (context, state) {
                      final extra = state.extra;
                      if (extra is SavedGroceryList) {
                        return NoTransitionPage(child: SavedListDetailsScreen(initialList: extra));
                      }
                      return const NoTransitionPage(child: MissingSavedListArgsScreen());
                    },
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppRoutes.authentication,
        name: 'authentication',
        pageBuilder: (context, state) {
          final tab = state.uri.queryParameters['tab'];
          final initialTabIndex = tab == 'signup' ? 1 : 0;
          return NoTransitionPage(child: AuthScreen(initialTabIndex: initialTabIndex));
        },
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppRoutes.recipeDetail,
        name: 'recipeDetail',
        pageBuilder: (context, state) {
          final extra = state.extra;
          if (extra is RecipeDetailArgs) {
            return NoTransitionPage(child: RecipeDetailScreen(args: extra));
          }
          return const NoTransitionPage(child: MissingRecipeDetailArgsScreen());
        },
      ),
    ],
  );
}

/// Route path constants
/// Use these instead of hard-coding route strings
class AppRoutes {
  static const String home = '/';
  static const String mealPlanner = '/meal-planner';
  static const String groceries = '/groceries';
  static const String groceriesCompared = '/groceries/compared';
  static const String savings = '/savings';
  static const String favorites = '/favorites';
  static const String authentication = '/auth';
  static const String recipeDetail = '/recipe-detail';
  static const String savedCollections = '/saved';
  static const String premiumUpgrade = '/premium';
  static const String onboardingQuiz = '/onboarding-quiz';
}
