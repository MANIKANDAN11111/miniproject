import 'dart:convert';
import 'package:project/Bloc/Response/errorResponse.dart';
/// schemeId : 1
/// schemeName : "Amma Two Wheeler Scheme for Working Women"
/// departmentName : "Women and Child"
/// state : "Tamil Nadu"
/// description : "50% subsidy (up to ₹25,000) for gearless/auto-gear two-wheelers to working women; includes retro-fitted three-wheelers for differently-abled."
/// eligibility : {"age":"18–40","gender":"Female","license":"Valid DL or LLR","education":"Appeared 8th standard","residence":"Tamil Nadu","annualIncome":"≤ ₹2.5 lakh","onePerHousehold":true}
/// benefits : "50% subsidy or ₹25,000, whichever is lower."
/// whereToApply : "Tamil Nadu Mahalir Thittam Portal, http://www.tamilnadumahalir.org/"
/// status : "Active"
/// requiredDocuments : ["Aadhaar","License","Income certificate","Education proof","Vehicle quotation","Photo","Bank passbook"]

GetSchemesModel getSchemesModelFromJson(String str) => GetSchemesModel.fromJson(json.decode(str));
String getSchemesModelToJson(GetSchemesModel data) => json.encode(data.toJson());
class GetSchemesModel {
  GetSchemesModel({
      ErrorResponse? errorResponse,
      num? schemeId, 
      String? schemeName, 
      String? departmentName, 
      String? state, 
      String? description, 
      Eligibility? eligibility, 
      String? benefits, 
      String? whereToApply, 
      String? status, 
      List<String>? requiredDocuments,}){
    _schemeId = schemeId;
    _schemeName = schemeName;
    _departmentName = departmentName;
    _state = state;
    _description = description;
    _eligibility = eligibility;
    _benefits = benefits;
    _whereToApply = whereToApply;
    _status = status;
    _requiredDocuments = requiredDocuments;
}

  GetSchemesModel.fromJson(dynamic json) {
    _schemeId = json['schemeId'];

    _schemeName = json['schemeName'];
    _departmentName = json['departmentName'];
    _state = json['state'];
    _description = json['description'];
    _eligibility = json['eligibility'] != null ? Eligibility.fromJson(json['eligibility']) : null;
    _benefits = json['benefits'];
    _whereToApply = json['whereToApply'];
    _status = json['status'];
    _requiredDocuments = json['requiredDocuments'] != null ? json['requiredDocuments'].cast<String>() : [];
    if (json['errors'] != null && json['errors'] is Map<String, dynamic>) {
      errorResponse = ErrorResponse.fromJson(json['errors']);
    } else {
      errorResponse = null;
    }
  }
  ErrorResponse? errorResponse;
  num? _schemeId;
  String? _schemeName;
  String? _departmentName;
  String? _state;
  String? _description;
  Eligibility? _eligibility;
  String? _benefits;
  String? _whereToApply;
  String? _status;
  List<String>? _requiredDocuments;
GetSchemesModel copyWith({  num? schemeId,
  String? schemeName,
  String? departmentName,
  String? state,
  String? description,
  Eligibility? eligibility,
  String? benefits,
  String? whereToApply,
  String? status,
  List<String>? requiredDocuments,
}) => GetSchemesModel(  schemeId: schemeId ?? _schemeId,
  schemeName: schemeName ?? _schemeName,
  departmentName: departmentName ?? _departmentName,
  state: state ?? _state,
  description: description ?? _description,
  eligibility: eligibility ?? _eligibility,
  benefits: benefits ?? _benefits,
  whereToApply: whereToApply ?? _whereToApply,
  status: status ?? _status,
  requiredDocuments: requiredDocuments ?? _requiredDocuments,
);
  num? get schemeId => _schemeId;
  String? get schemeName => _schemeName;
  String? get departmentName => _departmentName;
  String? get state => _state;
  String? get description => _description;
  Eligibility? get eligibility => _eligibility;
  String? get benefits => _benefits;
  String? get whereToApply => _whereToApply;
  String? get status => _status;
  List<String>? get requiredDocuments => _requiredDocuments;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['schemeId'] = _schemeId;
    map['schemeName'] = _schemeName;
    map['departmentName'] = _departmentName;
    map['state'] = _state;
    map['description'] = _description;
    if (_eligibility != null) {
      map['eligibility'] = _eligibility?.toJson();
    }
    map['benefits'] = _benefits;
    map['whereToApply'] = _whereToApply;
    map['status'] = _status;
    map['requiredDocuments'] = _requiredDocuments;
    if (errorResponse != null) {
      map['errors'] = errorResponse!.toJson();
    }
    return map;
  }

}

/// age : "18–40"
/// gender : "Female"
/// license : "Valid DL or LLR"
/// education : "Appeared 8th standard"
/// residence : "Tamil Nadu"
/// annualIncome : "≤ ₹2.5 lakh"
/// onePerHousehold : true

Eligibility eligibilityFromJson(String str) => Eligibility.fromJson(json.decode(str));
String eligibilityToJson(Eligibility data) => json.encode(data.toJson());
class Eligibility {
  Eligibility({
      String? age, 
      String? gender, 
      String? license, 
      String? education, 
      String? residence, 
      String? annualIncome, 
      bool? onePerHousehold,}){
    _age = age;
    _gender = gender;
    _license = license;
    _education = education;
    _residence = residence;
    _annualIncome = annualIncome;
    _onePerHousehold = onePerHousehold;
}

  Eligibility.fromJson(dynamic json) {
    _age = json['age'];
    _gender = json['gender'];
    _license = json['license'];
    _education = json['education'];
    _residence = json['residence'];
    _annualIncome = json['annualIncome'];
    _onePerHousehold = json['onePerHousehold'];
  }
  String? _age;
  String? _gender;
  String? _license;
  String? _education;
  String? _residence;
  String? _annualIncome;
  bool? _onePerHousehold;
Eligibility copyWith({  String? age,
  String? gender,
  String? license,
  String? education,
  String? residence,
  String? annualIncome,
  bool? onePerHousehold,
}) => Eligibility(  age: age ?? _age,
  gender: gender ?? _gender,
  license: license ?? _license,
  education: education ?? _education,
  residence: residence ?? _residence,
  annualIncome: annualIncome ?? _annualIncome,
  onePerHousehold: onePerHousehold ?? _onePerHousehold,
);
  String? get age => _age;
  String? get gender => _gender;
  String? get license => _license;
  String? get education => _education;
  String? get residence => _residence;
  String? get annualIncome => _annualIncome;
  bool? get onePerHousehold => _onePerHousehold;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['age'] = _age;
    map['gender'] = _gender;
    map['license'] = _license;
    map['education'] = _education;
    map['residence'] = _residence;
    map['annualIncome'] = _annualIncome;
    map['onePerHousehold'] = _onePerHousehold;
    return map;
  }
}