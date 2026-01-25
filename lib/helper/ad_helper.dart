import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import '../controllers/native_ad_controller.dart';
import 'config.dart';
import 'my_dialogs.dart';

class AdHelper {
 static Future<void> initAds() async {
    // TODO: Initialize Google Mobile Ads SDK
    await MobileAds.instance.initialize().then((initializationStatus) {
      initializationStatus.adapterStatuses.forEach((key, value) {
        debugPrint('Adapter status for $key: ${value.description}');
      });
    });
  }

 static InterstitialAd? _interstitialAd;
 static bool _interstitialAdLoaded = false;
 static NativeAd? _nativeAd;
 static bool _nativeAdLoaded = false;
 static RewardedAd? _rewardedAd;
 static bool _rewardedAdLoaded = false;



 static void  precacheInterstitialAd() {
   log("Pre cache interstitial ad - id: ${Config.interstitialId}");
   if(Config.hideads) return;

   InterstitialAd.load(
     adUnitId: "ca-app-pub-3940256099942544/1033173712",
     request: AdRequest(),
     adLoadCallback: InterstitialAdLoadCallback(
       onAdLoaded: (ad) {
         //ad listener
         ad.fullScreenContentCallback = FullScreenContentCallback(
           onAdDismissedFullScreenContent: (ad) {
             _resetInterstitialAd();
             precacheInterstitialAd();
           },
         );
         _interstitialAd=ad;
         _interstitialAdLoaded=true;
       },
       onAdFailedToLoad: (err) {
        _resetInterstitialAd();
         log('Failed to load an interstitial ad: ${err.message}');

       },
     ),
   );
 }
 static void _resetInterstitialAd(){
   _interstitialAd?.dispose();
     _interstitialAd=null;
     _interstitialAdLoaded = false;
 }
// TODO: Implement _loadInterstitialAd()
  static void  showInterstitialAd({required VoidCallback onComplete}) {
    if(Config.hideads){
      onComplete();
      return;
    }
    if(_interstitialAdLoaded && _interstitialAd !=null){
      _interstitialAd?.show();
      onComplete();
      return;
    }
    MyDialogs.showProgress();
    InterstitialAd.load(
      adUnitId: "ca-app-pub-3940256099942544/1033173712",
      request: AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          //ad listener
          ad.fullScreenContentCallback = FullScreenContentCallback(
            onAdDismissedFullScreenContent: (ad) {
              onComplete();
              _resetInterstitialAd();
              precacheInterstitialAd();
            },
          );
          Get.back();
          ad.show();
        },
        onAdFailedToLoad: (err) {
          Get.back();
          log('Failed to load an interstitial ad: ${err.message}');
          onComplete();
        },
      ),
    );
  }
  static void precacheNativeAd() {
    log("Pre cache native ad - id: ${Config.nativeId}");
    if(Config.hideads) return ;

    _nativeAd= NativeAd(
      // factoryId: "yourFactoryId",
        adUnitId: "/21775744923/example/native",
        listener: NativeAdListener(
          onAdLoaded: (ad) {
            log('$NativeAd loaded.');
            _nativeAdLoaded=true;

          },
          onAdFailedToLoad: (ad, error) {
            // Dispose the ad here to free resources.
            _resetNativeAd();
            debugPrint('$NativeAd failed to load: $error');

          },
        ),
        request: const AdManagerAdRequest(),
        // Styling
        nativeTemplateStyle: NativeTemplateStyle(
          // Required: Choose a template.
          templateType: TemplateType.small,

        ))
      ..load();
  }
  static void _resetNativeAd(){
   _nativeAd?.dispose();
    _nativeAd=null;
    _nativeAdLoaded = false;
  }
 /// Loads a native ad.
 /// ca-app-pub-3940256099942544/2247696110
 static NativeAd? loadNativeAd({required NativeAdController adController}) {
   if(Config.hideads) return null;
   if(_nativeAdLoaded && _nativeAd != null){
   adController.adLoaded.value=true;
     return _nativeAd;
   }
     return NativeAd(
       // factoryId: "yourFactoryId",
         adUnitId: "/21775744923/example/native",
         listener: NativeAdListener(
           onAdLoaded: (ad) {
             log('$NativeAd loaded.');
             adController.adLoaded.value=true;
             _resetNativeAd();
             precacheNativeAd();
           },
           onAdFailedToLoad: (ad, error) {
             // Dispose the ad here to free resources.
             _resetNativeAd();
             debugPrint('$NativeAd failed to load: $error');

           },
         ),
         request: const AdManagerAdRequest(),
         // Styling
         nativeTemplateStyle: NativeTemplateStyle(
           // Required: Choose a template.
           templateType: TemplateType.small,

         ))
       ..load();
   }

  static void _resetRewardedAd(){
    _rewardedAd?.dispose();
    _rewardedAd=null;
    _rewardedAdLoaded = false;
  }
 static void  showRewardedAd({required VoidCallback onComplete}) {
   try {
     MyDialogs.showProgress();
     RewardedAd.load(
       adUnitId: "/21775744923/example/rewarded",
       request: AdRequest(),
       rewardedAdLoadCallback: RewardedAdLoadCallback(
         onAdLoaded: (ad) {
           Get.back();
           ad.show(onUserEarnedReward:
               (AdWithoutView ad, RewardItem rewardItem) {
             onComplete();
           },);
         },
         onAdFailedToLoad: (err) {
           Get.back();
           log('Failed to load an rewarded ad: ${err.message}');
         },
       ),
     );
   }catch (e, stack) {
     print('RewardedAd.load CRASHED: $e');
     print('Stack: $stack');
     Get.back();  // force dismiss if possible
   }
 }
}
// class AppOpenAdManager{
//  static AppOpenAd? _appOpenAd;
//  static bool _isShowingAd = false;
//   /// Maximum duration allowed between loading and showing the ad.
// static  final Duration maxCacheDuration = Duration(hours: 4);
//
//   /// Keep track of load time so we don't show an expired ad.
//  static DateTime? _appOpenLoadTime;
//
//
//   /// Load an AppOpenAd.
//   static   loadAd() {
//     AppOpenAd.loadWithAdManagerAdRequest(
//       adUnitId: "/21775744923/example/app-open",
//       adManagerAdRequest: AdManagerAdRequest(),
//       adLoadCallback: AppOpenAdLoadCallback(
//         onAdLoaded: (ad) {
//           print('$ad loaded');
//           _appOpenLoadTime = DateTime.now();
//           _appOpenAd = ad;
//         },
//         onAdFailedToLoad: (error) {
//           print('AppOpenAd failed to load: $error');
//           // Handle the error.
//         },
//       ),
//     );
//
//   }
//   /// Whether an ad is available to be shown.
//  static bool get isAdAvailable {
//     return _appOpenAd != null;
//   }
//
//   static showAdIfAvailable() {
//     if (!isAdAvailable) {
//       print('Tried to show ad before available.');
//       loadAd();
//       return;
//     }
//     if (_isShowingAd) {
//       print('Tried to show ad while already showing an ad.');
//       return;
//     }
//     if (DateTime.now().subtract(maxCacheDuration).isAfter(_appOpenLoadTime!)) {
//       print('Maximum cache duration exceeded. Loading another ad.');
//       _appOpenAd!.dispose();
//       _appOpenAd = null;
//       loadAd();
//       return;
//     }
//     // Set the fullScreenContentCallback and show the ad.
//     _appOpenAd!.fullScreenContentCallback = FullScreenContentCallback(
//       onAdShowedFullScreenContent: (ad) {
//         _isShowingAd = true;
//         print('$ad onAdShowedFullScreenContent');
//       },
//       onAdFailedToShowFullScreenContent: (ad, error) {
//         print('$ad onAdFailedToShowFullScreenContent: $error');
//         _isShowingAd = false;
//         ad.dispose();
//         _appOpenAd = null;
//       },
//       onAdDismissedFullScreenContent: (ad) {
//         print('$ad onAdDismissedFullScreenContent');
//         _isShowingAd = false;
//         ad.dispose();
//         _appOpenAd = null;
//         loadAd();
//       },
//     );
//   }
// }
// class AppLifecycleReactor {
//   final AppOpenAdManager appOpenAdManager;
//
//   AppLifecycleReactor({required this.appOpenAdManager});
//
//   void listenToAppStateChanges() {
//     AppStateEventNotifier.startListening();
//     AppStateEventNotifier.appStateStream
//         .forEach((state) => _onAppStateChanged(state));
//   }
//
//   void _onAppStateChanged(AppState appState) {
//     // Try to show an app open ad if the app is being resumed and
//     // we're not already showing an app open ad.
//     if (appState == AppState.foreground) {
//       AppOpenAdManager.showAdIfAvailable();
//     }
//   }
// }