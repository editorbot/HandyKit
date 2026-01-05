import 'dart:math' as math;

import 'package:bassicity/main.dart';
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
      display=" 0";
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

  Widget buildScientificButton(String label, VoidCallback onPress) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Material(
          elevation: 4,
          borderRadius: BorderRadius.circular(25),
          color: const Color(0xFF4A90E2).withOpacity(0.2),
          child: InkWell(
            onTap: onPress,
            borderRadius: BorderRadius.circular(25),
            child: Container(
              height: 50,
              alignment: Alignment.center,
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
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
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF1a1a2e), Color(0xFF16213e), Color(0xFF0f3460)],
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
                      icon: const Icon(Icons.arrow_back, color: Colors.white, size: 28),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const Text(
                      'Calculator',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    IconButton(
                      icon: Icon(
                        isScientific ? Icons.calculate : Icons.science,
                        color: const Color(0xFF4A90E2),
                        size: 28,
                      ),
                      onPressed: () => setState(() => isScientific = !isScientific),
                    ),
                  ],
                ),
              ),
              // Display
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                height: 150,
                alignment: Alignment.bottomRight,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    if (operation != null && previousValue != null)
                      Text(
                        '$previousValue $operation',
                        style: TextStyle(
                          fontSize: 20,
                          color: Colors.white.withOpacity(0.6),
                        ),
                      ),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      reverse: true,
                      child: Expanded(
                        flex: 2,
                        child: Text(
                          display,
                          style:  TextStyle(
                            fontSize: 56,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // Mode Indicator
              Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    isScientific ? 'Scientific Mode' : 'Basic Mode',
                    style: const TextStyle(
                      fontSize: 14,
                      color: Color(0xFF4A90E2),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              // Scientific Panel
              if (isScientific) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          buildScientificButton('sin', () => handleScientific('sin')),
                          buildScientificButton('cos', () => handleScientific('cos')),
                          buildScientificButton('tan', () => handleScientific('tan')),
                          buildScientificButton('log', () => handleScientific('log')),
                        ],
                      ),
                      Row(
                        children: [
                          buildScientificButton('ln', () => handleScientific('ln')),
                          buildScientificButton('√', () => handleScientific('√')),
                          buildScientificButton('x²', () => handleScientific('x²')),
                          buildScientificButton('^', () => handleOperation('^')),
                        ],
                      ),
                      Row(
                        children: [
                          buildScientificButton('π', () => handleScientific('π')),
                          buildScientificButton('e', () => handleScientific('e')),
                          buildScientificButton('1/x', () => handleScientific('1/x')),
                          const Expanded(child: SizedBox()),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
              // Basic Buttons
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Row(
                        children: [
                          buildButton('C', handleClear,
                              color: const Color(0xFFFF6B6B).withOpacity(0.3)),
                          buildButton('⌫', handleBackspace,
                              color: const Color(0xFFFF6B6B).withOpacity(0.3)),
                          buildButton('÷', () => handleOperation('÷'),
                              color: const Color(0xFF4A90E2).withOpacity(0.4)),
                        ],
                      ),
                      Row(
                        children: [
                          buildButton('7', () => handleNumber('7')),
                          buildButton('8', () => handleNumber('8')),
                          buildButton('9', () => handleNumber('9')),
                          buildButton('×', () => handleOperation('×'),
                              color: const Color(0xFF4A90E2).withOpacity(0.4)),
                        ],
                      ),
                      Row(
                        children: [
                          buildButton('4', () => handleNumber('4')),
                          buildButton('5', () => handleNumber('5')),
                          buildButton('6', () => handleNumber('6')),
                          buildButton('-', () => handleOperation('-'),
                              color: const Color(0xFF4A90E2).withOpacity(0.4)),
                        ],
                      ),
                      Row(
                        children: [
                          buildButton('1', () => handleNumber('1')),
                          buildButton('2', () => handleNumber('2')),
                          buildButton('3', () => handleNumber('3')),
                          buildButton('+', () => handleOperation('+'),
                              color: const Color(0xFF4A90E2).withOpacity(0.4)),
                        ],
                      ),
                      Row(
                        children: [
                          buildButton('0', () => handleNumber('0')),
                          buildButton('.', handleDecimal),
                          buildButton('=', handleEquals,
                              color: const Color(0xFF4A90E2)),
                        ],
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