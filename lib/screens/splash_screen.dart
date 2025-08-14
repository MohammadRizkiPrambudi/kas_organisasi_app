import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkAuthentication();
  }

  void _checkAuthentication() async {
    // Memberi jeda 3 detik untuk efek splash screen
    await Future.delayed(const Duration(seconds: 3));

    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    // Periksa apakah pengguna sudah login
    if (authProvider.isAuthenticated) {
      // Jika sudah, langsung navigasi ke halaman utama
      Navigator.of(context).pushReplacementNamed('/home');
    } else {
      // Jika belum, navigasi ke halaman login
      Navigator.of(context).pushReplacementNamed('/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Mengganti ikon dengan logo dari folder assets/images
            Image.asset(
              'assets/images/logo.png', // Sesuaikan dengan path logo Anda
              height: 150, // Sesuaikan ukuran logo
            ),
            const SizedBox(height: 20),
            const Text(
              'Aplikasi Kas',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 30),
            const CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF4A00E0)),
            ),
          ],
        ),
      ),
    );
  }
}
