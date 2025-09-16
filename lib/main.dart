import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:math_expressions/math_expressions.dart';

void main() => runApp(const CalculatorApp());

class CalculatorApp extends StatelessWidget {
  const CalculatorApp({super.key});
  @override
  Widget build(BuildContext context) {
    return const GetMaterialApp(debugShowCheckedModeBanner: false, home: CalculatorScreen());
  }
}

class CalculatorController extends GetxController {
  var display = '0'.obs;

  bool _isOp(String s) => ['+', '-', '×', '÷', '*', '/'].contains(s);

  void press(String v) {
    String d = display.value;

    if (v == 'C') {
      display.value = '0';
      return;
    }
    if (v == 'DEL') {
      display.value = d.length > 1 ? d.substring(0, d.length - 1) : '0';
      return;
    }
    if (v == '=') {
      _calculate();
      return;
    }

    // prevent operator as first char (except minus for negative numbers)
    if (_isOp(v) && d == '0' && v != '-') return;

    // prevent two operators in a row -> replace last operator
    if (_isOp(v) && _isOp(d[d.length - 1])) {
      display.value = d.substring(0, d.length - 1) + v;
      return;
    }

    // dot logic: only one dot per number
    if (v == '.') {
      int lastOp = -1;
      for (int i = d.length - 1; i >= 0; i--) {
        if (_isOp(d[i])) {
          lastOp = i;
          break;
        }
      }
      String lastNum = (lastOp == -1) ? d : d.substring(lastOp + 1);
      if (lastNum.contains('.')) return; // already has dot
    }

    // normal append (replace leading zero)
    display.value = (d == '0' && v != '.') ? v : d + v;
  }

  void _calculate() {
    try {
      String exp = display.value;
      if (exp.isEmpty) return;
      // remove trailing operator if any
      if (_isOp(exp[exp.length - 1])) exp = exp.substring(0, exp.length - 1);

      exp = exp.replaceAll('×', '*').replaceAll('÷', '/').replaceAll('%', '/100');

      Parser p = Parser();
      Expression expression = p.parse(exp);
      double eval = expression.evaluate(EvaluationType.REAL, ContextModel());

      // format result: show integer without .0
      if (eval % 1 == 0) {
        display.value = eval.toInt().toString();
      } else {
        display.value = eval.toString();
      }
    } catch (e) {
      display.value = 'Error';
    }
  }
}

class CalculatorScreen extends StatelessWidget {
  const CalculatorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ctrl = Get.put(CalculatorController());
    final buttons = [
      'C', 'DEL', '%', '÷',
      '7', '8', '9', '×',
      '4', '5', '6', '-',
      '1', '2', '3', '+',
      '0', '.', '='
    ];

    Color btnColor(String b) {
      if (b == 'C') return Colors.red;
      if (b == 'DEL') return Colors.blueGrey;
      if (b == '=') return Colors.green;
      if (['+', '-', '×', '÷', '%'].contains(b)) return Colors.orange;
      return Colors.grey.shade800;
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              flex: 2,
              child: Container(
                padding: const EdgeInsets.all(20),
                alignment: Alignment.bottomRight,
                child: Obx(() => Text(ctrl.display.value, style: const TextStyle(fontSize: 48, color: Colors.white))),
              ),
            ),
            Expanded(
              flex: 5,
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: GridView.builder(
                  itemCount: buttons.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 4, crossAxisSpacing: 8, mainAxisSpacing: 8),
                  itemBuilder: (context, i) {
                    final b = buttons[i];
                    return ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: btnColor(b), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                      onPressed: () => ctrl.press(b),
                      child: Text(b, style: const TextStyle(fontSize: 22, color: Colors.white)),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
