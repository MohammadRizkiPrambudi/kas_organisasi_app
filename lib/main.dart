// lib/main.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/date_symbol_data_local.dart'; // Import package intl
import 'providers/auth_provider.dart';
import 'providers/kas_provider.dart';
import 'screens/splash_screen.dart'; // Import screen baru
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/home_screen.dart';
import 'screens/income_screen.dart';
import 'screens/expenditure_screen.dart';
import 'screens/contribution_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Panggil initializeDateFormatting untuk inisialisasi data locale
  await initializeDateFormatting('id', null);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => KasProvider()),
      ],
      child: MaterialApp(
        title: 'Kas Organisasi',
        theme: ThemeData(primarySwatch: Colors.blue),
        // Ubah initialRoute menjadi '/'
        initialRoute: '/',
        routes: {
          '/': (context) => const SplashScreen(), // Rute untuk splash screen
          '/login': (context) => const LoginScreen(),
          '/register': (context) => const RegisterScreen(),
          '/home': (context) => const HomeScreen(),
          '/kas-masuk': (context) => const IncomeScreen(),
          '/kas-keluar': (context) => const ExpenditureScreen(),
          '/pembayaran-anggota': (context) => const ContributionScreen(),
        },
      ),
    );
  }
}
