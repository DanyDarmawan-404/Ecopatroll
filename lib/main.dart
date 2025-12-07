import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'providers/auth_provider.dart';
import 'screens/login_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/setting_screen.dart';
import 'screens/add_report_screen.dart';
import 'screens/detail_report_screen.dart';
import 'screens/edit_report_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ProviderScope(child: EcoPatrolApp()));
}

class EcoPatrolApp extends ConsumerWidget {
  const EcoPatrolApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isLoggedInAsync = ref.watch(sessionProvider);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'EcoPatrol',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
        useMaterial3: true,
      ),
      home: isLoggedInAsync.when(
        data: (loggedIn) => loggedIn ? const DashboardScreen() : const LoginScreen(),
        loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
        error: (e, _) => Scaffold(body: Center(child: Text('Error: $e'))),
      ),
      routes: {
        '/login': (_) => const LoginScreen(),
        '/dashboard': (_) => const DashboardScreen(),
        '/settings': (_) => const SettingsScreen(),
        '/add': (_) => const AddReportScreen(),
      },
      onGenerateRoute: (settings) {
        if (settings.name == '/detail') {
          final id = settings.arguments as int;
          return MaterialPageRoute(builder: (_) => DetailReportScreen(reportId: id));
        }
        if (settings.name == '/edit') {
          final id = settings.arguments as int;
          return MaterialPageRoute(builder: (_) => EditReportScreen(reportId: id));
        }
        return null;
      },
    );
  }
}
