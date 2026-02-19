import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:nb_utils/nb_utils.dart';

import '../../core/constants/tenant_id.dart';
import '../../core/network/api_service.dart';
import '../../utils/storage/prefs_key.dart';
import '../models/sms_model/suspense_model.dart';
import '../models/transaction/notes_model.dart';

class TransactionService {
  static Future<List<NotesRow>> getNotes(
      {required dynamic limit, offset, orderBy, filter}) async {
    final userId = box.read(PrefsKey.tenantId);
    Response result =
        await ApiService.get("tenant/$userId/note", queryParameters: {
      "filter": filter,
      "orderBy": orderBy,
      "limit": limit,
      "offset": offset,
    });
    print("sdfssfsd ${result.data}");
    if (result.statusCode == 200) {
      NotesModel notesModel = NotesModel.fromJson(result.data);
      return notesModel.rows;
    } else {
      return [];
    }
  }

  static Future<bool> addNotes(
      {required String title,
      required String notes,
      required String datetime}) async {
    final userId = box.read(PrefsKey.tenantId);
    print(title);
    print(notes);
    print("fjdhfvdghfvdfgsd");
    var data = {
      "data": {
        "title": title,
        "note": notes,
        "date": datetime,
      }
    };

    print("fjksfhjsfsg $data");
    // "additionalData": {},
    // "date": datetime,
    Response result = await ApiService.post("tenant/$userId/note", data: data);
    bool isSuccess = false;
    print("sdfssfsd ${result.data}");
    if (result.statusCode == 200) {
      isSuccess = true;
      return isSuccess;
    } else {
      return isSuccess;
    }
  }

  static Future<bool> updateNote(
      {required String noteId,
      required String title,
      required String notes,
      required String datetime}) async {
    final userId = box.read(PrefsKey.tenantId);
    Response result =
        await ApiService.put("tenant/$userId/note/$noteId", data: {
      "id": noteId,
      "data": {
        "title": title,
        "note": notes,
        "date": datetime,
      }
    });
    bool isSuccess = false;
    if (result.statusCode == 200) {
      isSuccess = true;
      return isSuccess;
    } else {
      return isSuccess;
    }
  }

  static Future<bool> deleteNote({required String noteId}) async {
    final userId = box.read(PrefsKey.tenantId);
    Response result =
        await ApiService.delete("tenant/$userId/note?ids%5B%5D=$noteId");
    bool isSuccess = false;
    if (result.statusCode == 200) {
      isSuccess = true;
      return isSuccess;
    } else {
      return isSuccess;
    }
  }

  static Future<bool> addTransaction(
      {required Map<String, dynamic> payload}) async {
    final userId = box.read(PrefsKey.tenantId);
    Response result = await ApiService.post(
        "tenant/$userId/wapas/execute-currency-transaction/multiple",
        data: payload,
        isLoading: false);
    bool isSuccess = false;
    print("sdfssfsd ${result.data}");
    if (result.statusCode == 200) {
      isSuccess = true;
      return isSuccess;
    } else {
      print("ffsklfsn ${result.data}");
      return isSuccess;
    }
  }

  static Future<bool> addMultipleTransaction(
      {required Map<String, dynamic> payload}) async {
    final userId = box.read(PrefsKey.tenantId);
    Response result = await ApiService.post(
        "tenant/$userId/wapas/execute-currency-transaction/multiple",
        data: payload);
    bool isSuccess = false;
    print("sdfssfsd ${result.data}");
    if (result.statusCode == 200) {
      isSuccess = true;
      return isSuccess;
    } else {
      toast(result.statusMessage);
      return isSuccess;
    }
  }

  static Future<bool> addSuspense(
      {required Map<String, dynamic> payload}) async {
    final userId = box.read(PrefsKey.tenantId);
    print("Sfdouwefgewuyfgs $payload");
    Response result = await ApiService.post(
        "tenant/$userId/suspense-transaction",
        isLoading: false,
        data: payload);
    bool isSuccess = false;
    print("ADD SUSPENS ${result.data}");
    if (result.statusCode == 200) {
      isSuccess = true;
      return isSuccess;
    } else {
      return isSuccess;
    }
  }

  static Future<bool> addSuspenseList(
      {required Map<String, dynamic> payload,
      required bool isLastBatch}) async {
    final userId = box.read(PrefsKey.tenantId);
    print("Sfdouwefgewuyfgs $payload");
    Response result = await ApiService.post(
        "tenant/$userId/multiple-suspense-transaction?resetNotification=$isLastBatch",
        isLoading: false,
        data: payload);
    bool isSuccess = false;
    print("ADD SUSPENSE1 ${result.data}");
    if (result.statusCode == 200) {
      isSuccess = true;
      return isSuccess;
    } else {
      return isSuccess;
    }
  }

  static Future<List<SuspenseData>> getSuspenseEntries(
      {required Map<String, dynamic> payload}) async {
    final userId = box.read(PrefsKey.tenantId);

    print("Sfdouwefgewuyfgs $payload");
    Response result = await ApiService.get(
        "tenant/$userId/suspense-transaction",
        queryParameters: payload,
        quiet: true);
    print("sdfssfsd ${result.data}");
    if (result.statusCode == 200) {
      SuspenseEntriesModel suspenseEntriesModel =
          SuspenseEntriesModel.fromJson(result.data);
      return suspenseEntriesModel.rows;
    } else {
      return [];
    }
  }

  static Future<Map<String, dynamic>?> fetchMessagesFromClipBoard() async {
    final String url = "/tenant/67c6a9351d03b16efe894b12/agent/get-info";
    String msg = await getClipboardText();

    if (msg != "") {
      Map<String, dynamic> data = {
        // "data": {"sms": msg}
        "data": {
          "command": "get-transaction-info",
          "context": {"message": msg}
        }
      };

      Response result =
          await ApiService.post(url, data: data, isAiRequest: true);

      if (result.statusCode == 200) {
        if (result.data is Map<String, dynamic>) {
          return result.data;
        } else {
          return jsonDecode(result.data.toString());
        }
      }
    }
  }

  static Future<String> getClipboardText() async {
    ClipboardData? data = await Clipboard.getData('text/plain');
    if (data != null && data.text != null) {
      print('Clipboard text: ${data.text}');
      return data.text.toString();
    } else {
      print('Clipboard is empty or not text');
      return "";
    }
  }

  // Future<bool> updateTransaction(
  //     {required Map<String, dynamic> payload}) async {
  //   final userId = box.read(PrefsKey.userId);
  //   Response result = await ApiService.post(
  //       "tenant/$userId/wapas/update-currency-transaction",
  //       data: payload);
  //   bool isSuccess = false;
  //   print("sdfssfsd ${result.data}");
  //   if (result.statusCode == 200) {
  //     isSuccess = true;
  //     return isSuccess;
  //   } else {
  //     return isSuccess;
  //   }
  // }

  static Future<bool> updateTransactionMetadata(
      {required Map<String, dynamic> payload}) async {
    // final userId = box.read(PrefsKey.userId);
    Response result = await ApiService.post(
      "/tenant/$appTenantId/wapas/update-transaction-metadata",
      data: payload,
    );
    bool isSuccess = false;
    if (result.statusCode == 200) {
      isSuccess = true;
      return isSuccess;
    } else {
      return isSuccess;
    }
  }

  static Future<bool> deleteTransaction(
      {required Map<String, dynamic> payload, required bool isDeleting}) async {
    final userId = box.read(PrefsKey.tenantId);
    final data = {
      "params": {
        ...payload,
      }
    };
    Response result = await ApiService.post(
        "tenant/$userId/wapas/delete-transaction",
        queryParameters: payload,
        data: data,
        isLoading: isDeleting);
    bool isSuccess = false;

    if (result.statusCode == 200) {
      isSuccess = true;
      return isSuccess;
    } else {
      return isSuccess;
    }
  }
}
