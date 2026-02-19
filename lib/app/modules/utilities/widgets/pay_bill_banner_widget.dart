import 'package:flutter/material.dart';
import 'package:pagepilot/widgets/page_pilot_banner.dart';

import '../../../theme/app_colors.dart';
import '../../../utils/deep_link/deep_link.dart';

class NewPayBillsWidget extends StatefulWidget {
  @override
  NewPayBillsWidgetState createState() => NewPayBillsWidgetState();
}

class NewPayBillsWidgetState extends State<NewPayBillsWidget> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return PagePilotBanner(
      identifier: "utility",
      backgroundcolor: Colors.transparent,
      titleStyle: TextStyle(color: Colors.cyan),
      descriptionStyle: TextStyle(color: Colors.black),
      itemHeight: 157,
      autoplay: true,
      deepLinkPrefix: "thefatmoney://",
      onDeeplinkTap: (String link) {
        DeepLink.handleDeepLinkRouting(action: link, fromScreen: "banner");
      },
      itemWidth: double.infinity,
      radius: 10,
      autoplayDelay: 5000,
      bottomIndicatorColor: colors.blueColor,
    );
  }
}
