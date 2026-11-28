import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/config/app_state_provider.dart';
import 'core/theme/argos_theme.dart';
import 'features/home/home_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ArgosApp());
}

class ArgosApp extends StatelessWidget {
  const ArgosApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<ThemeProvider>(
          create: (_) => ThemeProvider(),
        ),
        ChangeNotifierProvider<AppStateProvider>(
          create: (_) => AppStateProvider(),
        ),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, _) {
          return MaterialApp(
            title: 'Argos · Copiloto de Obra y Hogar',
            debugShowCheckedModeBanner: false,
            theme: ArgosTheme.bosqueLight,
            darkTheme: ArgosTheme.tormentaDark,
            themeMode: themeProvider.themeMode, // ThemeMode.system por defecto
            home: const HomeScreen(),
          );
        },
      ),
    );
  }
}
