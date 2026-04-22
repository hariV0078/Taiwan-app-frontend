import 'package:go_router/go_router.dart';
import '../../features/auth/presentation/screens/splash_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/shell/presentation/screens/main_shell.dart';
import '../../features/dashboard/presentation/screens/dashboard_screen.dart';
import '../../features/negotiation/presentation/screens/negotiation_screen.dart';
import '../../features/negotiation/presentation/screens/reverse_auction_screen.dart';
import '../../features/dpp/presentation/screens/dpp_list_screen.dart';
import '../../features/dpp/presentation/screens/dpp_detail_screen.dart';
import '../../features/dpp/presentation/screens/qar_screen.dart';
import '../../features/logistics/presentation/screens/logistics_screen.dart';
import '../../features/auth/presentation/screens/profile_screen.dart';

class AppRouter {
  static final router = GoRouter(
    initialLocation: '/splash',
    routes: [
      GoRoute(path: '/splash', builder: (_, __) => const SplashScreen()),
      GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),
      GoRoute(path: '/register', builder: (_, __) => const RegisterScreen()),
      ShellRoute(
        builder: (context, state, child) => MainShell(child: child),
        routes: [
          GoRoute(path: '/dashboard', builder: (_, __) => const DashboardScreen()),
          GoRoute(
            path: '/negotiations',
            builder: (_, __) => const NegotiationScreen(),
            routes: [
              GoRoute(
                path: ':id',
                builder: (_, state) => NegotiationDetailScreen(
                  transactionId: state.pathParameters['id']!,
                ),
              ),
            ],
          ),
          GoRoute(
            path: '/auctions',
            builder: (_, __) => const ReverseAuctionScreen(),
          ),
          GoRoute(
            path: '/dpp',
            builder: (_, __) => const DppListScreen(),
            routes: [
              GoRoute(
                path: ':id',
                builder: (_, state) => DppDetailScreen(
                  dppId: state.pathParameters['id']!,
                ),
              ),
              GoRoute(
                path: ':id/qar',
                builder: (_, state) => QarScreen(
                  inspectionId: state.pathParameters['id']!,
                ),
              ),
            ],
          ),
          GoRoute(path: '/logistics', builder: (_, __) => const LogisticsScreen()),
          GoRoute(path: '/profile', builder: (_, __) => const ProfileScreen()),
        ],
      ),
    ],
  );
}
