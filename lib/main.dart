import 'package:flutter/material.dart';
import 'package:math_expressions/math_expressions.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Calculator(),
    );
  }
}

class Calculator extends StatefulWidget {
  const Calculator({super.key});

  @override
  State<Calculator> createState() => _CalculatorState();
}

class _CalculatorState extends State<Calculator> {

  bool isFinalAnswer = false;

  final TextEditingController inputController =
  TextEditingController();

  String userInput = '';
  String answer = '';

  void calculate() {

    try {

      if (userInput.isEmpty) return;

      String input = userInput;

      if (!input.contains(RegExp(r'[+\-×÷%]'))) {
        answer = '';
        return;
      }

      List<String> operators = [
        "+",
        "-",
        "×",
        "÷",
        "%"
      ];

      String lastChar =
      input[input.length - 1];

      if (operators.contains(lastChar)) {

        input =
            input.substring(
                0,
                input.length - 1
            );
      }

      input = input
          .replaceAll("×", "*")
          .replaceAll("÷", "/");

      Parser p = Parser();

      Expression exp = p.parse(input);

      ContextModel cm = ContextModel();

      double result =
      exp.evaluate(
          EvaluationType.REAL,
          cm
      );

      if (result % 1 == 0) {

        answer =
            result.toInt().toString();

      } else {

        answer = result.toString();
      }

    } catch (e) {

      answer = "Error";
    }
  }

  void buttonPresses(String value) {

    setState(() {

      List<String> operators = [
        "+",
        "-",
        "×",
        "÷",
        "%"
      ];

      isFinalAnswer = false;

      if (value == "AC") {

        userInput = '';
        answer = '';
      }

      else if (value == "DEL") {

        if (userInput.isNotEmpty) {

          userInput =
              userInput.substring(
                  0,
                  userInput.length - 1
              );

          calculate();
        }
      }

      else if (value == "=") {

        if (userInput.isEmpty) return;

        if (!userInput.contains(
            RegExp(r'[+\-×÷%]'))) {
          return;
        }

        String lastChar =
        userInput[userInput.length - 1];

        if (operators.contains(lastChar)) {
          return;
        }

        isFinalAnswer = true;
      }

      else if (operators.contains(value)) {

        if (userInput.isEmpty &&
            value == "-") {

          userInput = "-";
        }

        else if (userInput.isEmpty) {
          return;
        }

        else {

          String lastChar =
          userInput[userInput.length - 1];

          if (operators.contains(lastChar)) {

            userInput =
                userInput.substring(
                    0,
                    userInput.length - 1
                ) + value;

          } else {

            userInput += value;
          }
        }
      }

      else {

        if (userInput == "0" &&
            value == "0") {
          return;
        }

        if (userInput == "0" &&
            value != "." &&
            !operators.contains(value)) {

          userInput = value;

        } else {

          final cursorPos =
              inputController.selection.baseOffset;

          final newText =
          userInput.replaceRange(
            cursorPos,
            cursorPos,
            value,
          );

          userInput = newText;

          inputController.text = userInput;

          inputController.selection =
              TextSelection.collapsed(
                offset: cursorPos + value.length,
              );
        }

        calculate();
      }

      inputController.text = userInput;

      inputController.selection =
          TextSelection.fromPosition(
            TextPosition(
              offset:
              inputController.text.length,
            ),
          );
    });
  }

  Widget buildButton(
      dynamic content, {
        String? value,
        Color? bgColor,
        Color? textColor,
        double textSize = 26,
        int flex = 1,
      }) {

    return Expanded(
      flex: flex,
      child: Padding(
        padding: EdgeInsets.zero,
        child: SizedBox(
          height: double.infinity,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor:
              bgColor ?? Colors.white,

              shape: RoundedRectangleBorder(
                borderRadius:
                BorderRadius.circular(0),

                side: BorderSide(
                  color: Color(0xFFe8e9eb),
                  width: 0.5,
                ),
              ),
            ),

            onPressed: () => buttonPresses(
              value ?? content.toString(),
            ),

            child: content is Widget
                ? content
                : Text(
              content,
              style: TextStyle(
                fontSize: textSize,
                fontWeight:
                FontWeight.w500,
                color:
                textColor ??
                    Colors.black,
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

      backgroundColor: Colors.white,

      body: Column(

        children: [

          Expanded(

            child: Container(

              padding:
              const EdgeInsets.all(10),

              alignment:
              Alignment.bottomRight,

              child: Column(

                mainAxisAlignment:
                MainAxisAlignment.end,

                crossAxisAlignment:
                CrossAxisAlignment.end,

                children: [

                  SizedBox(

                    height: 80,

                    child: TextField(

                      controller:
                      inputController,
                      readOnly: true,
                      showCursor: true,
                      enableInteractiveSelection: true,

                      onChanged: (value) {

                        setState(() {

                          userInput = value;

                          calculate();
                        });
                      },

                      textAlign:
                      TextAlign.right,

                      maxLines: 1,

                      expands: false,

                      cursorColor:
                      Colors.black,

                      keyboardType:
                      TextInputType.number,

                      style: TextStyle(

                        fontSize:
                        userInput.length > 12
                            ? 40
                            : userInput.length > 20
                            ? 32
                            : 56,

                        color: Colors.black,
                      ),

                      decoration:
                      const InputDecoration(
                        border:
                        InputBorder.none,
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),

                  AnimatedDefaultTextStyle(

                    duration:
                    const Duration(
                        milliseconds: 200),

                    style: TextStyle(

                      fontSize:
                      answer.isEmpty
                          ? 0
                          : isFinalAnswer
                          ? 56
                          : 36,

                      color: Colors.black,

                      fontWeight:
                      FontWeight.bold,
                    ),

                    child: Text(answer),
                  ),
                ],
              ),
            ),
          ),

          Expanded(

            flex: 2,

            child: Column(

              children: [

                Expanded(

                  child: Row(

                    children: [

                      buildButton(
                        "AC",
                        textSize: 22,
                        bgColor:
                        Colors.grey[300],
                      ),

                      buildButton(

                        Icon(
                          Icons.backspace,
                          size: 22.5,
                          color: Colors.black,
                        ),

                        value: "DEL",

                        bgColor:
                        Colors.grey[300],
                      ),

                      buildButton(

                        FaIcon(
                          FontAwesomeIcons.percent,
                          size: 22.5,
                          color: Colors.black,
                        ),

                        value: "%",

                        bgColor:
                        Colors.grey[300],
                      ),

                      buildButton(

                        FaIcon(
                          FontAwesomeIcons.divide,
                          size: 22.5,
                          color: Colors.white,
                        ),

                        value: "÷",

                        bgColor:
                        const Color(
                            0xFF2471ED),
                      ),
                    ],
                  ),
                ),

                Expanded(

                  child: Row(

                    children: [

                      buildButton("7"),
                      buildButton("8"),
                      buildButton("9"),

                      buildButton(

                        FaIcon(
                          FontAwesomeIcons.multiply,
                          size: 22.5,
                          color: Colors.white,
                        ),

                        value: "×",

                        bgColor:
                        const Color(
                            0xFF2471ED),
                      ),
                    ],
                  ),
                ),

                Expanded(

                  child: Row(

                    children: [

                      buildButton("4"),
                      buildButton("5"),
                      buildButton("6"),

                      buildButton(

                        FaIcon(
                          FontAwesomeIcons.minus,
                          size: 22.5,
                          color: Colors.white,
                        ),

                        value: "-",

                        bgColor:
                        const Color(
                            0xFF2471ED),
                      ),
                    ],
                  ),
                ),

                Expanded(

                  child: Row(

                    children: [

                      buildButton("1"),
                      buildButton("2"),
                      buildButton("3"),

                      buildButton(

                        FaIcon(
                          FontAwesomeIcons.plus,
                          size: 22.5,
                          color: Colors.white,
                        ),

                        value: "+",

                        bgColor:
                        const Color(
                            0xFF2471ED),
                      ),
                    ],
                  ),
                ),

                Expanded(

                  child: Row(

                    children: [

                      buildButton(
                        "0",
                        flex: 2,
                      ),

                      buildButton("."),

                      buildButton(

                        FaIcon(
                          FontAwesomeIcons.equals,
                          size: 22.5,
                          color: Colors.white,
                        ),

                        value: "=",

                        bgColor:
                        const Color(
                            0xFF2471ED),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}