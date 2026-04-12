import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import 'core/theme/app_theme.dart';
import 'features/auth/presentation/auth_gate.dart';
import 'features/auth/presentation/auth_provider.dart';

class TPBApp extends StatelessWidget {
  const TPBApp({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = GoogleFonts.manropeTextTheme();

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'TPB Mobile Ormawa',
      theme: buildAppTheme(textTheme),
      home: Consumer<AuthProvider>(
        builder: (context, authProvider, _) {
          return AuthGate(authProvider: authProvider);
        },
      ),
    );
  }
}