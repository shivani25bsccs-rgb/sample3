import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'screens/beat_home_screen.dart';

class FieldSalesBeatApp extends StatefulWidget {
  const FieldSalesBeatApp({super.key});

  @override
  State<FieldSalesBeatApp> createState() => _FieldSalesBeatAppState();
}

class _FieldSalesBeatAppState extends State<FieldSalesBeatApp> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    const destinations = <Widget>[
      BeatHomeScreen(),
      Center(child: Text('Customers')),
      Center(child: Text('Visits')),
      Center(child: Text('Sync')),
    ];

    return MaterialApp(
      title: 'FieldSales Beat',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      home: Scaffold(
        body: IndexedStack(index: _selectedIndex, children: destinations),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _selectedIndex,
          onDestinationSelected: (index) =>
              setState(() => _selectedIndex = index),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.route_outlined),
              selectedIcon: Icon(Icons.route),
              label: 'Beat',
            ),
            NavigationDestination(
              icon: Icon(Icons.people_outline),
              selectedIcon: Icon(Icons.people),
              label: 'Customers',
            ),
            NavigationDestination(
              icon: Icon(Icons.fact_check_outlined),
              selectedIcon: Icon(Icons.fact_check),
              label: 'Visits',
            ),
            NavigationDestination(
              icon: Icon(Icons.sync),
              label: 'Sync',
            ),
          ],
        ),
      ),
    );
  }
}
