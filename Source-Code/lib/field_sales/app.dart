import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'auth/auth_role.dart';
import 'screens/customers_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/beat_planner_screen.dart';
import 'screens/visit_calendar_screen.dart';
import 'screens/module_placeholder_screen.dart';
import 'widgets/field_sales_shell.dart';
import 'widgets/navigation_item.dart';

class FieldSalesBeatApp extends StatefulWidget {
  const FieldSalesBeatApp({
    super.key,
    required this.role,
    required this.onSignOut,
  });

  final AuthRole role;
  final VoidCallback onSignOut;

  @override
  State<FieldSalesBeatApp> createState() => _FieldSalesBeatAppState();
}

class _FieldSalesBeatAppState extends State<FieldSalesBeatApp> {
  int _selectedIndex = 0;

  static const _destinations = <NavigationItem>[
    NavigationItem(
      icon: Icons.dashboard_outlined,
      selectedIcon: Icons.dashboard_rounded,
      label: 'Dashboard',
    ),
    NavigationItem(
      icon: Icons.people_outline,
      selectedIcon: Icons.people,
      label: 'Retailers',
    ),
    NavigationItem(
      icon: Icons.route_outlined,
      selectedIcon: Icons.route,
      label: 'My Beat',
    ),
    NavigationItem(
      icon: Icons.map_outlined,
      selectedIcon: Icons.map_rounded,
      label: 'Route Planner',
    ),
    NavigationItem(
      icon: Icons.fact_check_outlined,
      selectedIcon: Icons.fact_check,
      label: 'Visits',
    ),
    NavigationItem(
      icon: Icons.receipt_long_outlined,
      selectedIcon: Icons.receipt_long,
      label: 'Orders',
    ),
    NavigationItem(
      icon: Icons.inventory_2_outlined,
      selectedIcon: Icons.inventory_2,
      label: 'Products',
    ),
    NavigationItem(
      icon: Icons.flag_outlined,
      selectedIcon: Icons.flag,
      label: 'Targets',
    ),
    NavigationItem(
      icon: Icons.analytics_outlined,
      selectedIcon: Icons.analytics,
      label: 'Analytics',
    ),
    NavigationItem(
      icon: Icons.description_outlined,
      selectedIcon: Icons.description,
      label: 'Reports',
    ),
    NavigationItem(
      icon: Icons.manage_accounts_outlined,
      selectedIcon: Icons.manage_accounts,
      label: 'manager@123',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final entries = <(NavigationItem, Widget)>[
      (
        _destinations[0],
        FieldSalesDashboardScreen(onSignOut: widget.onSignOut),
      ),
      (_destinations[1], const CustomersScreen()),
      (
        _destinations[2],
        const BeatPlannerScreen(),
      ),
      (
        _destinations[3],
        const ModulePlaceholderScreen(
        title: 'Route Planner',
        subtitle: 'Optimize stops and plan efficient field routes.',
        icon: Icons.map_rounded,
      ),
      ),
      (_destinations[4], const VisitCalendarScreen()),
      (
        _destinations[5],
        const ModulePlaceholderScreen(
        title: 'Orders',
        subtitle: 'Create, review and track customer orders.',
        icon: Icons.receipt_long_rounded,
      ),
      ),
      (
        _destinations[6],
        const ModulePlaceholderScreen(
        title: 'Products',
        subtitle: 'Browse products, pricing and availability.',
        icon: Icons.inventory_2_rounded,
      ),
      ),
      (
        _destinations[7],
        const ModulePlaceholderScreen(
        title: 'Targets',
        subtitle: 'Monitor individual and team sales targets.',
        icon: Icons.flag_rounded,
      ),
      ),
      (
        _destinations[8],
        const ModulePlaceholderScreen(
        title: 'Analytics',
        subtitle: 'Review performance trends and field insights.',
        icon: Icons.analytics_rounded,
      ),
      ),
      (
        _destinations[9],
        const ModulePlaceholderScreen(
        title: 'Reports',
        subtitle: 'Generate and export field sales reports.',
        icon: Icons.description_rounded,
      ),
      ),
      (
        _destinations[10],
        const ModulePlaceholderScreen(
          title: 'manager@123',
          subtitle: 'Manager account and workspace preferences.',
          icon: Icons.manage_accounts_rounded,
        ),
      ),
    ];
    final managerOnly = {
      'Targets',
      'Analytics',
      'Reports',
      'manager@123',
    };
    final visibleEntries = widget.role.canManageTeam
        ? entries
        : entries
            .where((entry) => !managerOnly.contains(entry.$1.label))
            .toList();
    final visibleDestinations =
        visibleEntries.map((entry) => entry.$1).toList();
    final visibleScreens =
        visibleEntries.map((entry) => entry.$2).toList();
    final primaryDestinations = visibleDestinations.take(5).toList();

    return MaterialApp(
      title: 'FieldSales Beat',
      debugShowCheckedModeBanner: false,
      theme: _fieldSalesTheme(AppTheme.light),
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.light,
      home: FieldSalesShell(
        selectedIndex: _selectedIndex,
        destinations: visibleDestinations,
        primaryDestinations: primaryDestinations,
        onDestinationSelected: (index) =>
            setState(() => _selectedIndex = index),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 240),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          child: KeyedSubtree(
            key: ValueKey(_selectedIndex),
            child: visibleScreens[_selectedIndex],
          ),
        ),
      ),
    );
  }

  ThemeData _fieldSalesTheme(ThemeData base) {
    const blue = Color(0xFF146EF5);
    return base.copyWith(
      colorScheme: base.colorScheme.copyWith(
        primary: blue,
        onPrimary: Colors.white,
        secondary: const Color(0xFF35A7FF),
        tertiary: const Color(0xFF0A56C8),
        surface: Colors.white,
        onSurface: const Color(0xFF102A43),
      ),
      scaffoldBackgroundColor: const Color(0xFFF4F7FB),
      textTheme: base.textTheme.apply(
        fontFamily: 'Roboto',
        bodyColor: const Color(0xFF102A43),
        displayColor: const Color(0xFF102A43),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.white,
        foregroundColor: Color(0xFF102A43),
        elevation: 0,
        surfaceTintColor: Colors.transparent,
      ),
      cardTheme: const CardThemeData(
        color: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(18)),
        ),
      ),
    );
  }
}
