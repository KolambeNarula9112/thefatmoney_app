import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:math_expressions/math_expressions.dart';

import '../common_widgets.dart';

class Calculator extends StatefulWidget {
  Function(String?)? onOk;

  Calculator({super.key, required this.onOk});

  @override
  State<Calculator> createState() => _CalculatorState();
}

class _CalculatorState extends State<Calculator> {
  // List<int> keypad = [7, 8, 9, 4, 5, 6, 1, 2, 3, 0, 00, 000];
  double keypadWidth = 0.64; //0.66
  double operatorsWidth = 0.16; //0.14
  String expression = "";
  String result = "";

  evaluateExpression() {
    if (expression.isNotEmpty) {
      Parser p = Parser();
      Expression exp = p.parse(expression);
      ContextModel cm = ContextModel();
      double eval = exp.evaluate(EvaluationType.REAL, cm);
      String r = eval.toString();
      if (eval.toString().split('.0').length > 0) {
        r = r.split('.')[0];
      }
      setState(() {
        result = "=$r";
      });
    }
  }

  Widget buildRow(String n1, String n2, String n3) {
    return Container(
      width: Get.width * keypadWidth,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          GestureDetector(
            onTap: () {
              setState(() {
                expression = expression + n1;
              });
            },
            child: Container(
              padding: EdgeInsets.symmetric(
                  vertical: 10, horizontal: Get.width * 0.09),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                n1,
                style: TextStyle(
                  fontSize: 20,
                ),
              ),
            ),
          ),
          GestureDetector(
            onTap: () {
              setState(() {
                expression = expression + n2;
              });
            },
            child: Container(
              padding: EdgeInsets.symmetric(
                  vertical: 10,
                  horizontal: n2 == '00' ? Get.width * 0.08 : Get.width * 0.09),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                n2,
                style: TextStyle(
                  fontSize: 20,
                ),
              ),
            ),
          ),
          GestureDetector(
            onTap: () {
              setState(() {
                expression = expression + n3;
              });
            },
            child: Container(
              padding: EdgeInsets.symmetric(
                  vertical: 10,
                  horizontal:
                      n3 == '000' ? Get.width * 0.06 : Get.width * 0.09),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                n3,
                style: TextStyle(
                  fontSize: 20,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(); //TODO: enable calculator with dark theme support
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20),
      margin: EdgeInsets.only(top: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Color(0xFFBBBBBB),
        ),
        gradient: LinearGradient(
          colors: [
            Color(0xFFEEF5FF),
            Color(0xFF9EC5FF),
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Color(0xFF898A8D).withOpacity(0.12),
                    spreadRadius: 0,
                    blurRadius: 2.8,
                    offset: Offset(0, 3), // changes position of shadow
                  ),
                ]),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  expression,
                  style: TextStyle(color: Color(0xFF606060), fontSize: 16),
                ),
                Text(
                  '$result',
                  style: TextStyle(fontSize: 16),
                ),
              ],
            ),
          ),
          SizedBox(height: 16),
          Row(
            children: [
              Column(
                children: [
                  Container(
                    width: Get.width * keypadWidth,
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        GestureDetector(
                          onTap: () {
                            setState(() {
                              expression = "";
                              result = "";
                            });
                          },
                          child: Icon(Icons.clear_all),
                        ),
                        GestureDetector(
                          onTap: () {
                            setState(() {
                              expression = "/";
                            });
                          },
                          child: Text(
                            '/',
                            style: TextStyle(fontSize: 25),
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            setState(() {
                              expression = "*";
                            });
                          },
                          child: Text(
                            'X',
                            style: TextStyle(fontSize: 25),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 12),
                  buildRow('7', '8', '9'),
                  SizedBox(height: 10),
                  buildRow('4', '5', '6'),
                  SizedBox(height: 10),
                  buildRow('1', '2', '3'),
                  SizedBox(height: 10),
                  buildRow('0', '00', '000'),
                  // Expanded(
                  //   child: GridView.builder(
                  //     gridDelegate:
                  //         const SliverGridDelegateWithFixedCrossAxisCount(
                  //       crossAxisCount: 3,
                  //       // childAspectRatio: 3 / 2,
                  //       crossAxisSpacing: 1, // Spacing between columns
                  //       mainAxisSpacing: 1, // Spacing between rows
                  //     ),
                  //     itemCount: keypad.length,
                  //     itemBuilder: (BuildContext ctx, index) {
                  //       return Container(
                  //         alignment: Alignment.center,
                  //         width: Get.width*0.20,
                  //         decoration: BoxDecoration(
                  //           color: Colors.white,
                  //           borderRadius: BorderRadius.circular(12),
                  //         ),
                  //         child: Text(
                  //           keypad[index].toString(),
                  //           style: TextStyle(fontSize: 20),
                  //         ),
                  //       );
                  //     },
                  //   ),
                  // )
                ],
              ),
              Container(
                width: Get.width * operatorsWidth,
                margin: EdgeInsets.only(left: 12),
                // padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    Padding(
                      padding: EdgeInsets.fromLTRB(12, 12, 12, 0),
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            expression = expression + "+";
                          });
                        },
                        child: Text(
                          '+',
                          style: TextStyle(fontSize: 25),
                        ),
                      ),
                    ),
                    SizedBox(height: 24),
                    Padding(
                      padding: EdgeInsets.fromLTRB(12, 0, 12, 0),
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            expression = expression + "-";
                          });
                        },
                        child: Text(
                          '-',
                          style: TextStyle(fontSize: 25),
                        ),
                      ),
                    ),
                    SizedBox(height: 24),
                    Padding(
                      padding: EdgeInsets.fromLTRB(12, 0, 12, 0),
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            expression = expression + ".";
                          });
                        },
                        child: Text(
                          '.',
                          style: TextStyle(fontSize: 25),
                        ),
                      ),
                    ),
                    SizedBox(height: 24),
                    Padding(
                      padding: EdgeInsets.fromLTRB(12, 0, 12, 0),
                      child: GestureDetector(
                        onTap: () {
                          evaluateExpression();
                        },
                        child: Text(
                          '=',
                          style: TextStyle(fontSize: 25),
                        ),
                      ),
                    ),
                    SizedBox(height: 24),
                    commonWidgets.primaryButton(
                      true,
                      onTap: () {
                        evaluateExpression();
                        widget.onOk!(result.length > 0
                            ? result.substring(1)
                            : expression.length > 0
                                ? expression
                                : "");
                      },
                      eventName: 'OK',
                      width: Get.width * operatorsWidth,
                    )
                  ],
                ),
              )
            ],
          )
        ],
      ),
    );
  }
}
