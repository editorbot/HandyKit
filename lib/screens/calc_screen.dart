import 'dart:math' as math;

import 'package:flutter/material.dart';

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({Key? key}) : super(key: key);

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  String display = '0';
  String? previousValue;
  String? operation;
  bool shouldResetDisplay = false;
  bool isScientific = false;

  void handleNumber(String num) {
    setState(() {
      if (shouldResetDisplay) {
        display = num;
        shouldResetDisplay = false;
      } else {
        display = display == '0' ? num : display + num;
      }
    });
  }

  void handleDecimal() {
    setState(() {
      if (shouldResetDisplay) {
        display = '0.';
        shouldResetDisplay = false;
      } else if (!display.contains('.')) {
        display = display + '.';
      }
    });
  }

  void handleOperation(String op) {
    setState(() {
      if (previousValue != null && operation != null && !shouldResetDisplay) {
        handleEquals();
      }
      previousValue = display;
      operation = op;
      shouldResetDisplay = true;
    });
  }

  void handleEquals() {
    if (previousValue == null || operation == null) return;

    final prev = double.parse(previousValue!);
    final current = double.parse(display);
    double result = 0;

    switch (operation) {
      case '+':
        result = prev + current;
        break;
      case '-':
        result = prev - current;
        break;
      case '×':
        result = prev * current;
        break;
      case '÷':
        result = current != 0 ? prev / current : 0;
        break;
      case '^':
        result = math.pow(prev, current).toDouble();
        break;
    }

    setState(() {
      display = result.toString();
      previousValue = null;
      operation = null;
      shouldResetDisplay = true;
    });
  }

  void handleClear() {
    setState(() {
      display = '0';
      previousValue = null;
      operation = null;
      shouldResetDisplay = false;
    });
  }

  void handleBackspace() {
    setState(() {
      if (display.length > 1) {
        display = display.substring(0, display.length - 1);
      } else {
        display = '0';
      }
    });
  }

  void handleScientific(String func) {
    final current = double.parse(display);
    double result = 0;

    switch (func) {
      case 'sin':
        result = math.sin(current * math.pi / 180);
        break;
      case 'cos':
        result = math.cos(current * math.pi / 180);
        break;
      case 'tan':
        result = math.tan(current * math.pi / 180);
        break;
      case 'log':
        result = math.log(current) / math.ln10;
        break;
      case 'ln':
        result = math.log(current);
        break;
      case '√':
        result = math.sqrt(current);
        break;
      case 'x²':
        result = current * current;
        break;
      case '1/x':
        result = current != 0 ? 1 / current : 0;
        break;
      case 'π':
        setState(() {
          display = math.pi.toString();
        });
        return;
      case 'e':
        setState(() {
          display = math.e.toString();
        });
        return;
    }

    setState(() {
      display = result.toString();
      shouldResetDisplay = true;
    });
  }

  Widget buildButton(String label, VoidCallback onPress,
      {Color? color, Color? textColor}) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Material(
          elevation: 4,
          borderRadius: BorderRadius.circular(35),
          color: color ?? Colors.white.withOpacity(0.1),
          child: InkWell(
            onTap: onPress,
            borderRadius: BorderRadius.circular(35),
            child: Container(
              height: 70,
              alignment: Alignment.center,
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w600,
                  color: textColor ?? Colors.white,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // TODO: implement build
    throw UnimplementedError();
  }


}