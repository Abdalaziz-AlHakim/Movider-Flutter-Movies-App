import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'package:movie_explorer/providers/auth_provider.dart';
import 'package:movie_explorer/providers/movie_provider.dart';
import 'package:movie_explorer/providers/theme_provider.dart';
import 'package:movie_explorer/screens/home_screen.dart';
import 'package:movie_explorer/screens/login_screen.dart';
import 'package:movie_explorer/utils/theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => MovieProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, child) {
          return MaterialApp(
            title: 'Movie Explorer',
            theme: themeProvider.isDarkMode ? darkTheme : lightTheme,
            home: Consumer<AuthProvider>(
              builder: (context, authProvider, child) {
                if (authProvider.user == null) {
                  return LoginScreen();
                }
                return HomeScreen();
              },
            ),
            debugShowCheckedModeBanner: false,
          );
        },
      ),
    );
  }
}
