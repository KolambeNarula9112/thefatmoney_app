import 'dart:ui';

import 'package:flutter/material.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_theme.dart';

class GetTradeWidget extends StatelessWidget {
  final Map<String, dynamic> cardData;
  const GetTradeWidget({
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
                  width: 1.5,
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
        cardData['image'] ?? 'assets/logo.png', 
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
      ),
    );
  }

  // Widget for content card (your original design)
  Widget _buildContentCard() {
    // Get the correct image path - check both 'image' and 'imagePath' keys
    String imagePath = cardData['image'] ?? cardData['imagePath'] ?? 'assets/logo.png';
    
    return Stack(
      children: [
        // Background image
        Positioned(
          right: 0,
          top: 30,
          bottom: 0,
          child: Image.asset(
            imagePath,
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
                    _buildRichText(),
                    const SizedBox(height: 2),
                    Text(
                      cardData['subtitle'] ?? cardData['description'] ?? '',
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
                        cardData['buttonText'] ?? 'Start Now',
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

  Widget _buildRichText() {
    String title = cardData['title'] ?? '';
    List<String> titleHighlights = List<String>.from(cardData['titleHighlight'] ?? []);
    List<Color> highlightColors = List<Color>.from(cardData['highlightColors'] ?? []);
    
    if (titleHighlights.isEmpty) {
     
      return Text(
        title,
        style: const TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      );
    }

    List<TextSpan> spans = [];
    String remainingText = title;
    
    for (int i = 0; i < titleHighlights.length; i++) {
      String highlight = titleHighlights[i];
      Color highlightColor = i < highlightColors.length 
          ? highlightColors[i] 
          : colors.yellow;
      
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
        style: const TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
        children: spans,
      ),
    );
  }
}
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       margin: const EdgeInsets.symmetric(vertical: 5, horizontal: 14),
//       padding: const EdgeInsets.all(10),
//       height: 180, // fixed height to maintain consistent layout
//       decoration: AppTheme.loanTheme.copyWith(
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: colors.white.withOpacity(0.2), width: 1.5),
//       ),
//       child: Stack(
//         children: [
//           // Image positioned at top-right corner
//           Positioned(
//             right: 0,
//             top: 30,
//             bottom: 0,
//             // bottom: 5,
//             child: Image.asset(
//               AssetUrl.tradecardimage,
//               height: 150,
//               width: 170,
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
//                             fontSize: 21,
//                             fontWeight: FontWeight.w600,
//                             color: Colors.white,
//                           ),
//                           children: [
//                             const TextSpan(
//                               text: 'Start ',
//                             ),
//                             TextSpan(
//                               text: 'Trading ',
//                               style: TextStyle(color: Colors.blue),
//                             ),
//                             const TextSpan(text: '& '),
//                             TextSpan(
//                               text: 'Unlock ',
//                               style: TextStyle(color: colors.yellow),
//                             ),
//                             const TextSpan(text: '\nExclusive Offers!'),
//                           ],
//                         ),
//                       ),
//                       const SizedBox(height: 4),
//                       const Text(
//                         "Don't Miss Out – Start  \nTrading Today! ✅",
//                         style: TextStyle(
//                           fontSize: 13,
//                           fontWeight: FontWeight.w400,
//                           color: Colors.white,
//                         ),
//                       ),
//                       const SizedBox(height: 8),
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
//                           "Start Now",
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
