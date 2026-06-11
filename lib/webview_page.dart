import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'no_internet_page.dart';

class WebViewPage extends StatefulWidget {
  @override
  State<WebViewPage> createState() => _WebViewPageState();
}

class _WebViewPageState extends State<WebViewPage> {
  WebViewController? _controller;
  bool _hasInternet = true;
  bool _isLoading = true;
  late StreamSubscription<List<ConnectivityResult>> _connectivitySubscription;

  @override
  void initState() {
    super.initState();
    _requestPermissions();
    _initConnectivity();
  }

  // ─── Check internet then init WebView ───
  Future<void> _initConnectivity() async {
    final result = await Connectivity().checkConnectivity();
    final connected = !result.contains(ConnectivityResult.none);

    setState(() => _hasInternet = connected);

    if (connected && _controller == null) {
      _initWebView();
    }

    // ─── Auto detect internet changes ───
    _connectivitySubscription =
        Connectivity().onConnectivityChanged.listen((results) {
      final isConnected = !results.contains(ConnectivityResult.none);

      if (!mounted) return;

      setState(() => _hasInternet = isConnected);

      // Auto reload when internet comes back — no manual retry needed
      if (isConnected) {
        if (_controller == null) {
          _initWebView();
        } else {
          _controller!.reload();
        }
      }
    });
  }

  // ─── Init WebView controller ───
  void _initWebView() {
    final controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0xFFFFFFFF))
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (_) {
            if (mounted) setState(() => _isLoading = true);
          },
          onPageFinished: (_) {
            if (mounted) setState(() => _isLoading = false);
          },
          onWebResourceError: (_) {
            if (mounted) setState(() => _isLoading = false);
          },
          onNavigationRequest: (NavigationRequest request) async {
            final url = request.url;

            if (url.startsWith("tel:")) {
              await launchUrl(Uri.parse(url));
              return NavigationDecision.prevent;
            }

            if (url.contains("wa.me") || url.contains("whatsapp.com")) {
              await launchUrl(
                Uri.parse(url),
                mode: LaunchMode.externalApplication,
              );
              return NavigationDecision.prevent;
            }

            return NavigationDecision.navigate;
          },
        ),
      )
      ..loadRequest(Uri.parse("https://apnasehat.com/appdata/"));

    if (mounted) setState(() => _controller = controller);
  }

  // ─── Permissions ───
  Future<void> _requestPermissions() async {
    await Permission.location.request();
    await Permission.camera.request();
    await Permission.microphone.request();
    await Permission.phone.request();
    await Permission.storage.request();
  }

  // ─── Exit dialog ───
  Future<void> _showExitDialog() async {
    final shouldExit = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Text(
          "Exit App?",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: const Text("Do you want to exit the app?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text(
              "No",
              style: TextStyle(color: Colors.grey),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text("Yes, Exit"),
          ),
        ],
      ),
    );

    if (shouldExit == true && context.mounted) {
      SystemNavigator.pop();
    }
  }

  @override
  void dispose() {
    _connectivitySubscription.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // ─── No Internet ───
    if (!_hasInternet) {
      return NoInternetPage(
        onRetry: () async {
          // Just recheck — auto reloads if connected
          final result = await Connectivity().checkConnectivity();
          final connected = !result.contains(ConnectivityResult.none);
          if (!mounted) return;
          setState(() => _hasInternet = connected);
          if (connected) {
            if (_controller == null) {
              _initWebView();
            } else {
              _controller!.reload();
            }
          }
        },
      );
    }

    // ─── Controller still initializing ───
    if (_controller == null) {
      return const Scaffold(
        backgroundColor: Colors.white,
        body: Center(
          child: CircularProgressIndicator(color: Colors.redAccent),
        ),
      );
    }

    // ─── Main WebView with PopScope ───
    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) async {
        if (didPop) return;

        if (_controller != null && await _controller!.canGoBack()) {
          await _controller!.goBack();
          return;
        }

        await _showExitDialog();
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Stack(
          children: [
            SafeArea(
              child: WebViewWidget(controller: _controller!),
            ),

            // ─── Top loading bar ───
            if (_isLoading)
              const LinearProgressIndicator(
                minHeight: 3,
                color: Colors.redAccent,
                backgroundColor: Colors.transparent,
              ),
          ],
        ),
      ),
    );
  }
}