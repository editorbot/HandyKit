import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:torch_light/torch_light.dart';

class FlashlightScreen extends StatefulWidget {
  const FlashlightScreen({Key? key}) : super(key: key);

  @override
  State<FlashlightScreen> createState() => _FlashlightScreenState();
}

class _FlashlightScreenState extends State<FlashlightScreen> {
  bool isFlashlightOn = false;
  double brightness = 1.0;

  // Note: For actual flashlight functionality, you'll need to add:
  // torch_light: ^1.0.0 (in pubspec.yaml)
  // and import 'package:torch_light/torch_light.dart';

  Future<void> toggleFlashlight() async {
    setState(() {
      isFlashlightOn = !isFlashlightOn;
    });

    // Uncomment when torch_light package is added:
    try {
      if (isFlashlightOn) {
     await   TorchLight.enableTorch();
      } else {
      await  TorchLight.disableTorch();
      }
    } catch (e) {
      print('Could not enable flashlight: $e');
    }
  }

  @override
  void dispose() {
    // Uncomment when torch_light package is added:
    TorchLight.disableTorch();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: isFlashlightOn
                ? [const Color(0xFFFFFFFF), const Color(0xFFFFD700), const Color(0xFFFFA500)]
                : [const Color(0xFF1a1a2e), const Color(0xFF16213e), const Color(0xFF0f3460)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: Icon(
                        Icons.arrow_back,
                        color: isFlashlightOn ? Colors.black : Colors.white,
                        size: 28,
                      ),
                      onPressed: () => Navigator.pop(context),
                    ),
                    Text(
                      'Flashlight',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: isFlashlightOn ? Colors.black : Colors.white,
                      ),
                    ),
                    const SizedBox(width: 48),
                  ],
                ),
              ),
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Flashlight Icon/Button
                      GestureDetector(
                        onTap: toggleFlashlight,
                        child: Container(
                          width: 200,
                          height: 200,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isFlashlightOn
                                ? Colors.white
                                : Colors.white.withOpacity(0.1),
                            boxShadow: isFlashlightOn
                                ? [
                              BoxShadow(
                                color: const Color(0xFFFFD700).withOpacity(0.6),
                                blurRadius: 50,
                                spreadRadius: 20,
                              ),
                            ]
                                : null,
                          ),
                          child: Icon(
                            isFlashlightOn ? Icons.flashlight_on : Icons.flashlight_off,
                            size: 100,
                            color: isFlashlightOn ? const Color(0xFFFFD700) : Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(height: 40),
                      Text(
                        isFlashlightOn ? 'Tap to turn OFF' : 'Tap to turn ON',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          color: isFlashlightOn ? Colors.black : Colors.white,
                        ),
                      ),
                      const SizedBox(height: 60),
                      // Brightness Slider (visual only, actual control requires camera API)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 40),
                        child: Column(
                          children: [
                            Text(
                              'Brightness',
                              style: TextStyle(
                                fontSize: 16,
                                color: isFlashlightOn ? Colors.black : Colors.white,
                              ),
                            ),
                            const SizedBox(height: 16),
                            SliderTheme(
                              data: SliderThemeData(
                                activeTrackColor: const Color(0xFFFFD700),
                                inactiveTrackColor: isFlashlightOn
                                    ? Colors.grey[300]
                                    : Colors.white.withOpacity(0.3),
                                thumbColor: const Color(0xFFFFD700),
                                overlayColor: const Color(0xFFFFD700).withOpacity(0.3),
                              ),
                              child: Slider(
                                value: brightness,
                                min: 0.0,
                                max: 1.0,
                                divisions: 10,
                                label: '${(brightness * 100).round()}%',
                                onChanged: (value) {
                                  setState(() {
                                    brightness = value;
                                  });
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
