import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'screens/shell.dart';
import 'state/app_state.dart';
import 'theme/raveno_theme.dart';

void main() {
  runApp(const RavenoApp());
}

class RavenoApp extends StatefulWidget {
  const RavenoApp({super.key});

  @override
  State<RavenoApp> createState() => _RavenoAppState();
}

class _RavenoAppState extends State<RavenoApp> {
  final AppState _state = AppState();

  @override
  void dispose() {
    _state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: _state,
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
        home: const Shell(),
      ),
    );
  }
}
