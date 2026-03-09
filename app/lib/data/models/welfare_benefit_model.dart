class WelfareBenefitModel {
  final String id;
  final String serviceId;
  final String serviceName;
  final String servicePurpose;
  final String supportType;
  final String targetGroup;
  final String supportContent;
  final String applyMethod;
  final String? applyDeadline;
  final String? applyUrl;
  final String contactInfo;
  final String governingOrg;
  final String departmentName;
  final String region;
  final String category;

  const WelfareBenefitModel({
    required this.id,
    required this.serviceId,
    required this.serviceName,
    required this.servicePurpose,
    required this.supportType,
    required this.targetGroup,
    required this.supportContent,
    required this.applyMethod,
    this.applyDeadline,
    this.applyUrl,
    required this.contactInfo,
    required this.governingOrg,
    required this.departmentName,
    required this.region,
    required this.category,
  });

  factory WelfareBenefitModel.fromJson(Map<String, dynamic> json) {
    return WelfareBenefitModel(
      id: json['id'] as String,
      serviceId: json['serviceId'] as String,
      serviceName: json['serviceName'] as String,
      servicePurpose: json['servicePurpose'] as String,
      supportType: json['supportType'] as String,
      targetGroup: json['targetGroup'] as String,
      supportContent: json['supportContent'] as String,
      applyMethod: json['applyMethod'] as String,
      applyDeadline: json['applyDeadline'] as String?,
      applyUrl: json['applyUrl'] as String?,
      contactInfo: json['contactInfo'] as String,
      governingOrg: json['governingOrg'] as String,
      departmentName: json['departmentName'] as String,
      region: json['region'] as String,
      category: json['category'] as String,
    );
  }
}
