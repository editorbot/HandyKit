import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';

import 'home_screen.dart';
class HomeScreenWithInternetCheck extends StatefulWidget {
  const HomeScreenWithInternetCheck({Key? key}) : super(key: key);

  @override
  State<HomeScreenWithInternetCheck> createState() => _HomeScreenWithInternetCheckState();
}

class _HomeScreenWithInternetCheckState extends State<HomeScreenWithInternetCheck> {
  StreamSubscription? _connectivitySubscription;
  bool _showNoInternetBanner = false;

  @override
  void initState() {
    super.initState();

    // Listen to connectivity changes
    _connectivitySubscription = Connectivity().onConnectivityChanged.listen((result) {
      setState(() {
        _showNoInternetBanner = (result == ConnectivityResult.none);
      });
    });
  }

  @override
  void dispose() {
    _connectivitySubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Your normal HomeScreen content here
          const HomeScreen(),

          // Show banner if internet is lost
          if (_showNoInternetBanner)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                color: Colors.red,
                child: const Text(
                  '⚠️ No Internet Connection',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
        ],
      ),
    );
  }
}