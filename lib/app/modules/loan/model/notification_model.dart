class NotificationModel {
  List<NotificationRows>? rows;
  int? count;

  NotificationModel({this.rows, this.count});

  NotificationModel.fromJson(Map<String, dynamic> json) {
    if (json['rows'] != null) {
      rows = <NotificationRows>[];
      json['rows'].forEach((v) {
        rows!.add(new NotificationRows.fromJson(v));
      });
    }
    count = json['count'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.rows != null) {
      data['rows'] = this.rows!.map((v) => v.toJson()).toList();
    }
    data['count'] = this.count;
    return data;
  }
}

class NotificationRows {
  bool? isRead;
  String? sId;
  String? title;
  String? description;
  dynamic customer; // Can be either String or Customer object
  Map<String, dynamic>? data;
  String? tenant;
  String? createdBy;
  String? updatedBy;
  String? createdAt;
  String? updatedAt;
  int? iV;
  String? id;

  NotificationRows(
      {this.isRead,
      this.sId,
      this.title,
      this.description,
      this.customer,
      this.data,
      this.tenant,
      this.createdBy,
      this.updatedBy,
      this.createdAt,
      this.updatedAt,
      this.iV,
      this.id});

  NotificationRows.fromJson(Map<String, dynamic> json) {
    isRead = json['isRead'];
    sId = json['_id'];
    title = json['title'];
    description = json['description'];

    // Handle customer field flexibly
    if (json['customer'] != null) {
      if (json['customer'] is Map<String, dynamic>) {
        // If customer is an object, parse it as Customer
        customer = Customer.fromJson(json['customer']);
      } else {
        // If customer is a string ID, keep it as string
        customer = json['customer'].toString();
      }
    }
    data =
        json['data'] != null ? Map<String, dynamic>.from(json['data']) : null;
    tenant = json['tenant'];
    createdBy = json['createdBy'];
    updatedBy = json['updatedBy'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
    iV = json['__v'];
    id = json['id'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['isRead'] = isRead;
    data['_id'] = sId;
    data['title'] = title;
    data['description'] = description;

    // Handle customer field in toJson
    if (customer != null) {
      if (customer is Customer) {
        data['customer'] = customer.toJson();
      } else {
        data['customer'] = customer.toString();
      }
    }
    if (this.data != null) {
      data['data'] = this.data;
    }

    data['tenant'] = tenant;
    data['createdBy'] = createdBy;
    data['updatedBy'] = updatedBy;
    data['createdAt'] = createdAt;
    data['updatedAt'] = updatedAt;
    data['__v'] = iV;
    data['id'] = id;
    return data;
  }

  String? get loanId => data?['loanId'];
  // Helper methods to get customer info
  String? getCustomerId() {
    if (customer is Customer) {
      return (customer as Customer).id;
    } else if (customer is String) {
      return customer;
    }
    return null;
  }

  Customer? getCustomerObject() {
    if (customer is Customer) {
      return customer as Customer;
    }
    return null;
  }
}

class Customer {
  String? sId;
  String? id;
  Null firstName;
  Null lastName;
  String? email;

  Customer({this.sId, this.id, this.firstName, this.lastName, this.email});

  Customer.fromJson(Map<String, dynamic> json) {
    sId = json['_id'];
    id = json['id'];
    firstName = json['firstName'];
    lastName = json['lastName'];
    email = json['email'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['_id'] = this.sId;
    data['id'] = this.id;
    data['firstName'] = this.firstName;
    data['lastName'] = this.lastName;
    data['email'] = this.email;
    return data;
  }
}
