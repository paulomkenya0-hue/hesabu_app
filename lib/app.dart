import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'core/theme/app_theme.dart';
import 'core/constants/app_colors.dart';

// Screens — uncomment as you create them
// import 'features/dashboard/dashboard_screen.dart';
// import 'features/invoices/invoice_list_screen.dart';
// import 'features/invoices/invoice_form_screen.dart';
// import 'features/expenses/expense_list_screen.dart';
// import 'features/customers/customer_list_screen.dart';
// import 'features/reports/reports_screen.dart';

class HesabuApp extends ConsumerWidget {
  const HesabuApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'Hesabu',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      routerConfig: _router,
    );
  }
}

final _router = GoRouter(
  initialLocation: '/dashboard',
  routes: [
    ShellRoute(
      builder: (context, state, child) => MainShell(child: child),
      routes: [
        GoRoute(
          path: '/dashboard',
          builder: (_, __) => const _PlaceholderScreen(title: 'Dashibodi'),
        ),
        GoRoute(
          path: '/invoices',
          builder: (_, __) => const _PlaceholderScreen(title: 'Ankara'),
        ),
        GoRoute(
          path: '/invoices/new',
          builder: (_, __) =>
              const _PlaceholderScreen(title: 'Ankara Mpya'),
        ),
        GoRoute(
          path: '/expenses',
          builder: (_, __) => const _PlaceholderScreen(title: 'Gharama'),
        ),
        GoRoute(
          path: '/customers',
          builder: (_, __) => const _PlaceholderScreen(title: 'Wateja'),
        ),
        GoRoute(
          path: '/reports',
          builder: (_, __) => const _PlaceholderScreen(title: 'Ripoti'),
        ),
      ],
    ),
  ],
);

class MainShell extends StatefulWidget {
  final Widget child;
  const MainShell({super.key, required this.child});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  final _tabs = [
    (icon: Icons.dashboard_rounded, label: 'Dashibodi', path: '/dashboard'),
    (icon: Icons.receipt_long_rounded, label: 'Ankara', path: '/invoices'),
    (icon: Icons.money_off_rounded, label: 'Gharama', path: '/expenses'),
    (icon: Icons.people_rounded, label: 'Wateja', path: '/customers'),
    (icon: Icons.bar_chart_rounded, label: 'Ripoti', path: '/reports'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: widget.child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (i) {
          setState(() => _currentIndex = i);
          context.go(_tabs[i].path);
        },
        destinations: _tabs
            .map((t) => NavigationDestination(
                  icon: Icon(t.icon),
                  label: t.label,
                ))
            .toList(),
      ),
    );
  }
}

// Placeholder screen — replace na screens halisi
class _PlaceholderScreen extends StatelessWidget {
  final String title;
  const _PlaceholderScreen({required this.title});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Text(
          '$title\nInakuja hivi karibuni...',
          textAlign: TextAlign.center,
          style: const TextStyle(color: AppColors.textSecondary),
        ),
      ),
    );
  }
}
