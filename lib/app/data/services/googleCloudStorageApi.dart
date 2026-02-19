import 'dart:typed_data';

import 'package:googleapis_auth/auth_io.dart' as auth;
import 'package:gcloud/storage.dart';
import 'package:mime/mime.dart';



class GoogleCloudStorageApi {
  final auth.ServiceAccountCredentials _credentials;

  GoogleCloudStorageApi(String json)
      : _credentials = auth.ServiceAccountCredentials.fromJson(json);

  Future<ObjectInfo> save(String name, Uint8List imgBytes) async {
    // Create a client
    auth.AutoRefreshingAuthClient client =
    await auth.clientViaServiceAccount(_credentials, Storage.SCOPES);

    // Instantiate objects to cloud storage
    var storage = Storage(client, 'Image Upload Google Storage');
    var bucket = storage.bucket('fat-money-storage');

    // Save to bucket
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final type = lookupMimeType(name);
    return await bucket.writeBytes(name, imgBytes,
        metadata: ObjectMetadata(
            contentType: type,
            custom: {
              'timestamp': '$timestamp',
            },
            acl: Acl([AclEntry(AllUsersScope(), AclPermission.READ)])));
  }
}
