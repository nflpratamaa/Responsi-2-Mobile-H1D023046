import 'package:flutter/material.dart';
import '../services/api_service.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkAuth();
  }

  Future<void> _checkAuth() async {
    // Delay 2 detik untuk splash screen
    await Future.delayed(const Duration(seconds: 2));

    // Cek apakah user sudah login
    final token = await ApiService.getToken();

    if (!mounted) return;

    if (token != null) {
      // Sudah login, ke home
      Navigator.pushReplacementNamed(context, '/home');
    } else {
      // Belum login, ke login page
      Navigator.pushReplacementNamed(context, '/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[800],
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Icon/Logo
            Icon(
              Icons.computer,
              size: 100,
              color: Colors.grey[300],
            ),
            const SizedBox(height: 24),
            
            // Nama Aplikasi
            Text(
              'Inventaris Komputer',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.grey[100],
              ),
            ),
            Text(
              'Aulia',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w500,
                color: Colors.grey[300],
              ),
            ),
            const SizedBox(height: 48),
            
            // Loading indicator
            CircularProgressIndicator(
              color: Colors.grey[300],
            ),
          ],
        ),
      ),
    );
  }
}
