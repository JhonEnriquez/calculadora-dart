import 'package:calculator/button_values.dart';
import 'package:flutter/material.dart';

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  String number1 = ''; // primer número
  String operand = ''; // operador
  String number2 = ''; // segundo número

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final displayText = (number1.isEmpty && operand.isEmpty && number2.isEmpty)
        ? "0"
        : "$number1$operand$number2";

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // output
            Expanded(
              child: SingleChildScrollView(
                reverse: true,
                child: Container(
                  alignment: Alignment.bottomRight,
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    displayText,
                    style: const TextStyle(
                      fontSize: 48,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.end,
                  ),
                ),
              ),
            ),
            // buttons
            Wrap(
              children: Btn.buttonValues
                  .map(
                    (value) => SizedBox(
                      width: value == Btn.n0
                          ? screenSize.width / 2
                          : screenSize.width / 4,
                      height: screenSize.width / 5,
                      child: buildButton(value),
                    ),
                  )
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildButton(String value) {
    return Padding(
      padding: const EdgeInsets.all(4.0),
      child: Material(
        color: getBtnColor(value),
        clipBehavior: Clip.hardEdge,
        shape: OutlineInputBorder(
          borderSide: const BorderSide(color: Colors.white24),
          borderRadius: BorderRadius.circular(100),
        ),
        child: InkWell(
          onTap: () => onBtnTap(value),
          child: Center(
            child: Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 24,
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ################
  void onBtnTap(String value) {
    if (value == Btn.del) {
      delete();
      return;
    }
    if (value == Btn.clr) {
      clearAll();
      return;
    }
    if (value == Btn.per) {
      convertToPercentage();
      return;
    }
    if (value == Btn.calculate) {
      calculate();
      return;
    }
    appendValue(value);
  }

  // #################
  // Calcular resultado
  void calculate() {
    if (number1.isEmpty || operand.isEmpty || number2.isEmpty) return;

    final double num1 = double.parse(number1);
    final double num2 = double.parse(number2);

    double result = 0.0;
    switch (operand) {
      case Btn.add:
        result = num1 + num2;
        break;
      case Btn.subtract:
        result = num1 - num2;
        break;
      case Btn.multiply:
        result = num1 * num2;
        break;
      case Btn.divide:
        if (num2 == 0) {
          number1 = "Error";
          operand = "";
          number2 = "";
          setState(() {});
          return;
        }
        result = num1 / num2;
        break;
    }

    setState(() {
      number1 = "$result";
      if (number1.endsWith(".0")) {
        number1 = number1.substring(0, number1.length - 2);
      }
      operand = "";
      number2 = "";
    });
  }

  // #################
  // Convertir a porcentaje
  void convertToPercentage() {
    if (operand.isEmpty && number1.isNotEmpty) {
      // Aplicar % al primer número
      if (double.tryParse(number1) != null) {
        final number = double.parse(number1);
        setState(() {
          number1 = "${number / 100}";
        });
      }
    } else if (number2.isNotEmpty) {
      // Aplicar % al segundo número
      if (double.tryParse(number2) != null) {
        final number = double.parse(number2);
        setState(() {
          number2 = "${number / 100}";
        });
      }
    }
  }

  // #################
  void clearAll() {
    setState(() {
      number1 = '';
      operand = '';
      number2 = '';
    });
  }

  // #################
  void delete() {
    if (number2.isNotEmpty) {
      number2 = number2.substring(0, number2.length - 1);
    } else if (operand.isNotEmpty) {
      operand = '';
    } else if (number1.isNotEmpty) {
      number1 = number1.substring(0, number1.length - 1);
    }
    setState(() {});
  }

  // #################
  void appendValue(String value) {
    if (value != Btn.dot && int.tryParse(value) == null) {
      // Es operador
      if (number1.isEmpty) return; // No poner operador si no hay primer número
      if (number2.isNotEmpty) {
        // Si ya hay segundo número, calcular antes de cambiar operador
        calculate();
      }
      operand = value;
    } else {
      // Es número o punto
      String target = operand.isEmpty ? number1 : number2;
      if (value == Btn.dot && target.contains(Btn.dot)) return;
      if (value == Btn.dot && (target.isEmpty || target == Btn.n0)) {
        value = "0.";
      }
      if (operand.isEmpty) {
        number1 += value;
      } else {
        number2 += value;
      }
    }
    setState(() {});
  }

  // ################
  Color getBtnColor(String value) {
    return [Btn.del, Btn.clr].contains(value)
        ? Colors.blueGrey
        : [
            Btn.per,
            Btn.multiply,
            Btn.add,
            Btn.subtract,
            Btn.divide,
            Btn.calculate
          ].contains(value)
            ? Colors.orange
            : Colors.black87;
  }
}
