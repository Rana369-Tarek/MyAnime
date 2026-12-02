import 'package:go_router/go_router.dart';
import 'package:myanime_1/models/anime.dart';
import 'package:myanime_1/pages/home_page.dart';
import 'package:myanime_1/pages/fav_page.dart';
import 'package:myanime_1/pages/login_page.dart';
import 'package:myanime_1/pages/anime_details_page.dart';
import 'package:myanime_1/services/auth_service.dart';

final router = GoRouter(
  initialLocation: '/login',
  refreshListenable: AuthService.instance,
  redirect: (context, state) {
    final isLoggedIn = AuthService.instance.isLoggedIn;
    final isLoginPage = state.matchedLocation == '/login';

    if (!isLoggedIn && !isLoginPage) {
      return '/login';
    }

    if (isLoggedIn && isLoginPage) {
      return '/home';
    }

    return null;
  },
  routes: [
    GoRoute(
      path: '/login',
      builder: (context, state) => const LoginPage(),
    ),
    GoRoute(
      path: '/home',
      builder: (context, state) => const HomePage(),
    ),
    GoRoute(
      path: '/fav',
      builder: (context, state) => const FavPage(),
    ),
    GoRoute(
      path: '/anime/:id',
      builder: (context, state) {
        final anime = state.extra as Anime;
        return AnimeDetailsPage(anime: anime);
      },
    ),
  ],
);