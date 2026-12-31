import 'package:material_ui/material_ui.dart';

import 'navigation_item.dart';

class FieldSalesShell extends StatelessWidget {
  const FieldSalesShell({
    super.key,
    required this.selectedIndex,
    required this.destinations,
    required this.primaryDestinations,
    required this.onDestinationSelected,
    required this.child,
  });

  final int selectedIndex;
  final List<NavigationItem> destinations;
  final List<NavigationItem> primaryDestinations;
  final ValueChanged<int> onDestinationSelected;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.sizeOf(context).width >= 900;

    if (isDesktop) {
      return Scaffold(
        drawer: _FieldSalesDrawer(
          destinations: destinations,
          selectedIndex: selectedIndex,
          onDestinationSelected: onDestinationSelected,
        ),
        body: Row(
          children: [
            SizedBox(
              width: 258,
              child: _FieldSalesDrawer(
                destinations: destinations,
                selectedIndex: selectedIndex,
                onDestinationSelected: onDestinationSelected,
              ),
            ),
            Expanded(child: child),
          ],
        ),
      );
    }

    return Scaffold(
      drawer: _FieldSalesDrawer(
        destinations: destinations,
        selectedIndex: selectedIndex,
        onDestinationSelected: onDestinationSelected,
      ),
      body: child,
      floatingActionButton: Builder(
        builder: (context) => FloatingActionButton.small(
          tooltip: 'Open navigation menu',
          onPressed: () => Scaffold.of(context).openDrawer(),
          backgroundColor: const Color(0xFF146EF5),
          foregroundColor: Colors.white,
          child: const Icon(Icons.menu_rounded),
        ),
      ),
      bottomNavigationBar: NavigationBar(
        height: 72,
        elevation: 8,
        indicatorColor: const Color(0xFFE5F0FF),
        surfaceTintColor: Colors.transparent,
        selectedIndex: selectedIndex < primaryDestinations.length
            ? selectedIndex
            : 0,
        onDestinationSelected: onDestinationSelected,
        destinations: primaryDestinations
            .map(
              (item) => NavigationDestination(
                icon: Icon(item.icon),
                selectedIcon: Icon(item.selectedIcon),
                label: item.label,
              ),
            )
            .toList(),
      ),
    );
  }
}

class _FieldSalesDrawer extends StatelessWidget {
  const _FieldSalesDrawer({
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
  });

  final List<NavigationItem> destinations;
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: Colors.white,
      width: 280,
      child: SafeArea(
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(18, 22, 18, 26),
              child: _Brand(),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                children: [
                  for (var i = 0; i < destinations.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: _DrawerItem(
                        item: destinations[i],
                        selected: i == selectedIndex,
                        onTap: () {
                          onDestinationSelected(i);
                          Navigator.of(context).pop();
                        },
                      ),
                    ),
                ],
              ),
            ),
            const Divider(height: 1, color: Color(0xFFE5EAF1)),
            const Padding(
              padding: EdgeInsets.fromLTRB(18, 14, 18, 18),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 19,
                    backgroundColor: Color(0xFFE5F0FF),
                    child: Text(
                      'M',
                      style: TextStyle(
                        color: Color(0xFF146EF5),
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'manager@123',
                          style: TextStyle(
                            color: Color(0xFF102A43),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          'FieldSales account',
                          style: TextStyle(
                            color: Color(0xFF64748B),
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.more_vert_rounded, color: Color(0xFF94A3B8)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DrawerItem extends StatelessWidget {
  const _DrawerItem({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final NavigationItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? const Color(0xFFE5F0FF) : Colors.transparent,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Icon(
                selected ? item.selectedIcon : item.icon,
                size: 21,
                color: selected
                    ? const Color(0xFF146EF5)
                    : const Color(0xFF64748B),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  item.label,
                  style: TextStyle(
                    color: selected
                        ? const Color(0xFF146EF5)
                        : const Color(0xFF334155),
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                  ),
                ),
              ),
              if (selected)
                Container(
                  width: 6,
                  height: 6,
                  decoration: const BoxDecoration(
                    color: Color(0xFF146EF5),
                    shape: BoxShape.circle,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Brand extends StatelessWidget {
  const _Brand();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: const Color(0xFF146EF5),
            borderRadius: BorderRadius.circular(13),
          ),
          child: const Icon(Icons.route_rounded, color: Colors.white),
        ),
        const SizedBox(width: 12),
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'FieldSales',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: Color(0xFF102A43),
              ),
            ),
            Text(
              'BEAT',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 2,
                color: Color(0xFF146EF5),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
