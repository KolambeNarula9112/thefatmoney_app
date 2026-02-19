import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_theme.dart';

class GetLoansWidget extends StatelessWidget {
  final Map<String, dynamic> cardData;
  
  const GetLoansWidget({
    Key? key,
    required this.cardData,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 5, horizontal: 14),
      padding: cardData['type'] == 'image' ? EdgeInsets.zero : const EdgeInsets.all(10),
      height: 180,
      decoration: cardData['type'] == 'image' 
          ? BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: colors.white.withOpacity(0.2), width: 1.5),
            )
          :   BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    colors.linearGradient1,
                    colors.linearGradient2,
                    colors.linearGradient1,
                  ],
                ),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: colors.white.withOpacity(0.2),
                  width: 1.5.w,
                ),
              ),
      child: cardData['type'] == 'image' 
          ? _buildImageCard() 
          : _buildContentCard(),
    );
  }

  // Widget for image-only card
  Widget _buildImageCard() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Image.asset(
        cardData['image'],
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
      ),
    );
  }

  Widget _buildContentCard() {
    return Stack(
      children: [
        // Background image
        Positioned(
          right: 0,
          top: 30,
          bottom: 0,
          child: Image.asset(
            cardData['image'],
            height: 120,
            width: 150,
            fit: BoxFit.cover,
          ),
        ),
        // Content
        Positioned.fill(
          child: Row(
            children: [
              Expanded(
                flex: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    RichText(
                      text: TextSpan(
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                        children: [
                          TextSpan(text: cardData['title']),
                          TextSpan(
                            text: cardData['highlight'],
                            style: TextStyle(color: colors.yellow),
                          ),
                          TextSpan(text: cardData['subtitle']),
                        ],
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      cardData['description'],
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 10),
                    ElevatedButton(
                      onPressed: () {

                        print("Pressed: ${cardData['buttonText']}");
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: colors.yellow,
                        padding: const EdgeInsets.symmetric(
                          vertical: 6,
                          horizontal: 20,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                        elevation: 0,
                        minimumSize: const Size(0, 28),
                      ),
                      child: Text(
                        cardData['buttonText'],
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Colors.black,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
// class GetLoansWidget extends StatelessWidget {
//   const GetLoansWidget({Key? key}) : super(key: key);

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       margin: const EdgeInsets.symmetric(vertical: 5, horizontal: 14),
//       padding: const EdgeInsets.all(10),
//       height: 180, // fixed height to maintain consistent layout
//        decoration: AppTheme.loanTheme.copyWith(
//               borderRadius: BorderRadius.circular(12),
//               border:
//                   Border.all(color: colors.white.withOpacity(0.2), width: 1.5),
//             ),
//       child: Stack(
//         children: [
//           // Image positioned at top-right corner
//           Positioned(
//             right: 0,
//             top: 30,
//             bottom: 0,
//             // bottom: 5,
//             child: Image.asset(
//               AssetUrl.loansimage,
//               height: 120,
//               width: 150,
//               fit: BoxFit.cover,
//             ),
//           ),

//           // Text + button layout
//           Positioned.fill(
//             child: Row(
//               children: [
             
//                 Expanded(
//                   flex: 3,
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       RichText(
//                         text: TextSpan(
//                           style: const TextStyle(
//                             fontSize: 24,
//                             fontWeight: FontWeight.w600,
//                             color: Colors.white,
//                           ),
//                           children: [
//                             const TextSpan(text: 'Get '),
//                             TextSpan(
//                               text: 'Loans ',
//                               style: TextStyle(color: colors.yellow),
//                             ),
//                             const TextSpan(
//                               text: 'Up To \n₹50 Lakhs',
//                             ),
//                           ],
//                         ),
//                       ),
//                       const SizedBox(height: 2),
//                       const Text(
//                         "Apply Now & Enjoy \nExclusive Benefits!",
//                         style: TextStyle(
//                           fontSize: 13,
//                           fontWeight: FontWeight.w500,
//                           color: Colors.white,
//                         ),
//                       ),
//                       const SizedBox(height: 10),
//                       ElevatedButton(
//                         onPressed: () {},
//                         style: ElevatedButton.styleFrom(
//                           backgroundColor: colors.yellow,
//                           padding: const EdgeInsets.symmetric(
//                             vertical: 6,
//                             horizontal: 20,
//                           ),
//                           shape: RoundedRectangleBorder(
//                             borderRadius: BorderRadius.circular(24),
//                           ),
//                           elevation: 0,
//                           minimumSize: const Size(0, 28),
//                         ),
//                         child: const Text(
//                           "Apply Now",
//                           style: TextStyle(
//                             fontSize: 12,
//                             fontWeight: FontWeight.w700,
//                             color: Colors.black,
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
               
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
