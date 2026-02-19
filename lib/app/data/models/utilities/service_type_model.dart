class ServiceTypeModel {
  final ServiceTypes? serviceTypes;

  ServiceTypeModel({
    this.serviceTypes,
  });

  factory ServiceTypeModel.fromJson(Map<String, dynamic> json) =>
      ServiceTypeModel(
        serviceTypes: json["serviceTypes"] == null
            ? null
            : ServiceTypes.fromJson(json["serviceTypes"]),
      );

  Map<String, dynamic> toJson() => {
        "serviceTypes": serviceTypes?.toJson(),
      };
}

class ServiceTypes {
  final String? prepaidMobile;
  final String? broadband;
  final String? dth;
  final String? landlinePostpaid;
  final String? electricity;
  final String? gas;
  final String? insurance;
  final String? dmr;
  final String? water;
  final String? panUtiTokenBased;
  final String? loanRepayment;
  final String? educationFees;
  final String? giftVoucher;
  final String? metroCardRecharge;
  final String? challan;
  final String? mobilePostpaid;
  final String? municipalServices;
  final String? lifeInsurance;
  final String? housingSociety;
  final String? municipalTaxes;
  final String? healthInsurance;
  final String? lpgGas;
  final String? cableTv;
  final String? hospital;
  final String? subscription;
  final String? creditCard;
  final String? payService;
  final String? ottSubscription;
  final String? irctcDongleBased;
  final String? clubsAndAssociations;
  final String? broadbandPostpaid;
  final String? axisBankSaving;
  final String? fastag;
  final String? googlePlay;
  final String? recurringDeposit;
  final String? rental;
  final String? hospitalAndPathology;
  final String? donation;
  final String? ncmcRecharge;
  final String? prepaidMeter;

  ServiceTypes({
    this.prepaidMobile,
    this.broadband,
    this.dth,
    this.landlinePostpaid,
    this.electricity,
    this.gas,
    this.insurance,
    this.dmr,
    this.water,
    this.panUtiTokenBased,
    this.loanRepayment,
    this.educationFees,
    this.giftVoucher,
    this.metroCardRecharge,
    this.challan,
    this.mobilePostpaid,
    this.municipalServices,
    this.lifeInsurance,
    this.housingSociety,
    this.municipalTaxes,
    this.healthInsurance,
    this.lpgGas,
    this.cableTv,
    this.hospital,
    this.subscription,
    this.creditCard,
    this.payService,
    this.ottSubscription,
    this.irctcDongleBased,
    this.clubsAndAssociations,
    this.broadbandPostpaid,
    this.axisBankSaving,
    this.fastag,
    this.googlePlay,
    this.recurringDeposit,
    this.rental,
    this.hospitalAndPathology,
    this.donation,
    this.ncmcRecharge,
    this.prepaidMeter,
  });

  factory ServiceTypes.fromJson(Map<String, dynamic> json) => ServiceTypes(
        prepaidMobile: json["prepaidMobile"],
        broadband: json["broadband"],
        dth: json["dth"],
        landlinePostpaid: json["landlinePostpaid"],
        electricity: json["electricity"],
        gas: json["gas"],
        insurance: json["insurance"],
        dmr: json["dmr"],
        water: json["water"],
        panUtiTokenBased: json["panUtiTokenBased"],
        loanRepayment: json["loanRepayment"],
        educationFees: json["educationFees"],
        giftVoucher: json["giftVoucher"],
        metroCardRecharge: json["metroCardRecharge"],
        challan: json["challan"],
        mobilePostpaid: json["mobilePostpaid"],
        municipalServices: json["municipalServices"],
        lifeInsurance: json["lifeInsurance"],
        housingSociety: json["housingSociety"],
        municipalTaxes: json["municipalTaxes"],
        healthInsurance: json["healthInsurance"],
        lpgGas: json["lpgGas"],
        cableTv: json["cableTv"],
        hospital: json["hospital"],
        subscription: json["subscription"],
        creditCard: json["creditCard"],
        payService: json["payService"],
        ottSubscription: json["ottSubscription"],
        irctcDongleBased: json["irctcDongleBased"],
        clubsAndAssociations: json["clubsAndAssociations"],
        broadbandPostpaid: json["broadbandPostpaid"],
        axisBankSaving: json["axisBankSaving"],
        fastag: json["fastag"],
        googlePlay: json["googlePlay"],
        recurringDeposit: json["recurringDeposit"],
        rental: json["rental"],
        hospitalAndPathology: json["hospitalAndPathology"],
        donation: json["donation"],
        ncmcRecharge: json["ncmcRecharge"],
        prepaidMeter: json["prepaidMeter"],
      );

  Map<String, dynamic> toJson() => {
        "prepaidMobile": prepaidMobile,
        "broadband": broadband,
        "dth": dth,
        "landlinePostpaid": landlinePostpaid,
        "electricity": electricity,
        "gas": gas,
        "insurance": insurance,
        "dmr": dmr,
        "water": water,
        "panUtiTokenBased": panUtiTokenBased,
        "loanRepayment": loanRepayment,
        "educationFees": educationFees,
        "giftVoucher": giftVoucher,
        "metroCardRecharge": metroCardRecharge,
        "challan": challan,
        "mobilePostpaid": mobilePostpaid,
        "municipalServices": municipalServices,
        "lifeInsurance": lifeInsurance,
        "housingSociety": housingSociety,
        "municipalTaxes": municipalTaxes,
        "healthInsurance": healthInsurance,
        "lpgGas": lpgGas,
        "cableTv": cableTv,
        "hospital": hospital,
        "subscription": subscription,
        "creditCard": creditCard,
        "payService": payService,
        "ottSubscription": ottSubscription,
        "irctcDongleBased": irctcDongleBased,
        "clubsAndAssociations": clubsAndAssociations,
        "broadbandPostpaid": broadbandPostpaid,
        "axisBankSaving": axisBankSaving,
        "fastag": fastag,
        "googlePlay": googlePlay,
        "recurringDeposit": recurringDeposit,
        "rental": rental,
        "hospitalAndPathology": hospitalAndPathology,
        "donation": donation,
        "ncmcRecharge": ncmcRecharge,
        "prepaidMeter": prepaidMeter,
      };
}
