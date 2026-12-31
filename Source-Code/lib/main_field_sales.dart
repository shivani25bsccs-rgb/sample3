import 'package:material_ui/material_ui.dart';

import 'field_sales/auth/auth_gate.dart';
import 'field_sales/auth/auth_service.dart';

void main() {
  runApp(AuthGate(authService: AuthService()));
}
