import 'package:flutter/material.dart';

class LoanBannerCard extends StatelessWidget {
  const LoanBannerCard({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      margin: EdgeInsets.symmetric(vertical: 14, horizontal: 14),
      padding: EdgeInsets.symmetric(horizontal: 4, vertical: 10),
      decoration: BoxDecoration(
          color: Colors.lightBlueAccent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
              color: isDark
                  ? const Color(0xFFB0B0B0).withOpacity(0.2)
                  : Colors.transparent.withOpacity(0.2))),
      child: Row(
        children: [
          Expanded(flex: 2, child: SizedBox()),
          Expanded(
            flex: 3,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.only(top: 0),
                  child: Text(
                    "Apply Now & Enjoy Exclusive Benefits! ",
                    style: TextStyle(
                      fontSize: 20.83,
                      fontWeight: FontWeight.w400,
                      color: !isDark ? Colors.white : const Color(0xFF343434),
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.only(bottom: 10, top: 6),
                  child: Text(
                    "Get Loans Up to ₹50 Lakhs",
                    style: TextStyle(
                      fontSize: 8.27,
                      fontWeight: FontWeight.w400,
                      color: !isDark ? Colors.white : const Color(0xFF343434),
                    ),
                  ),
                ),
                InkWell(
                  onTap: () {},
                  child: Container(
                      padding:
                          EdgeInsets.symmetric(vertical: 6, horizontal: 10),
                      decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(4),
                          color: Colors.white),
                      child: Text(
                        "Apply Now",
                        style: TextStyle(
                            fontSize: 7.91,
                            color: Color(0xFF895CC4),
                            fontWeight: FontWeight.w600),
                      )),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
