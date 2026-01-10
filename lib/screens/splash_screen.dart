import 'package:flutter/material.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_navigation/src/extension_navigation.dart';
import 'package:internet_connection_checker/internet_connection_checker.dart';
import 'dart:async';

import '../helper/ad_helper.dart';
import 'home_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  StreamSubscription? _connectivitySubscription;
  bool _isChecking = true;
  String _statusMessage = 'Checking internet connection...';

  @override
  void initState() {
    super.initState();
    _checkInternetAndNavigate();
  }

  @override
  void dispose() {
    _connectivitySubscription?.cancel();
    super.dispose();
  }

  Future<void> _checkInternetAndNavigate() async {
    setState(() {
      _isChecking = true;
      _statusMessage = 'Checking internet connection...';
    });

    // Check if device has internet connectivity
    var connectivityResult = await Connectivity().checkConnectivity();

    if (connectivityResult == ConnectivityResult.none) {
      // No internet at all
      _showNoInternetScreen();
      return;
    }

    // Device has wifi/mobile data, but verify actual internet access
    bool hasInternet = await InternetConnectionChecker().hasConnection;

    if (hasInternet) {
      // Internet is available, navigate to HomeScreen
      setState(() {
        _statusMessage = 'Connected! Loading app...';
      });

      Future.delayed(Duration(milliseconds: 1500),(){
        //exit full screen
        // SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
        AdHelper.precacheInterstitialAd();
        AdHelper.precacheNativeAd();
        //navigate to home
        // Get.off(()=>HomeScreen());
        // Navigator.pushReplacement(context, MaterialPageRoute(builder: (_)=>HomeScreen()));
      });

      if (mounted) {
        Navigator.pushReplacementNamed(context, '/home');
      }
    } else {
      // Connected to wifi/data but no actual internet
      _showNoInternetScreen();
    }
  }

  void _showNoInternetScreen() {
    setState(() {
      _isChecking = false;
      _statusMessage = 'No internet connection';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF1a1a2e),
              Color(0xFF16213e),
              Color(0xFF0f3460),
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: _isChecking
                ? _buildCheckingScreen()
                : _buildNoInternetScreen(),
          ),
        ),
      ),
    );
  }

  Widget _buildCheckingScreen() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(
          Icons.build,
          size: 80,
          color: Color(0xFFFFD700),
        ),
        const SizedBox(height: 24),
        const Text(
          'HandyKit',
          style: TextStyle(
            fontSize: 42,
            fontWeight: FontWeight.bold,
            color: Colors.white,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 40),
        const CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFFFD700)),
        ),
        const SizedBox(height: 24),
        Text(
          _statusMessage,
          style: const TextStyle(
            fontSize: 16,
            color: Colors.white70,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildNoInternetScreen() {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.wifi_off,
            size: 100,
            color: Colors.red.shade300,
          ),
          const SizedBox(height: 32),
          const Text(
            'No Internet Connection',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          const Text(
            'Please turn on your internet connection to use HandyKit',
            style: TextStyle(
              fontSize: 16,
              color: Colors.white70,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 48),
          ElevatedButton.icon(
            onPressed: _checkInternetAndNavigate,
            icon: const Icon(Icons.refresh, size: 24),
            label: const Text(
              'Retry',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF4A90E2),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30),
              ),
            ),
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: const [
                Text(
                  '💡 Tip',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFFFD700),
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Make sure WiFi or Mobile Data is turned on in your device settings',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white70,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}