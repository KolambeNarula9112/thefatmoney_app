class VersionModel {
  VersionConfig? android;
  VersionConfig? ios;

  VersionModel({this.android, this.ios});

  VersionModel.fromJson(Map<String, dynamic> json) {
    android = json['android'] != null
        ? VersionConfig.fromJson(json['android'])
        : null;
    ios = json['ios'] != null ? VersionConfig.fromJson(json['ios']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (android != null) {
      data['android'] = android!.toJson();
    }
    if (ios != null) {
      data['ios'] = ios!.toJson();
    }
    return data;
  }
}

class VersionConfig {
  String? os;
  String? version;
  num buildNumber = 0;

  VersionConfig({this.os, this.version});

  VersionConfig.fromJson(Map<String, dynamic> json) {
    os = json['os'];
    version = json['version'];
    buildNumber = json['buildNumber'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['os'] = os;
    data['version'] = version;
    data['buildNumber'] = buildNumber;
    return data;
  }
}
