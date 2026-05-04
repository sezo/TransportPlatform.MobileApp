import 'package:flutter/material.dart';
import 'services/auth_service.dart';
import 'screens/login_screen.dart';
import 'screens/routes_screen.dart';
import 'screens/buy_ticket_screen.dart';
import 'screens/confirmation_screen.dart';
import 'screens/my_tickets_screen.dart';

void main() {
  runApp(const TransportApp());
}

class TransportApp extends StatelessWidget {
  const TransportApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TransportPlatform',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1976D2), // transit blue
          brightness: Brightness.light,
        ),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1976D2),
          brightness: Brightness.dark,
        ),
      ),
      // ── Initial route: check auth then redirect ─────────────────────────
      home: const _AuthGate(),
      routes: {
        '/login': (_) => const LoginScreen(),
        '/routes': (_) => const RoutesScreen(),
        '/buy-ticket': (_) => const BuyTicketScreen(),
        '/confirmation': (_) => const ConfirmationScreen(),
        '/my-tickets': (_) => const MyTicketsScreen(),
      },
    );
  }
}

/// Silently checks the stored token and redirects to the correct screen.
class _AuthGate extends StatefulWidget {
  const _AuthGate();

  @override
  State<_AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<_AuthGate> {
  @override
  void initState() {
    super.initState();
    _redirect();
  }

  Future<void> _redirect() async {
    final loggedIn = await AuthService().isLoggedIn();
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, loggedIn ? '/routes' : '/login');
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: CircularProgressIndicator()),
    );
  }
}
