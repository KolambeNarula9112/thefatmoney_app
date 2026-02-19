import 'package:dio/dio.dart';
import 'package:nb_utils/nb_utils.dart';
import '../../../../core/constants/tenant_id.dart';
import '../../../../utils/storage/prefs_key.dart';
import '../../../models/sms_model/suspense_model.dart';
import '../../../models/transaction/notes_model.dart';
import '../../../../core/network/api_service.dart';

TransactionAPI transactionAPI = TransactionAPI();

class TransactionAPI {
  Future<List<NotesRow>> getNotes(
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

  Future<bool> addNotes(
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

  Future<bool> updateNote(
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

  Future<bool> deleteNote({required String noteId}) async {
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

  Future<bool> addTransaction({required Map<String, dynamic> payload}) async {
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
      print("ffsklfsn ${result.data}");
      return isSuccess;
    }
  }

  Future<bool> addMultipleTransaction(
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

  Future<bool> addSuspense({required Map<String, dynamic> payload}) async {
    final userId = box.read(PrefsKey.tenantId);
    print("Sfdouwefgewuyfgs $payload");
    Response result = await ApiService.post(
        "tenant/$userId/suspense-transaction",
        isLoading: false,
        data: payload);
    bool isSuccess = false;
    print("ADD SUSPENSE ${result.data}");
    if (result.statusCode == 200) {
      isSuccess = true;
      return isSuccess;
    } else {
      return isSuccess;
    }
  }

  Future<List<SuspenseData>> getSuspenseEntries(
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

  Future<bool> updateTransactionMetadata(
      {required Map<String, dynamic> payload}) async {
    // final userId = box.read(PrefsKey.userId);
    Response result = await ApiService.post(
        "tenant/$appTenantId/wapas/update-transaction-metadata",
        data: payload);
    bool isSuccess = false;
    print("sdfssfsd ${result.data}");
    if (result.statusCode == 200) {
      isSuccess = true;
      return isSuccess;
    } else {
      return isSuccess;
    }
  }

  Future<bool> deleteTransaction(
      {required Map<String, dynamic> payload}) async {
    final userId = box.read(PrefsKey.tenantId);
    final data = {
      "params": {
        ...payload,
      }
    };
    Response result = await ApiService.post(
        "tenant/$userId/wapas/delete-transaction",
        queryParameters: payload,
        data: data);
    bool isSuccess = false;
    print("sdfssfsd ${result.data}");
    if (result.statusCode == 200) {
      isSuccess = true;
      return isSuccess;
    } else {
      return isSuccess;
    }
  }
}
