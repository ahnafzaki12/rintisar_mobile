import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;
import 'webview_screen.dart'; // Import halaman WebView kamu

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: ['email'],
    serverClientId: const String.fromEnvironment('SERVER_CLIENT_ID'),
  );
  bool _isLoading = false;

  Future<void> _loginWithGoogle() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // 1. Munculkan pop-up login Google native di HP
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        setState(() => _isLoading = false);
        return; // User membatalkan login
      }

      // 2. Ambil token autentikasi dari Google
      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;
      final String? idToken = googleAuth.idToken;

      if (idToken != null) {
        print("[DEBUG] idToken (50 chars): ${idToken.substring(0, 50)}...");
        // 3. Kirim idToken ke API Backend Laravel kamu
        final response = await http.post(
          Uri.parse(
            'https://api.dev.rintisar.com/api/auth/login-google-mobile',
          ),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'token': idToken}),
        );
        print("[DEBUG] Response status: ${response.statusCode}");
        print("[DEBUG] Response body: ${response.body}");

        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);
          // Misal Laravel mengembalikan JSON: {"token": "xyz123abc..."}
          String tokenDariLaravel = data['token'];

          // 4. Jika sukses, pindah ke halaman WebView sambil membawa token
          if (mounted) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => WebViewScreen(token: tokenDariLaravel),
              ),
            );
          }
        } else {
          print("Error Backend: ${response.statusCode} - ${response.body}");
          _showError("Gagal verifikasi: ${response.statusCode}");
        }
      }
    } catch (error) {
      _showError("Terjadi kesalahan saat login Google: $error");
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child:
            _isLoading
                ? const CircularProgressIndicator()
                : Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      "Selamat Datang",
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton.icon(
                      onPressed: _loginWithGoogle,
                      icon: const Icon(Icons.login),
                      label: const Text("Masuk dengan Google"),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 12,
                        ),
                      ),
                    ),
                  ],
                ),
      ),
    );
  }
}
