import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

class WebViewScreen extends StatefulWidget {
  final String token; // Menampung token kiriman dari login.dart

  const WebViewScreen({super.key, required this.token});

  @override
  State<WebViewScreen> createState() => _WebViewScreenState();
}

class _WebViewScreenState extends State<WebViewScreen> {
  late final WebViewController _controller;

  @override
  void initState() {
    super.initState();

    _controller =
        WebViewController()
          ..setJavaScriptMode(JavaScriptMode.unrestricted)
          ..setBackgroundColor(const Color(0x00000000))
          ..loadRequest(
            // Catatan: Menggunakan 10.0.2.2 untuk mengakses localhost dari Emulator Android
            Uri.parse('https://dev.rintisar.com'),
            headers: {
              // Menyisipkan token Laravel agar web React tahu user sudah login
              'Authorization': 'Bearer ${widget.token}',
            },
          );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(child: WebViewWidget(controller: _controller)),
    );
  }
}
