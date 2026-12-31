import 'package:material_ui/material_ui.dart';

import '../app.dart';
import 'auth_role.dart';
import 'auth_service.dart';
import 'login_screen.dart';
import 'registration_screen.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({super.key, required this.authService});

  final AuthService authService;

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  AuthRole? _role;
  bool _loading = true;
  bool _showRegistration = false;

  @override
  void initState() {
    super.initState();
    _restoreSession();
  }

  Future<void> _restoreSession() async {
    final account = await widget.authService.restoreSession();
    if (!mounted) {
      return;
    }
    setState(() {
      _role = account?.role;
      _loading = false;
    });
  }

  Future<void> _signOut() async {
    await widget.authService.signOut();
    if (!mounted) {
      return;
    }
    setState(() {
      _role = null;
      _showRegistration = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    if (_role != null) {
      return FieldSalesBeatApp(
        role: _role!,
        onSignOut: _signOut,
      );
    }
    return _showRegistration
        ? RegistrationScreen(
            authService: widget.authService,
            onRegistered: (role) => setState(() => _role = role),
            onShowLogin: () => setState(() => _showRegistration = false),
          )
        : LoginScreen(
            authService: widget.authService,
            onSignedIn: (role) => setState(() => _role = role),
            onShowRegistration: () =>
                setState(() => _showRegistration = true),
          );
  }
}
