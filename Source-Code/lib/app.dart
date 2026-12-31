import 'package:material_ui/material_ui.dart';

import 'core/app_constants.dart';
import 'providers/genie_store.dart';
import 'screens/dashboard_screen.dart';
import 'screens/home_tasks_screen.dart';
import 'screens/login_screen.dart';
import 'screens/pantry_screen.dart';
import 'screens/shopping_list_screen.dart';
import 'screens/signup_screen.dart';
import 'theme/app_theme.dart';

/// Root widget for Grocery Genie (GG-001) with login gate and responsive navigation.
class GroceryGenieApp extends StatefulWidget {
  const GroceryGenieApp({
    super.key,
    this.store,
    this.initialAuthenticated = false,
  });

  /// Optional pre-seeded store for widget tests.
  final GenieStore? store;

  /// Allows tests to start directly inside the authenticated shell.
  final bool initialAuthenticated;

  @override
  State<GroceryGenieApp> createState() => _GroceryGenieAppState();
}

class _GroceryGenieAppState extends State<GroceryGenieApp> {
  late final GenieStore _store;
  late bool _isAuthenticated;
  bool _showSignup = false;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _store = widget.store ?? GenieStore();
    _isAuthenticated = widget.initialAuthenticated;
    if (!_store.isLoaded) {
      _store.initialize();
    }
  }

  @override
  void dispose() {
    if (widget.store == null) {
      _store.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final destinations = <Widget>[
      DashboardScreen(
        store: _store,
        onNavigate: (index) => setState(() => _selectedIndex = index),
      ),
      ShoppingListScreen(store: _store),
      PantryScreen(store: _store),
      HomeTasksScreen(store: _store),
    ];

    return MaterialApp(
      title: '${AppConstants.appName} (${AppConstants.appId})',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      home: !_isAuthenticated
          ? (_showSignup
              ? SignupScreen(
                  onSignupSuccess: (_) =>
                      setState(() => _isAuthenticated = true),
                  onNavigateToLogin: () =>
                      setState(() => _showSignup = false),
                )
              : LoginScreen(
                  onLoginSuccess: (_) =>
                      setState(() => _isAuthenticated = true),
                  onNavigateToSignup: () =>
                      setState(() => _showSignup = true),
                ))
          : LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth >= 720;
                final body = IndexedStack(
                  index: _selectedIndex,
                  children: destinations,
                );

                if (isWide) {
                  return Scaffold(
                    body: Row(
                      children: [
                        NavigationRail(
                          selectedIndex: _selectedIndex,
                          onDestinationSelected: (index) =>
                              setState(() => _selectedIndex = index),
                          labelType: NavigationRailLabelType.all,
                          destinations: const [
                            NavigationRailDestination(
                              icon: Icon(Icons.auto_awesome_outlined),
                              selectedIcon: Icon(Icons.auto_awesome),
                              label: Text('Genie'),
                            ),
                            NavigationRailDestination(
                              icon: Icon(Icons.shopping_cart_outlined),
                              selectedIcon: Icon(Icons.shopping_cart),
                              label: Text('Shop'),
                            ),
                            NavigationRailDestination(
                              icon: Icon(Icons.kitchen_outlined),
                              selectedIcon: Icon(Icons.kitchen),
                              label: Text('Pantry'),
                            ),
                            NavigationRailDestination(
                              icon: Icon(Icons.home_outlined),
                              selectedIcon: Icon(Icons.home),
                              label: Text('Home'),
                            ),
                          ],
                        ),
                        const VerticalDivider(width: 1),
                        Expanded(child: body),
                      ],
                    ),
                  );
                }

                return Scaffold(
                  body: body,
                  bottomNavigationBar: NavigationBar(
                    selectedIndex: _selectedIndex,
                    onDestinationSelected: (index) =>
                        setState(() => _selectedIndex = index),
                    destinations: const [
                      NavigationDestination(
                        icon: Icon(Icons.auto_awesome_outlined),
                        selectedIcon: Icon(Icons.auto_awesome),
                        label: 'Genie',
                      ),
                      NavigationDestination(
                        icon: Icon(Icons.shopping_cart_outlined),
                        selectedIcon: Icon(Icons.shopping_cart),
                        label: 'Shop',
                      ),
                      NavigationDestination(
                        icon: Icon(Icons.kitchen_outlined),
                        selectedIcon: Icon(Icons.kitchen),
                        label: 'Pantry',
                      ),
                      NavigationDestination(
                        icon: Icon(Icons.home_outlined),
                        selectedIcon: Icon(Icons.home),
                        label: 'Home',
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
