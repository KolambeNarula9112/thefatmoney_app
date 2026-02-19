import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/constants/asset_url.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_theme.dart';


class GetInsuranceWidget extends StatelessWidget {
  final Map<String, dynamic> cardData;
  
  const GetInsuranceWidget({
    Key? key,
    required this.cardData,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin:  EdgeInsets.symmetric(vertical: 5.h, horizontal: 14.w),
      padding: cardData['type'] == 'image' ? EdgeInsets.zero :  EdgeInsets.all(10.r),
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
        cardData['image'] ?? AssetUrl.umbrella,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
      ),
    );
  }

  // Widget for content card
  Widget _buildContentCard() {
    String imagePath = cardData['image'] ?? cardData['imagePath'] ?? AssetUrl.umbrella;
    
    return Stack(
      children: [
        // Background image
        Positioned(
          right: 0,
          top: 10,
          bottom: 10,
          child: Image.asset(
            imagePath,
            height: 40,
            width:  120,
            // fit: BoxFit.cover,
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
                    _buildRichText(),
                     SizedBox(height: 10.h),
                    Text(
                      cardData['subtitle'] ?? cardData['description'] ?? '',
                      style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w500,
                        color: colors.white,
                      ),
                    ),
                     SizedBox(height: 10.h),
                    ElevatedButton(
                      onPressed: () {
                        print("Pressed: ${cardData['buttonText']}");
                        // Handle button action based on card data
                        if (cardData['onButtonPressed'] != null) {
                          cardData['onButtonPressed']();
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: cardData['buttonColor'] ?? colors.yellow,
                        padding:  EdgeInsets.symmetric(
                          vertical: 6.h,
                          horizontal: 20.w,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                        elevation: 0,
                        minimumSize: const Size(0, 28),
                      ),
                      child: Text(
                        cardData['buttonText'] ?? 'Check Premium',
                        style: TextStyle(
                          fontSize: cardData['buttonFontSize']?.toDouble() ?? 11,
                          fontWeight: FontWeight.w700,
                          color: cardData['buttonTextColor'] ?? colors.iconDarkColor,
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

  Widget _buildRichText() {
    String title = cardData['title'] ?? '';
    List<String> titleHighlights = List<String>.from(cardData['titleHighlight'] ?? []);
    List<Color> highlightColors = List<Color>.from(cardData['highlightColors'] ?? []);
    
    if (titleHighlights.isEmpty) {
      // Fallback to simple text if no highlights
      return Text(
        title,
        style: TextStyle(
          color: Colors.white,
          fontSize: cardData['titleFontSize']?.toDouble() ?? 24,
          fontWeight: FontWeight.w500,
        ),
      );
    }

    List<TextSpan> spans = [];
    String remainingText = title;
    
    for (int i = 0; i < titleHighlights.length; i++) {
      String highlight = titleHighlights[i];
      Color highlightColor = i < highlightColors.length 
          ? highlightColors[i] 
          : Colors.yellow;
      
      int index = remainingText.indexOf(highlight);
      if (index != -1) {
        // Add text before highlight
        if (index > 0) {
          spans.add(TextSpan(
            text: remainingText.substring(0, index),
            style: const TextStyle(color: Colors.white),
          ));
        }
        
        // Add highlighted text
        spans.add(TextSpan(
          text: highlight,
          style: TextStyle(color: highlightColor),
        ));
        
        // Update remaining text
        remainingText = remainingText.substring(index + highlight.length);
      }
    }
    
    // Add any remaining text
    if (remainingText.isNotEmpty) {
      spans.add(TextSpan(
        text: remainingText,
        style: const TextStyle(color: Colors.white),
      ));
    }

    return RichText(
      text: TextSpan(
        style: TextStyle(
          color: Colors.white,
          fontSize: cardData['titleFontSize']?.toDouble() ?? 24,
          fontWeight: FontWeight.w500,
        ),
        children: spans,
      ),
    );
  }
}

// class GetInsuranceWidget extends StatelessWidget {
//   const GetInsuranceWidget({Key? key}) : super(key: key);

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       margin: const EdgeInsets.symmetric(vertical: 5, horizontal: 14),
//       padding: const EdgeInsets.all(10),
//       height: 180, 
//       decoration: AppTheme.loanTheme.copyWith(
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: colors.white.withOpacity(0.2), width: 1.5),
//       ),
//       child: Stack(
//         children: [
     
//           Positioned(
//             right: 0,
//             top: 10,
//             bottom: 10,
//             // bottom: 5,
//             child: Image.asset(
//               AssetUrl.umbrella,
//               height: 40,
//               width: 120,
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
//                           style: TextStyle(
//                               color: Colors.white,
//                               fontSize: 28,
//                               fontWeight: FontWeight.w500),
//                           children: [
//                             TextSpan(text: "Get"),
//                             TextSpan(
//                               text: "1 CRORE",
//                               style: TextStyle(color: Colors.yellow),
//                             ),
//                             TextSpan(text: " \n@Rs 490/month*"),
//                           ],
//                         ),
//                       ),
//                       const SizedBox(height: 4),
//                       Text(
//                         "TERM INSURANCE COVER",
//                         style: TextStyle(
//                           fontSize: 8,
//                           fontWeight: FontWeight.w500,
//                           color: colors.white,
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
//                         child: Text(
//                           "Check Premium",
//                           style: TextStyle(
//                             fontSize: 11,
//                             fontWeight: FontWeight.w700,
//                             color: colors.iconDarkColor,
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
