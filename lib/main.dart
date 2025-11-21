import 'package:flutter/material.dart';
import 'package:clientflow/theme.dart';
import 'package:clientflow/widgets/main_layout.dart';
import 'package:clientflow/screens/dashboard_screen.dart';
import 'package:clientflow/screens/customers_screen.dart';
import 'package:clientflow/screens/companies_screen.dart';
import 'package:clientflow/screens/transactions_screen.dart';
import 'package:clientflow/screens/invoices_screen.dart';
import 'package:clientflow/screens/accounts_screen.dart';
import 'package:clientflow/supabase/supabase_config.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SupabaseConfig.initialize();
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  ThemeMode _themeMode = ThemeMode.light;

  void _toggleTheme() {
    setState(() {
      _themeMode = _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ClientFlow CRM',
      debugShowCheckedModeBanner: false,
      theme: lightTheme,
      darkTheme: darkTheme,
      themeMode: _themeMode,
      home: HomePage(onThemeToggle: _toggleTheme),
    );
  }
}

class HomePage extends StatefulWidget {
  final VoidCallback onThemeToggle;

  const HomePage({super.key, required this.onThemeToggle});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String _currentRoute = 'dashboard';

  void _navigate(String route) {
    setState(() {
      _currentRoute = route;
    });
  }

  String _getTitle() {
    switch (_currentRoute) {
      case 'dashboard':
        return 'Dashboard';
      case 'customers':
        return 'Customers';
      case 'companies':
        return 'Companies';
      case 'transactions':
        return 'Transactions';
      case 'invoices':
        return 'Invoices';
      case 'accounts':
        return 'Bank Accounts';
      case 'settings':
        return 'Settings';
      default:
        return 'ClientFlow';
    }
  }

  Widget _getCurrentScreen() {
    switch (_currentRoute) {
      case 'dashboard':
        return const DashboardScreen();
      case 'customers':
        return const CustomersScreen();
      case 'companies':
        return const CompaniesScreen();
      case 'transactions':
        return const TransactionsScreen();
      case 'invoices':
        return const InvoicesScreen();
      case 'accounts':
        return const AccountsScreen();
      case 'settings':
        return _buildSettingsScreen();
      default:
        return const DashboardScreen();
    }
  }

  Widget _buildSettingsScreen() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.settings_outlined, size: 64, color: AppColors.lightTextSecondary),
          const SizedBox(height: 16),
          Text('Settings', style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 8),
          Text('Configure your CRM preferences', style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MainLayout(
      currentRoute: _currentRoute,
      title: _getTitle(),
      onNavigate: _navigate,
      onThemeToggle: widget.onThemeToggle,
      child: _getCurrentScreen(),
    );
  }
}
