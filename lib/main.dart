import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_entry.dart';
import 'auth/auth_service.dart';
import 'state/app_state.dart';
import 'theme/raveno_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  runApp(RavenoApp(auth: AuthService(prefs)));
}

class RavenoApp extends StatefulWidget {
  RavenoApp({super.key, AuthService? auth}) : _state = AppState(auth);

  final AppState _state;

  @override
  State<RavenoApp> createState() => _RavenoAppState();
}

class _RavenoAppState extends State<RavenoApp> {
  @override
  void dispose() {
    widget._state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: widget._state,
      child: MaterialApp(
        title: 'RAVENO',
        debugShowCheckedModeBanner: false,
        theme: buildRavenoTheme(),
        // Light status bar icons on every screen.
        builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle.light.copyWith(
            statusBarColor: Colors.transparent,
            systemNavigationBarColor: RavenoColors.midnight,
          ),
          child: child!,
        ),
        home: const AppEntry(),
      ),
    );
  }
}
