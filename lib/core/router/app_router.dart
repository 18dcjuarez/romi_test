import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:vital_signs_app/features/vital_signs/domain/entities/vital_sign.dart';
import 'package:vital_signs_app/features/vital_signs/presentation/pages/xport_pages.dart';

class AppRouter {
  static const String home = '/';
  static const String addVitalSign = '/add-vital-sign';
  static const String vitalSignDetail = '/vital-sign-detail';
  static const String statistics = '/statistics';
  static const String settings = '/settings';

  static final GoRouter router = GoRouter(
    initialLocation: home,
    debugLogDiagnostics: true,
    routes: [
      GoRoute(
        path: home,
        name: 'home',
        pageBuilder: (context, state) => CustomTransitionPage(
          key: state.pageKey,
          child: const VitalSignsListPage(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(
              opacity: animation,
              child: child,
            );
          },
        ),
      ),
      GoRoute(
        path: addVitalSign,
        name: 'addVitalSign',
        pageBuilder: (context, state) {
          final vitalSignType = state.extra as VitalSignType?;
          return CustomTransitionPage(
            key: state.pageKey,
            child: AddVitalSignPage(preselectedType: vitalSignType),
            transitionsBuilder:
                (context, animation, secondaryAnimation, child) {
              const begin = Offset(0.0, 1.0);
              const end = Offset.zero;
              const curve = Curves.easeInOutCubic;

              var tween = Tween(begin: begin, end: end).chain(
                CurveTween(curve: curve),
              );
              return SlideTransition(
                position: animation.drive(tween),
                child: child,
              );
            },
          );
        },
      ),
      GoRoute(
        path: '$vitalSignDetail/:id',
        name: 'vitalSignDetail',
        pageBuilder: (context, state) {
          final vitalSign = state.extra as VitalSign;
          return CustomTransitionPage(
            key: state.pageKey,
            child: VitalSignDetailPage(vitalSign: vitalSign),
            transitionsBuilder:
                (context, animation, secondaryAnimation, child) {
              const begin = Offset(1.0, 0.0);
              const end = Offset.zero;
              const curve = Curves.easeInOutCubic;

              var tween = Tween(begin: begin, end: end).chain(
                CurveTween(curve: curve),
              );
              return SlideTransition(
                position: animation.drive(tween),
                child: child,
              );
            },
          );
        },
      ),
    ],
    errorPageBuilder: (context, state) => MaterialPage(
      key: state.pageKey,
      child: Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.error_outline,
                size: 64,
                color: Colors.red,
              ),
              const SizedBox(height: 16),
              Text(
                'Página no encontrada',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              Text(
                state.error?.toString() ?? 'Error desconocido',
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => context.go(home),
                child: const Text('Volver al inicio'),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

// Extension para navegación más fácil
extension NavigationExtension on BuildContext {
  void navigateToAddVitalSign([VitalSignType? type]) {
    push(AppRouter.addVitalSign, extra: type);
  }

  void navigateToVitalSignDetail(VitalSign vitalSign) {
    push('${AppRouter.vitalSignDetail}/${vitalSign.id}', extra: vitalSign);
  }

  void navigateAndReplaceVitalSignDetail(VitalSign vitalSign) {
    pushReplacement('${AppRouter.vitalSignDetail}/${vitalSign.id}',
        extra: vitalSign);
  }

  void navigateHome() {
    go(AppRouter.home);
  }
}
