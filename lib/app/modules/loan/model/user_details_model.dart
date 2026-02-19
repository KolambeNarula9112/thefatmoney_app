class UserDetailsModel {
  String? sId;
  PersonalDetails? personalDetails;
  AddressDetails? addressDetails;
  EmploymentDetails? employmentDetails;
  String? updatedBy;
  String? user;
  String? createdAt;
  String? updatedAt;
  int? iV;
  String? id;

  UserDetailsModel({
    this.sId,
    this.personalDetails,
    this.addressDetails,
    this.employmentDetails,
    this.updatedBy,
    this.user,
    this.createdAt,
    this.updatedAt,
    this.iV,
    this.id,
  });

  UserDetailsModel.fromJson(Map<String, dynamic> json) {
    sId = json['_id'];
    personalDetails = json['personalDetails'] != null
        ? new PersonalDetails.fromJson(json['personalDetails'])
        : null;
    addressDetails = json['addressDetails'] != null
        ? new AddressDetails.fromJson(json['addressDetails'])
        : null;
    employmentDetails = json['employmentDetails'] != null
        ? new EmploymentDetails.fromJson(json['employmentDetails'])
        : null;
    updatedBy = json['updatedBy'];
    user = json['user'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
    iV = json['__v'];
    id = json['id'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['_id'] = this.sId;
    if (this.personalDetails != null) {
      data['personalDetails'] = this.personalDetails!.toJson();
    }
    if (this.addressDetails != null) {
      data['addressDetails'] = this.addressDetails!.toJson();
    }
    if (this.employmentDetails != null) {
      data['employmentDetails'] = this.employmentDetails!.toJson();
    }
    data['updatedBy'] = this.updatedBy;
    data['user'] = this.user;
    data['createdAt'] = this.createdAt;
    data['updatedAt'] = this.updatedAt;
    data['__v'] = this.iV;
    data['id'] = this.id;
    return data;
  }
}

class PersonalDetails {
  String? pan;
  String? dob;
  String? fullName;
  String? gender;
  String? fatherName;
  String? motherName;
  String? maritalStatus;
  String? email;

  PersonalDetails({
    this.pan,
    this.dob,
    this.fullName,
    this.gender,
    this.fatherName,
    this.motherName,
    this.maritalStatus,
    this.email,
  });

  PersonalDetails.fromJson(Map<String, dynamic> json) {
    pan = json['pan'];
    dob = json['dob'];
    fullName = json['fullName'];
    gender = json['gender'];
    fatherName = json['fatherName'];
    motherName = json['motherName'];
    maritalStatus = json['maritalStatus'];
    email = json['email'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['pan'] = this.pan;
    data['dob'] = this.dob;
    data['fullName'] = this.fullName;
    data['gender'] = this.gender;
    data['fatherName'] = this.fatherName;
    data['motherName'] = this.motherName;
    data['maritalStatus'] = this.maritalStatus;
    data['email'] = this.email;
    return data;
  }
}

class AddressDetails {
  CurrentAddress? currentAddress;
  CurrentAddress? permanentAddress;
  bool? isCurrentAndPermanentAddressSame;

  AddressDetails({this.currentAddress, this.permanentAddress});

  AddressDetails.fromJson(Map<String, dynamic> json) {
    currentAddress = json['currentAddress'] != null
        ? new CurrentAddress.fromJson(json['currentAddress'])
        : null;
    permanentAddress = json['permanentAddress'] != null
        ? new CurrentAddress.fromJson(json['permanentAddress'])
        : null;
    isCurrentAndPermanentAddressSame = json['isCurrentAndPermanentAddressSame'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.currentAddress != null) {
      data['currentAddress'] = this.currentAddress!.toJson();
    }
    if (this.permanentAddress != null) {
      data['permanentAddress'] = this.permanentAddress!.toJson();
    }
    data['isCurrentAndPermanentAddressSame'] =
        this.isCurrentAndPermanentAddressSame;
    return data;
  }
}

class CurrentAddress {
  String? address;
  String? city;
  String? state;
  String? pincode;

  CurrentAddress({this.address, this.city, this.state, this.pincode});

  CurrentAddress.fromJson(Map<String, dynamic> json) {
    address = json['address'];
    city = json['city'];
    state = json['state'];
    pincode = json['pincode'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['address'] = this.address;
    data['city'] = this.city;
    data['state'] = this.state;
    data['pincode'] = this.pincode;
    return data;
  }
}

class EmploymentDetails {
  String? employmentType;
  String? companyName;
  String? address;
  String? companyType;
  String? jobProfile;
  String? monthlySalary;
  String? workEmailId;
  String? yearsOfExperience;
  String? firmType;
  String? dateOfIncorporation;
  String? incomeAsPerITR;

  EmploymentDetails({
    this.employmentType,
    this.companyName,
    this.address,
    this.companyType,
    this.jobProfile,
    this.monthlySalary,
    this.workEmailId,
    this.yearsOfExperience,
    this.firmType,
    this.dateOfIncorporation,
    this.incomeAsPerITR,
  });

  EmploymentDetails.fromJson(Map<String, dynamic> json) {
    employmentType = json['employmentType'];
    companyName = json['companyName'];
    address = json['address'];
    companyType = json['companyType'];
    jobProfile = json['jobProfile'];
    monthlySalary = json['monthlySalary'];
    workEmailId = json['workEmailId'];
    yearsOfExperience = json['yearsOfExperience'];
    firmType = json['firmType'];
    dateOfIncorporation = json['dateOfIncorporation'];
    incomeAsPerITR = json['incomeITR'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['employmentType'] = this.employmentType;
    data['companyName'] = this.companyName;
    data['address'] = this.address;
    data['companyType'] = this.companyType;
    data['jobProfile'] = this.jobProfile;
    data['monthlySalary'] = this.monthlySalary;
    data['workEmailId'] = this.workEmailId;
    data['yearsOfExperience'] = this.yearsOfExperience;
    data['firmType'] = this.firmType;
    data['dateOfIncorporation'] = this.dateOfIncorporation;
    data['incomeITR'] = this.incomeAsPerITR;
    return data;
  }
}
