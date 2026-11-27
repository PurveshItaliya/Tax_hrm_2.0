// To parse this JSON data, do
//
//     final employeelists = employeelistsFromJson(jsonString);

// ignore_for_file: prefer_collection_literals

import 'dart:convert';

List<Employeelists> employeelistsFromJson(String str) {
  var list = List<Employeelists>.from(
    json.decode(str).map((x) => Employeelists.fromJson(x)),
  );
  list.sort(
    (a, b) => (a.firstName ?? '').toString().toLowerCase().compareTo(
      (b.firstName ?? '').toString().toLowerCase(),
    ),
  );
  return list;
}

String employeelistsToJson(List<Employeelists> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class Employeelists {
  int? id;
  int? companyId;
  dynamic companyName;
  String? firstName;
  String? lastName;
  dynamic img;
  String? mobile1;
  String? mobile2;
  String? add1;
  String? add2;
  String? add3;
  int? pincodeId;
  int? cityId;
  int? stateId;
  dynamic dOB;
  dynamic dOJ;
  dynamic annivarsaryDate;
  String? email;
  String? gender;
  String? pAN;
  String? maritalStatus;
  int? departmentId;
  int? positionId;
  String? role;
  String? iFSC;
  String? bankName;
  String? branchName;
  String? accNo;
  String? accType;
  String? salaryType;
  String? salaryAmount;
  bool? isActive;
  dynamic isLogin;
  dynamic highestDegree;
  dynamic degreeName;
  dynamic universityName;
  dynamic passingYear;
  dynamic uANNo;
  dynamic eSICNo;
  dynamic shiftCguid;
  String? custId;
  String? cguid;
  String? userName;
  String? password;
  String? iPAddress;
  dynamic serverName;
  String? entryTime;
  String? flag;
  int? totalhours;
  dynamic areaName;
  dynamic cityName;
  dynamic stateName;
  String? positionName;
  String? departmentName;
  bool? success;
  dynamic token;
  bool? cRM;
  bool? officeman;
  bool? hRM;
  bool? isAdmin;
  String? workType;
  String? officeLocation;
  int? locationRadius;
  bool? isFetchLocation;
  dynamic faceRegisterId;
  String? faceRegisterImg;
  bool? punchAllowed;
  bool? isVisitor;

  Employeelists({
    this.id,
    this.companyId,
    this.companyName,
    this.firstName,
    this.lastName,
    this.img,
    this.mobile1,
    this.mobile2,
    this.add1,
    this.add2,
    this.add3,
    this.pincodeId,
    this.cityId,
    this.stateId,
    this.dOB,
    this.dOJ,
    this.annivarsaryDate,
    this.email,
    this.gender,
    this.pAN,
    this.maritalStatus,
    this.departmentId,
    this.positionId,
    this.role,
    this.iFSC,
    this.bankName,
    this.branchName,
    this.accNo,
    this.accType,
    this.salaryType,
    this.salaryAmount,
    this.isActive,
    this.isLogin,
    this.highestDegree,
    this.degreeName,
    this.universityName,
    this.passingYear,
    this.uANNo,
    this.eSICNo,
    this.shiftCguid,
    this.custId,
    this.cguid,
    this.userName,
    this.password,
    this.iPAddress,
    this.serverName,
    this.entryTime,
    this.flag,
    this.totalhours,
    this.areaName,
    this.cityName,
    this.stateName,
    this.positionName,
    this.departmentName,
    this.success,
    this.token,
    this.cRM,
    this.officeman,
    this.hRM,
    this.isAdmin,
    this.workType,
    this.officeLocation,
    this.locationRadius,
    this.isFetchLocation,
    this.faceRegisterId,
    this.faceRegisterImg,
    this.punchAllowed,
    this.isVisitor,
  });

  Employeelists.fromJson(Map<String, dynamic> json) {
    id = json['Id'];
    companyId = json['CompanyId'];
    companyName = json['CompanyName'];
    firstName = json['FirstName'];
    lastName = json['LastName'];
    img = json['Img'];
    mobile1 = json['Mobile1'];
    mobile2 = json['Mobile2'];
    add1 = json['Add1'];
    add2 = json['Add2'];
    add3 = json['Add3'];
    pincodeId = json['PincodeId'];
    cityId = json['CityId'];
    stateId = json['StateId'];
    dOB = json['DOB'];
    dOJ = json['DOJ'];
    annivarsaryDate = json['AnnivarsaryDate'];
    email = json['Email'];
    gender = json['Gender'];
    pAN = json['PAN'];
    maritalStatus = json['MaritalStatus'];
    departmentId = json['DepartmentId'];
    positionId = json['PositionId'];
    role = json['Role'];
    iFSC = json['IFSC'];
    bankName = json['BankName'];
    branchName = json['BranchName'];
    accNo = json['AccNo'];
    accType = json['AccType'];
    salaryType = json['SalaryType'];
    salaryAmount = json['SalaryAmount'];
    isActive = json['IsActive'];
    isLogin = json['IsLogin'];
    highestDegree = json['HighestDegree'];
    degreeName = json['DegreeName'];
    universityName = json['UniversityName'];
    passingYear = json['PassingYear'];
    uANNo = json['UANNo'];
    eSICNo = json['ESICNo'];
    shiftCguid = json['ShiftCguid'];
    custId = json['CustId'];
    cguid = json['Cguid'];
    userName = json['UserName'];
    password = json['Password'];
    iPAddress = json['IPAddress'];
    serverName = json['ServerName'];
    entryTime = json['EntryTime'];
    flag = json['Flag'];
    totalhours = json['Totalhours'];
    areaName = json['AreaName'];
    cityName = json['CityName'];
    stateName = json['StateName'];
    positionName = json['PositionName'];
    departmentName = json['DepartmentName'];
    success = json['success'];
    token = json['token'];
    officeman = json['Officeman'];
    hRM = json['HRM'];
    isAdmin = json['isAdmin'];
    workType = json['WorkType'];
    officeLocation = json['OfficeLocation'];
    locationRadius = json['LocationRadius'];
    isFetchLocation = json['IsFetchLocation'] ?? json['isFetchLocation'];
    faceRegisterId = json['FaceRegisterId'];
    faceRegisterImg = json['FaceRegisterImg'] ?? json['faceRegisterImg'];
    punchAllowed = json['PunchAllowed'];
    isVisitor = json['IsVisitor'] ?? json['isVisitor'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['Id'] = id;
    data['CompanyId'] = companyId;
    data['CompanyName'] = companyName;
    data['FirstName'] = firstName;
    data['LastName'] = lastName;
    data['Img'] = img;
    data['Mobile1'] = mobile1;
    data['Mobile2'] = mobile2;
    data['Add1'] = add1;
    data['Add2'] = add2;
    data['Add3'] = add3;
    data['PincodeId'] = pincodeId;
    data['CityId'] = cityId;
    data['StateId'] = stateId;
    data['DOB'] = dOB;
    data['DOJ'] = dOJ;
    data['AnnivarsaryDate'] = annivarsaryDate;
    data['Email'] = email;
    data['Gender'] = gender;
    data['PAN'] = pAN;
    data['MaritalStatus'] = maritalStatus;
    data['DepartmentId'] = departmentId;
    data['PositionId'] = positionId;
    data['Role'] = role;
    data['IFSC'] = iFSC;
    data['BankName'] = bankName;
    data['BranchName'] = branchName;
    data['AccNo'] = accNo;
    data['AccType'] = accType;
    data['SalaryType'] = salaryType;
    data['SalaryAmount'] = salaryAmount;
    data['IsActive'] = isActive;
    data['IsLogin'] = isLogin;
    data['HighestDegree'] = highestDegree;
    data['DegreeName'] = degreeName;
    data['UniversityName'] = universityName;
    data['PassingYear'] = passingYear;
    data['UANNo'] = uANNo;
    data['ESICNo'] = eSICNo;
    data['ShiftCguid'] = shiftCguid;
    data['CustId'] = custId;
    data['Cguid'] = cguid;
    data['UserName'] = userName;
    data['Password'] = password;
    data['IPAddress'] = iPAddress;
    data['ServerName'] = serverName;
    data['EntryTime'] = entryTime;
    data['Flag'] = flag;
    data['Totalhours'] = totalhours;
    data['AreaName'] = areaName;
    data['CityName'] = cityName;
    data['StateName'] = stateName;
    data['PositionName'] = positionName;
    data['DepartmentName'] = departmentName;
    data['success'] = success;
    data['token'] = token;
    data['CRM'] = cRM;
    data['Officeman'] = officeman;
    data['HRM'] = hRM;
    data['isAdmin'] = isAdmin;
    data['WorkType'] = workType;
    data['OfficeLocation'] = officeLocation;
    data['LocationRadius'] = locationRadius;
    data['IsFetchLocation'] = isFetchLocation;
    data['FaceRegisterId '] = faceRegisterId;
    data['FaceRegisterImg'] = faceRegisterImg;
    data['PunchAllowed'] = punchAllowed;
    data['IsVisitor'] = isVisitor;
    return data;
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Employeelists &&
          runtimeType == other.runtimeType &&
          id != null &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}
