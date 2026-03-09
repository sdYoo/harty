class RehabCenterModel {
  final String id;
  final String name;
  final String type;
  final String address;
  final String? phone;
  final double latitude;
  final double longitude;
  final String region;
  final List<String> specialties;

  const RehabCenterModel({
    required this.id,
    required this.name,
    required this.type,
    required this.address,
    this.phone,
    required this.latitude,
    required this.longitude,
    required this.region,
    required this.specialties,
  });

  factory RehabCenterModel.fromJson(Map<String, dynamic> json) {
    return RehabCenterModel(
      id: json['id'] as String,
      name: json['name'] as String,
      type: json['type'] as String,
      address: json['address'] as String,
      phone: json['phone'] as String?,
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      region: json['region'] as String,
      specialties: (json['specialties'] as List).cast<String>(),
    );
  }

  String get typeLabel => switch (type) {
        'HOSPITAL' => '병원',
        'REHAB_CENTER' => '재활센터',
        'WELFARE_CENTER' => '복지관',
        _ => '기관',
      };
}
