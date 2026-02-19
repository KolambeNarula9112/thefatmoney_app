class AutoCompleteModel {
  List<AutoCompleteItem>? items;

  AutoCompleteModel({this.items});

  AutoCompleteModel.fromJson(List<dynamic> json) {
    if (json.isNotEmpty) {
      items = <AutoCompleteItem>[];
      json.forEach((v) {
        items!.add(AutoCompleteItem.fromJson(v));
      });
    }
  }

  List<dynamic> toJson() {
    final List<dynamic> data = <dynamic>[];
    if (items != null) {
      data.addAll(items!.map((v) => v.toJson()));
    }
    return data;
  }
}

class AutoCompleteItem {
  String? id;
  String? label;

  AutoCompleteItem({this.id, this.label});

  AutoCompleteItem.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    label = json['label'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['label'] = label;
    return data;
  }
}
