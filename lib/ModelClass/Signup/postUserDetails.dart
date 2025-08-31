import 'dart:convert';
/// userId : 1
/// fullName : "Rahul Kumar"
/// age : 28
/// gender : "Male"
/// yearlyIncome : 500000
/// educationLevel : "Bachelor's Degree"
/// occupation : "Software Engineer"
/// state : "Tamil Nadu"
/// areatype : "Urban"
/// caste : "General"
/// disability : false
/// password : "mypassword123"
/// confirmPassword : "mypassword123"

PostUserDetails postUserDetailsFromJson(String str) => PostUserDetails.fromJson(json.decode(str));
String postUserDetailsToJson(PostUserDetails data) => json.encode(data.toJson());
class PostUserDetails {
  PostUserDetails({
      num? userId, 
      String? fullName, 
      num? age, 
      String? gender, 
      num? yearlyIncome, 
      String? educationLevel, 
      String? occupation, 
      String? state, 
      String? areatype, 
      String? caste, 
      bool? disability, 
      String? password, 
      String? confirmPassword,}){
    _userId = userId;
    _fullName = fullName;
    _age = age;
    _gender = gender;
    _yearlyIncome = yearlyIncome;
    _educationLevel = educationLevel;
    _occupation = occupation;
    _state = state;
    _areatype = areatype;
    _caste = caste;
    _disability = disability;
    _password = password;
    _confirmPassword = confirmPassword;
}

  PostUserDetails.fromJson(dynamic json) {
    _userId = json['userId'];
    _fullName = json['fullName'];
    _age = json['age'];
    _gender = json['gender'];
    _yearlyIncome = json['yearlyIncome'];
    _educationLevel = json['educationLevel'];
    _occupation = json['occupation'];
    _state = json['state'];
    _areatype = json['areatype'];
    _caste = json['caste'];
    _disability = json['disability'];
    _password = json['password'];
    _confirmPassword = json['confirmPassword'];
  }
  num? _userId;
  String? _fullName;
  num? _age;
  String? _gender;
  num? _yearlyIncome;
  String? _educationLevel;
  String? _occupation;
  String? _state;
  String? _areatype;
  String? _caste;
  bool? _disability;
  String? _password;
  String? _confirmPassword;
PostUserDetails copyWith({  num? userId,
  String? fullName,
  num? age,
  String? gender,
  num? yearlyIncome,
  String? educationLevel,
  String? occupation,
  String? state,
  String? areatype,
  String? caste,
  bool? disability,
  String? password,
  String? confirmPassword,
}) => PostUserDetails(  userId: userId ?? _userId,
  fullName: fullName ?? _fullName,
  age: age ?? _age,
  gender: gender ?? _gender,
  yearlyIncome: yearlyIncome ?? _yearlyIncome,
  educationLevel: educationLevel ?? _educationLevel,
  occupation: occupation ?? _occupation,
  state: state ?? _state,
  areatype: areatype ?? _areatype,
  caste: caste ?? _caste,
  disability: disability ?? _disability,
  password: password ?? _password,
  confirmPassword: confirmPassword ?? _confirmPassword,
);
  num? get userId => _userId;
  String? get fullName => _fullName;
  num? get age => _age;
  String? get gender => _gender;
  num? get yearlyIncome => _yearlyIncome;
  String? get educationLevel => _educationLevel;
  String? get occupation => _occupation;
  String? get state => _state;
  String? get areatype => _areatype;
  String? get caste => _caste;
  bool? get disability => _disability;
  String? get password => _password;
  String? get confirmPassword => _confirmPassword;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['userId'] = _userId;
    map['fullName'] = _fullName;
    map['age'] = _age;
    map['gender'] = _gender;
    map['yearlyIncome'] = _yearlyIncome;
    map['educationLevel'] = _educationLevel;
    map['occupation'] = _occupation;
    map['state'] = _state;
    map['areatype'] = _areatype;
    map['caste'] = _caste;
    map['disability'] = _disability;
    map['password'] = _password;
    map['confirmPassword'] = _confirmPassword;
    return map;
  }

}