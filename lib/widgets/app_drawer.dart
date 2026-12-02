import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:myanime_1/services/auth_service.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  static const Color _background = Color(0xFF141414);
  static const Color _accent = Color(0xFFE53945);
  static const Color _secondary = Color(0xFF999999);

  @override
  Widget build(BuildContext context) {
    final username = AuthService.instance.currentUsername ?? 'User';
    final currentLocation =
        GoRouterState.of(context).matchedLocation;

    return Drawer(
      backgroundColor: _background,
      width: 285,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(username),
            const SizedBox(height: 25),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                'DISCOVER',
                style: TextStyle(
                  color: _secondary,
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 2,
                ),
              ),
            ),
            const SizedBox(height: 12),
            _buildNavigationItem(
              context: context,
              icon: Icons.home_rounded,
              title: 'Home',
              route: '/home',
              currentLocation: currentLocation,
            ),
            _buildNavigationItem(
              context: context,
              icon: Icons.favorite_rounded,
              title: 'Favourites',
              route: '/fav',
              currentLocation: currentLocation,
            ),
            const Spacer(),
            const Divider(
              color: Color(0xFF303030),
              indent: 20,
              endIndent: 20,
            ),
            ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 22,
              ),
              leading: const Icon(
                Icons.logout_rounded,
                color: _accent,
                size: 21,
              ),
              title: const Text(
                'Log out',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              onTap: () async {
                Navigator.pop(context);

                await AuthService.instance.logout();

                if (!context.mounted) return;

                context.push('/login');
              },
            ),
            const SizedBox(height: 15),
            const Padding(
              padding: EdgeInsets.only(
                left: 22,
                bottom: 20,
              ),
              child: Text(
                'MYANIME  •  YOUR ANIME SPACE',
                style: TextStyle(
                  color: Color(0xFF666666),
                  fontSize: 9,
                  letterSpacing: 1,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(String username) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(22, 30, 22, 24),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: Color(0xFF303030),
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: const Color(0xFF292020),
              borderRadius: BorderRadius.circular(15),
              border: Border.all(
                color: _accent.withValues(alpha: 0.4),
              ),
            ),
            child: const Icon(
              Icons.movie_filter_rounded,
              color: _accent,
              size: 27,
            ),
          ),
          const SizedBox(height: 17),
          const Text(
            'MYANIME',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w900,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            'Welcome, $username',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: _secondary,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavigationItem({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String route,
    required String currentLocation,
  }) {
    final isSelected = currentLocation == route;

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 3,
      ),
      child: ListTile(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        selected: isSelected,
        selectedTileColor: const Color(0xFF292020),
        leading: Icon(
          icon,
          color: isSelected ? _accent : _secondary,
          size: 21,
        ),
        title: Text(
          title,
          style: TextStyle(
            color: isSelected ? Colors.white : _secondary,
            fontSize: 14,
            fontWeight: isSelected
                ? FontWeight.w700
                : FontWeight.w500,
          ),
        ),
        trailing: isSelected
            ? const Icon(
                Icons.circle,
                color: _accent,
                size: 7,
              )
            : null,
        onTap: () {
          Navigator.pop(context);
          context.push(route);
        },
      ),
    );
  }
}