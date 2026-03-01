import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/presentation/notifiers/auth_notifier.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/register_page.dart';
import '../../features/forms/presentation/pages/home_page.dart';
import '../../features/forms/presentation/pages/employee_info_form_page.dart';
import '../../features/forms/presentation/pages/leave_request_form_page.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final notifier = _AuthListenable(ref);

  return GoRouter(
    refreshListenable: notifier,
    initialLocation: '/login',
    redirect: (context, state) {
      final auth       = ref.read(authNotifierProvider);
      final authed     = auth is AuthAuthenticated;
      final loading    = auth is AuthInitial;
      final path       = state.matchedLocation;
      final onAuthPage = path == '/login' || path == '/register';

      if (loading)   return '/login';
      if (!authed && !onAuthPage) return '/login';
      if (authed  &&  onAuthPage) return '/home';
      return null;
    },
    routes: [
      GoRoute(path: '/login',    builder: (_, __) => const LoginPage()),
      GoRoute(path: '/register', builder: (_, __) => const RegisterPage()),
      GoRoute(path: '/home',     builder: (_, __) => const HomePage()),
      GoRoute(path: '/form/employee',
              builder: (_, __) => const EmployeeInfoFormPage()),
      GoRoute(path: '/form/leave',
              builder: (_, __) => const LeaveRequestFormPage()),
      GoRoute(path: '/submissions/employee',
              builder: (_, __) => const EmployeeSubmissionsPage()),
      GoRoute(path: '/submissions/leave',
              builder: (_, __) => const LeaveSubmissionsPage()),
    ],
    errorBuilder: (_, state) => Scaffold(
      body: Center(child: Text('Page not found: ${state.error}')),
    ),
  );
});

class _AuthListenable extends ChangeNotifier {
  _AuthListenable(Ref ref) {
    ref.listen(authNotifierProvider, (_, __) => notifyListeners());
  }
}
