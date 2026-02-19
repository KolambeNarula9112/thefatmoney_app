import 'package:flutter/material.dart';

abstract class Languages {
  static Languages? of(BuildContext context) {
    return Localizations.of<Languages>(context, Languages);
  }

  String get chooseYourPreferredLanguage;

  String get selectYourLanguage;

  String get english;

  String get next;

  String get skip;

  String get chooseServiceEasily;

  String get chooseServiceDetail;

  String get whatYouNeed;

  String get whatYouNeedDetail;

  String get chooseBestOffer;

  String get chooseBestOfferDetail;

  String get areYouSignInAs;
}
