import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_sms_inbox/flutter_sms_inbox.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:readsms/readsms.dart';

import '../../../../generated/locales.g.dart';
import '../../../core/network/api_service.dart';
import '../../../core/network/app_url.dart';
import '../../../modules/accounting/controllers/accounting_dash_board_controller.dart';
import '../../../utils/common_widgets.dart';
import '../../../utils/constant/toasts.dart';
import '../../../utils/storage/prefs_key.dart';
import '../../../utils/utils.dart';
import '../../models/users/user_model.dart';
import '../../network/api_repo/auth_api/auth_api.dart';
import '../transaction_service.dart';

class SMSFetchingServices {
  static Readsms? _readSMS;
  static bool _isListening = false;

  static Future<void> init(BuildContext context) async {
    if (Platform.isAndroid) {
      final permissionStatus = await Permission.sms.request();
      if (permissionStatus.isGranted) {
        startSMSListener();
      } else {
        if (Get.currentRoute != '/splash') {
          final shouldOpenSettings = await commonWidgets.showAlert(
            context,
            title: LocaleKeys.smsPermissionRequired.tr,
            body: LocaleKeys.smsPermissionTransactionBody.tr,
            onOKPressed: () => Navigator.of(context).pop(true),
          );

          if (shouldOpenSettings) {
            openAppSettings();
          }
        }
      }
    }
  }

  static Future<String> statusOfPermission() async {
    final status = await Permission.sms.status;

    if (status.isGranted) {
      return 'GRANTED';
    } else if (status.isDenied) {
      return 'DENIED';
    } else if (status.isPermanentlyDenied) {
      return 'DENIED';
    } else if (status.isRestricted) {
      return 'DENIED';
    } else if (status.isLimited) {
      return 'LIMITED';
    } else {
      return 'UNKNOWN';
    }
  }

  static Future<void> startSMSListener() async {
    final dashboardController = Get.find<AccountingDashboardController>();

    if (_isListening) return;

    _readSMS = Readsms();
    await _readSMS?.read();
    _isListening = true;

    final tempSetting = box.read(PrefsKey.settings);

    if (tempSetting != null) {
      if (tempSetting.containsKey("autoSyncAccount")) {
        _readSMS?.smsStream.listen((sms) async {
          try {
            dashboardController.isMessageSyncing.value = true;
            dashboardController.isMessageSyncing.refresh();
            if (sms.body.isBlank!) {
              dashboardController.isMessageSyncing.value = false;
              dashboardController.isMessageSyncing.refresh();
              return;
            }

            final isTransactionMessage =
                SmsUtility.getMessageType(sender: sms.sender, body: sms.body);

            if (isTransactionMessage == true) {
              Map<String, dynamic> payload = {
                "data": {
                  "mode": "sms",
                  "message": sms.body.replaceAll("\n", " "),
                  "metadata": {
                    "date": DateFormat("yyyy-MM-dd HH:mm:ss")
                        .format(sms.timeReceived),
                    "from": sms.sender.toString(),
                  },
                },
              };

              final isSuccess =
                  await TransactionService.addSuspense(payload: payload);

              if (isSuccess) {
                Utils.loadAccountingHomeScreenData(force: true);
              }
            }
            dashboardController.isMessageSyncing.value = false;
            dashboardController.isMessageSyncing.refresh();
          } catch (e) {
            Toasty.showGeneralToast(message: "SMS error: ${e.toString()}");
            dashboardController.isMessageSyncing.value = false;
            dashboardController.isMessageSyncing.refresh();
          } finally {
            dashboardController.isMessageSyncing.value = false;
            dashboardController.isMessageSyncing.refresh();
          }
        }, onError: (e) {
          Toasty.showGeneralToast(
            message: "SMS listener error: ${e.toString()}",
          );
        });
      }
    }
  }

  static Future<void> fetchSms(
      {bool isSplash = false, bool isNotificationSend = false}) async {
    final dashboardController = Get.find<AccountingDashboardController>();

    if (Platform.isIOS) return;
    String? currentUserStr = box.read(PrefsKey.currentUser);
    final tempSetting = box.read(PrefsKey.settings);
    var result = await ApiService.put(
      AppUrl.updateUser,
      isAuthRequest: true,
      data: {
        "data": {"isLatestTransactionUpdated": false}
      },
      quiet: true,
    );
    await AuthServiceCall().getUserDetails();
    if (result.statusCode == 200) {
      if (tempSetting != null) {
        if (tempSetting.containsKey("autoSyncAccount")) {
          if (currentUserStr != null) {
            final permissionStatus = await Permission.sms.status;
            if (permissionStatus.isGranted) {
              dashboardController.isMessageSyncing.value = true;
              dashboardController.isMessageSyncing.refresh();
            }

            dynamic currentUserJson = jsonDecode(currentUserStr);
            UserModel currentUser = UserModel.fromJson(currentUserJson);

            DateTime smsLastSyncTime = DateTime.parse(
                    currentUser.smsLastSyncup != null &&
                            currentUser.smsLastSyncup != ""
                        ? currentUser.smsLastSyncup!
                        : currentUser.createdAt!.toIso8601String())
                .toUtc()
                .toLocal();

            SmsQuery query = SmsQuery();
            List<Map<String, dynamic>> newMessages = [];

            List<SmsMessage> messages = await query.querySms(
              kinds: [SmsQueryKind.inbox],
            );

            List<SmsMessage> filteredMessages = messages.where((message) {
              final msgDate = DateTime.fromMillisecondsSinceEpoch(
                message.date?.millisecondsSinceEpoch ?? 0,
              ).toUtc().toLocal();
              return msgDate.isAfter(smsLastSyncTime);
            }).toList();

            filteredMessages.sort((a, b) {
              final aDate = DateTime.fromMillisecondsSinceEpoch(
                      a.date?.millisecondsSinceEpoch ?? 0)
                  .toUtc()
                  .toLocal();
              final bDate = DateTime.fromMillisecondsSinceEpoch(
                      b.date?.millisecondsSinceEpoch ?? 0)
                  .toUtc()
                  .toLocal();
              return aDate.compareTo(bDate);
            });

            for (var message in filteredMessages) {
              final isTransactionMessage = SmsUtility.getMessageType(
                  sender: message.sender ?? "", body: message.body ?? "");

              if (isTransactionMessage == true) {
                newMessages.add({
                  "message": message.body?.replaceAll("\n", " "),
                  "metadata": {
                    "date": message.date != null
                        ? DateFormat("yyyy-MM-dd HH:mm:ss")
                            .format(message.date!.toLocal())
                        : "",
                    "from": message.sender.toString(),
                  },
                });
              }
            }
            if (newMessages.isNotEmpty) {
              const int batchSize = 100;
              for (int i = 0; i < newMessages.length; i += batchSize) {
                // Take batch of 100 or remaining
                final batch = newMessages.sublist(
                  i,
                  i + batchSize > newMessages.length
                      ? newMessages.length
                      : i + batchSize,
                );

                final isLastBatch = (i + batchSize >= newMessages.length);

                // final bool isActualLastBatch = (i + batchSize >= newMessages.length);

                // If coming from splash, override to false
                /*  final bool effectiveIsLastBatch =
              isSplash ? false : isActualLastBatch ;*/

                final isSuccess = await TransactionService.addSuspenseList(
                  payload: {"data": batch},
                  isLastBatch: isNotificationSend,
                );

                if (isSuccess) {
                  if (isLastBatch && isSplash) {
                    await Utils.loadAccountingHomeScreenData(force: true);
                  }
                }
                if (isLastBatch) {
                  // dashboardController.isMessageSyncing.value = false;
                  // dashboardController.isMessageSyncing.refresh();
                }
                // dashboardController.isMessageSyncing.value = false;
                // dashboardController.isMessageSyncing.refresh();
              }
            } else {
              dashboardController.isManualSyncing.value = false;
              dashboardController.isManualSyncing.refresh();
              dashboardController.isMessageSyncing.value = false;
              dashboardController.isMessageSyncing.refresh();
            }
          } else {
            dashboardController.isManualSyncing.value = false;
            dashboardController.isManualSyncing.refresh();
            dashboardController.isMessageSyncing.value = false;
            dashboardController.isMessageSyncing.refresh();
          }
        }
      }
    }
  }
}

class SmsUtility {
  static bool? getMessageType({required String sender, required String body}) {
    bool? isTransactionMessage;

    final text = body.toLowerCase(); // only once

    // Keywords
    const keywords = [
      // High Priority - Core Transaction
      "credit",
      "debit",
      "paid",
      "payment",
      "received",
      "sent",
      "transfer",
      "withdraw",
      "deposit",
      "spent",
      // Medium Priority - Transaction Types & Currency
      "purchase",
      "refund",
      "transaction",
      "rs.",
      "rs ",
      "₹",
      "inr",
      // Medium Priority - Payment Methods
      "upi",
      "card",
      "atm",
      "neft",
      "rtgs",
      "imps",
      // Lower Priority - Context
      "charged",
    ];

    // Exclusions
    const exclusions = [
      " otp ",
      " unblocked ",
      " blocked ",
    ];

    final containsKeyword = keywords.any(text.contains);
    final hasExclusion = exclusions.any(text.contains);

    if ((sender.endsWith("-T") || sender.endsWith("-S")) &&
        containsKeyword &&
        !hasExclusion) {
      isTransactionMessage = true;
    }

    return isTransactionMessage;
  }
}
