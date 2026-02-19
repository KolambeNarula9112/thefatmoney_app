import 'package:card_swiper/card_swiper.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/loan_controller.dart';

class LoanCardSwiper extends StatelessWidget {
  final bool isDark; // To toggle the color of the container
  final LoanController
      loanController; // Assuming loanController is passed into the widget

  const LoanCardSwiper({
    Key? key,
    required this.isDark,
    required this.loanController,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 200,
      color: isDark ? Colors.transparent : Colors.white,
      child: Obx(
        () => Swiper(
          autoplay: loanController.stackedCards.length == 1
              ? false
              : loanController.isStackCardAutoPlayActive.value,
          autoplayDisableOnInteraction: true,
          autoplayDelay: 5000,
          duration: 1000,
          itemBuilder: (BuildContext context, int index) => GestureDetector(
            behavior: HitTestBehavior.translucent,
            onLongPress: () {
              loanController.isStackCardAutoPlayActive.value = false;
              loanController.isStackCardAutoPlayActive.refresh();
            },
            onLongPressEnd: (_) {
              loanController.isStackCardAutoPlayActive.value = true;
              loanController.isStackCardAutoPlayActive.refresh();
            },
            child: loanController.stackedCards[index],
          ),
          itemCount: loanController.stackedCards.length,
          layout: SwiperLayout.STACK,
          itemWidth: 350,
          axisDirection: AxisDirection.right,
          pagination: const SwiperPagination(
            builder: SwiperPagination.rect,
          ),
        ),
      ),
    );
  }
}
