import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/auth/screens/login_screen.dart';
import '../features/auth/providers/auth_provider.dart';
import '../features/members/screens/members_list_screen.dart';
import '../features/members/screens/member_form_screen.dart';
import '../features/members/screens/member_detail_screen.dart';
import '../features/subscriptions/screens/subscriptions_screen.dart';
import '../features/liquor/screens/liquor_dashboard_screen.dart';
import '../features/liquor/screens/liquor_item_form_screen.dart';
import '../features/liquor/screens/kms_order_screen.dart';
import '../features/liquor/screens/kms_fulfilment_screen.dart';
import '../features/guests/screens/guest_entry_screen.dart';
import '../features/guests/screens/guest_log_screen.dart';
import '../features/amenities/screens/amenities_screen.dart';
import '../features/reports/screens/reports_screen.dart';
import 'main_shell.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);

  return GoRouter(
    initialLocation: '/members',
    redirect: (context, state) {
      final isLoggedIn = authState.valueOrNull != null;
      final isOnLogin = state.matchedLocation == '/login';
      if (!isLoggedIn && !isOnLogin) return '/login';
      if (isLoggedIn && isOnLogin) return '/members';
      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (_, __) => const LoginScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) => MainShell(child: child),
        routes: [
          // ── Members ──────────────────────────────────────────────────────
          GoRoute(
            path: '/members',
            builder: (_, __) => const MembersListScreen(),
            routes: [
              GoRoute(
                path: 'new',
                builder: (_, __) => const MemberFormScreen(),
              ),
              GoRoute(
                path: ':id',
                builder: (_, state) =>
                    MemberDetailScreen(memberId: state.pathParameters['id']!),
                routes: [
                  GoRoute(
                    path: 'edit',
                    builder: (_, state) => MemberFormScreen(
                      memberId: state.pathParameters['id'],
                    ),
                  ),
                ],
              ),
            ],
          ),
          // ── Subscriptions ─────────────────────────────────────────────────
          GoRoute(
            path: '/subscriptions',
            builder: (_, __) => const SubscriptionsScreen(),
          ),
          // ── Liquor ────────────────────────────────────────────────────────
          GoRoute(
            path: '/liquor',
            builder: (_, __) => const LiquorDashboardScreen(),
            routes: [
              GoRoute(
                path: 'item/new',
                builder: (_, __) => const LiquorItemFormScreen(),
              ),
              GoRoute(
                path: 'item/:id/edit',
                builder: (_, state) => LiquorItemFormScreen(
                  itemId: state.pathParameters['id'],
                ),
              ),
              GoRoute(
                path: 'order/new',
                builder: (_, __) => const KmsOrderScreen(),
              ),
              GoRoute(
                path: 'fulfilment',
                builder: (_, __) => const KmsFulfilmentScreen(),
              ),
            ],
          ),
          // ── Guests ────────────────────────────────────────────────────────
          GoRoute(
            path: '/guests',
            builder: (_, __) => const GuestEntryScreen(),
            routes: [
              GoRoute(
                path: 'log',
                builder: (_, __) => const GuestLogScreen(),
              ),
            ],
          ),
          // ── Amenities ─────────────────────────────────────────────────────
          GoRoute(
            path: '/amenities',
            builder: (_, __) => const AmenitiesScreen(),
          ),
          // ── Reports ───────────────────────────────────────────────────────
          GoRoute(
            path: '/reports',
            builder: (_, __) => const ReportsScreen(),
          ),
        ],
      ),
    ],
  );
});
