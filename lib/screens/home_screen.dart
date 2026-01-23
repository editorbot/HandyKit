import 'dart:async';

import 'package:bassicity/controllers/native_ad_controller.dart';
import 'package:bassicity/helper/ad_helper.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'dart:math' as math;

import '../main.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _animation;
  bool _isOpen = false;
  final _adController=NativeAdController();
  StreamSubscription? _connectivitySubscription;
  bool _showNoInternetBanner = false;

  final List<MenuItem> _menuItems = [
    MenuItem(
      id: '1',
      title: 'Flashlight',
      icon: Icons.flashlight_on,
      color: const Color(0xFFFFD700),
      route: '/flashlight',
    ),
    MenuItem(
      id: '2',
      title: 'Calculator',
      icon: Icons.calculate,
      color: const Color(0xFF4A90E2),
      route: '/calculator',
    ),
    MenuItem(
      id: '3',
      title: 'Notes',
      icon: Icons.note,
      color: const Color(0xFF50C878),
      route: '/notes',
    ),
    MenuItem(
      id: '4',
      title: 'Tic-Tac-Toe',
      icon: Icons.games,
      color: const Color(0xFFFF6B6B),
      route: '/game',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _animation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    );
    // Listen to connectivity changes
    _connectivitySubscription = Connectivity().onConnectivityChanged.listen((result) {
      setState(() {
        _showNoInternetBanner = (result == ConnectivityResult.none);
      });
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    _connectivitySubscription?.cancel();
    super.dispose();
  }

  void _toggleMenu() {
    setState(() {
      _isOpen = !_isOpen;
      if (_isOpen) {
        _animationController.forward();
      } else {
        _animationController.reverse();
      }
    });
  }

  void _navigateTo(String route) {
    // _toggleMenu();
    Future.delayed(const Duration(milliseconds: 300), () {
      Navigator.pushNamed(context, route);
    });
  }
  void _nnavigateTo(String route) {
    // _toggleMenu();
    Navigator.pushNamed(context, route);
  }

  @override
  Widget build(BuildContext context) {
    _adController.ad=AdHelper.loadNativeAd(adController: _adController);
    return Obx(()=>
      Scaffold(
        body: Stack(
          children: [Container(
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
            child: Stack(
              children: [
                // Main Content
                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      children: [
                        const SizedBox(height: 60),
                        // Header
                        const Icon(
                          Icons.build,
                          size: 60,
                          color: Color(0xFFFFD700),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'HandyKit',
                          style: TextStyle(
                            fontSize: 42,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            letterSpacing: 1,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Your All-in-One Utility App',
                          style: TextStyle(
                            fontSize: 16,
                            color: Color(0xFFa0a0a0),
                          ),
                        ),
                        const SizedBox(height: 40),
                        // Features
                        const Text(
                          'Tap the button below to get started!',
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 32),
                        Expanded(
                          child: Wrap(
                            spacing: 20,
                            runSpacing: 32,
                            alignment: WrapAlignment.spaceAround,
                            children: _menuItems.map((item) {
                              return SizedBox(
                                width: (MediaQuery.of(context).size.width - 60) / 2,
                                child: InkWell(
                                  onTap: (){_showNoInternetBanner ? ShowInternetBanner() : item.route=="/notes" ? AdHelper.showRewardedAd(onComplete: (){_nnavigateTo(item.route);}) : AdHelper.showInterstitialAd(onComplete: (){ _navigateTo(item.route);});},
                                  child: Column(
                                    children: [
                                      Container(
                                        width: 70,
                                        height: 70,
                                        decoration: BoxDecoration(
                                          color: item.color,
                                          shape: BoxShape.circle,
                                          boxShadow: [
                                            BoxShadow(
                                              color: Colors.black.withOpacity(0.3),
                                              blurRadius: 8,
                                              offset: const Offset(0, 4),
                                            ),
                                          ],
                                        ),
                                        child: Icon(
                                          item.icon,
                                          size: 35,
                                          color: Colors.white,
                                        ),
                                      ),
                                      const SizedBox(height: 12),
                                      Text(
                                        item.title,
                                        style: const TextStyle(
                                          fontSize: 16,
                                          color: Colors.white,
                                          fontWeight: FontWeight.w600,
                                        ),
                                        textAlign: TextAlign.center,
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                // Overlay
                if (_isOpen)
                  GestureDetector(
                    onTap: _toggleMenu,
                    child: Container(
                      color: Colors.black.withOpacity(0.5),
                    ),
                  ),

              ],
            ),

          ),
            if (_showNoInternetBanner) ShowInternetBanner()
    ]
        ),
        // floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
        // floatingActionButton: // Floating Menu
        //
        // Padding(
        //   padding: const EdgeInsets.only(bottom: 18.0),
        //   child: Stack(
        //     alignment: Alignment.center,
        //     children: [
        //
        //       // FAB
        //       AnimatedBuilder(
        //         animation: _animation,
        //         builder: (context, child) {
        //           return Transform.rotate(
        //             angle: _animation.value * math.pi * 0.75,
        //             child: child,
        //           );
        //         },
        //         child: FloatingActionButton(
        //           // shape: ,
        //           onPressed: _toggleMenu,
        //           backgroundColor: const Color(0xFFFF6B6B),
        //           elevation: 10,
        //           child: const Icon(
        //             Icons.close,
        //             size: 36,
        //             color: Colors.white,
        //           ),
        //         ),
        //       ),
        //       // Menu Items
        //       ..._menuItems.asMap().entries.map((entry) {
        //         final index = entry.key;
        //         final item = entry.value;
        //         return _buildMenuItem(item, index);
        //       }).toList(),
        //     ],
        //   ),
        // ),
        bottomNavigationBar: _adController.ad!=null && _adController.adLoaded.isTrue ?
      SafeArea(child:
      SizedBox(height:85,child:
      AdWidget(ad: _adController.ad!)
       )
        ):Container(height: 85,child: Center(child: CircularProgressIndicator()),)
        ,
      ),
    );
  }

  Widget _buildMenuItem(MenuItem item, int index) {
    final angle = (index * (math.pi * 2)) / _menuItems.length - math.pi / 2;
    const radius = 120.0;

    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        final offset = Offset(
          radius * math.cos(angle) * _animation.value,
          radius * math.sin(angle) * _animation.value,
        );

        return Transform.translate(
          offset: offset,
          child: Transform.scale(
            scale: _animation.value,
            child: Opacity(
              opacity: _animation.value,
              child: child,
            ),
          ),
        );
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: ()=>_navigateTo(item.route),
              borderRadius: BorderRadius.circular(30),
              child: Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: item.color,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Icon(
                  item.icon,
                  size: 28,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.7),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              item.title,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
  Widget ShowInternetBanner(){
    // Show banner if internet is lost
    return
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
      );
  }
}

class MenuItem {
  final String id;
  final String title;
  final IconData icon;
  final Color color;
  final String route;

  MenuItem({
    required this.id,
    required this.title,
    required this.icon,
    required this.color,
    required this.route,
  });
}