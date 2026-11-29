import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/auth_provider.dart';
import 'go_router_refresh_stream.dart';

import '../../features/auth/splash_screen.dart';
import '../../features/auth/login_phone_screen.dart';
import '../../features/auth/signup_screen.dart';
import '../../features/auth/otp_verify_screen.dart';
import '../../features/documents/documents_screen.dart';
import '../../features/home/home_screen.dart';
import '../../features/visits/visit_detail_screen.dart';
import '../../features/visits/visit_history_screen.dart';
import '../../features/profile/profile_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authNotifier = ref.watch(authProvider.notifier);

  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: GoRouterRefreshStream(authNotifier.stream),
    redirect: (context, state) {
      final authState = ref.read(authProvider);
      final loc = state.matchedLocation;
      final isAuthRoute = loc == '/login' || loc == '/signup' || loc == '/otp';

      // /otp requires the phone number passed as `extra` from the screen
      // before it — reaching it any other way (a cold deep link) would
      // otherwise crash on the cast in that route's builder.
      if (loc == '/otp' && state.extra is! String) {
        return '/login';
      }

      if (authState.status == AuthStatus.unknown) {
        return loc == '/splash' ? null : '/splash';
      }
      if (authState.status == AuthStatus.unauthenticated) {
        return isAuthRoute ? null : '/login';
      }
      // authenticated
      if (loc == '/splash' || isAuthRoute) return '/home';
      return null;
    },
    routes: [
      GoRoute(path: '/splash', builder: (context, state) => const SplashScreen()),
      GoRoute(path: '/login', builder: (context, state) => const LoginPhoneScreen()),
      GoRoute(path: '/signup', builder: (context, state) => const SignupScreen()),
      GoRoute(
        path: '/otp',
        builder: (context, state) => OtpVerifyScreen(phone: state.extra as String),
      ),
      GoRoute(path: '/home', builder: (context, state) => const HomeScreen()),
      GoRoute(path: '/documents', builder: (context, state) => const DocumentsScreen()),
      GoRoute(
        path: '/visits/:id',
        builder: (context, state) => VisitDetailScreen(requestId: state.pathParameters['id']!),
      ),
      GoRoute(path: '/history', builder: (context, state) => const VisitHistoryScreen()),
      GoRoute(path: '/profile', builder: (context, state) => const ProfileScreen()),
    ],
  );
});
