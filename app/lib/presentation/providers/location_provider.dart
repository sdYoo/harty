import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../data/datasources/kakao_local_api.dart';

/// 동 + 시를 묶는 지역 정보
class RegionInfo {
  final String dong;
  final String city;
  final String district;

  const RegionInfo({
    required this.dong,
    required this.city,
    this.district = '',
  });

  Map<String, dynamic> toJson() => {
        'dong': dong,
        'city': city,
        'district': district,
      };

  factory RegionInfo.fromJson(Map<String, dynamic> json) => RegionInfo(
        dong: json['dong'] as String? ?? '',
        city: json['city'] as String? ?? '',
        district: json['district'] as String? ?? '',
      );

  @override
  bool operator ==(Object other) =>
      other is RegionInfo && other.dong == dong && other.city == city;

  @override
  int get hashCode => Object.hash(dong, city);
}

class LocationState {
  final String dong; // 동 단위 (예: 야탑동) — 재활 업체/병원 조회용
  final String city; // 시 단위 (예: 성남시) — 복지 정책 조회용
  final String district; // 표시용 (예: 경기 성남시 분당구)
  final List<RegionInfo> recentRegions;
  final bool isLoadingGps;
  final String? gpsError;

  const LocationState({
    this.dong = '도화동',
    this.city = '인천광역시',
    this.district = '',
    this.recentRegions = const [],
    this.isLoadingGps = false,
    this.gpsError,
  });

  LocationState copyWith({
    String? dong,
    String? city,
    String? district,
    List<RegionInfo>? recentRegions,
    bool? isLoadingGps,
    String? gpsError,
  }) {
    return LocationState(
      dong: dong ?? this.dong,
      city: city ?? this.city,
      district: district ?? this.district,
      recentRegions: recentRegions ?? this.recentRegions,
      isLoadingGps: isLoadingGps ?? this.isLoadingGps,
      gpsError: gpsError,
    );
  }
}

class LocationNotifier extends StateNotifier<LocationState> {
  static const _dongKey = 'selected_dong';
  static const _cityKey = 'selected_city';
  static const _districtKey = 'selected_district';
  static const _recentKey = 'recent_regions_v2';

  final KakaoLocalApi _kakaoApi;

  LocationNotifier(this._kakaoApi) : super(const LocationState()) {
    _loadSaved();
  }

  Future<void> _loadSaved() async {
    final prefs = await SharedPreferences.getInstance();
    final recentJson = prefs.getStringList(_recentKey) ?? [];
    final recentRegions = recentJson.map((s) {
      try {
        return RegionInfo.fromJson(jsonDecode(s) as Map<String, dynamic>);
      } catch (_) {
        return null;
      }
    }).whereType<RegionInfo>().toList();

    state = state.copyWith(
      dong: prefs.getString(_dongKey) ?? '도화동',
      city: prefs.getString(_cityKey) ?? '인천광역시',
      district: prefs.getString(_districtKey) ?? '',
      recentRegions: recentRegions,
    );
  }

  Future<void> selectRegion(
    String dong, {
    required String city,
    String district = '',
  }) async {
    final info = RegionInfo(dong: dong, city: city, district: district);
    final recent = [
      info,
      ...state.recentRegions.where((r) => r != info),
    ].take(5).toList();

    state = state.copyWith(
      dong: dong,
      city: city,
      district: district,
      recentRegions: recent,
    );

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_dongKey, dong);
    await prefs.setString(_cityKey, city);
    await prefs.setString(_districtKey, district);
    await prefs.setStringList(
      _recentKey,
      recent.map((r) => jsonEncode(r.toJson())).toList(),
    );
  }

  Future<void> fetchCurrentLocation() async {
    state = state.copyWith(isLoadingGps: true, gpsError: null);

    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        state = state.copyWith(
          isLoadingGps: false,
          gpsError: '위치 서비스를 켜주세요.',
        );
        return;
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          state = state.copyWith(
            isLoadingGps: false,
            gpsError: '위치 권한을 허용해주세요.',
          );
          return;
        }
      }
      if (permission == LocationPermission.deniedForever) {
        state = state.copyWith(
          isLoadingGps: false,
          gpsError: '설정에서 위치 권한을 허용해주세요.',
        );
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 10),
        ),
      );

      final result = await _kakaoApi.reverseGeocode(
        position.latitude,
        position.longitude,
      );

      final city = _extractCity(result.depth1, result.depth2);

      await selectRegion(
        result.regionName,
        city: city,
        district: result.subtitle,
      );
      state = state.copyWith(isLoadingGps: false);
    } on DioException catch (e) {
      final statusCode = e.response?.statusCode;
      final gpsError = switch (statusCode) {
        401 => '카카오 API 키가 유효하지 않습니다.',
        429 => '요청이 너무 많습니다. 잠시 후 다시 시도해주세요.',
        _ => '위치 정보 조회에 실패했습니다. (${e.message})',
      };
      state = state.copyWith(isLoadingGps: false, gpsError: gpsError);
    } catch (e) {
      state = state.copyWith(
        isLoadingGps: false,
        gpsError: e.toString().replaceAll('Exception: ', ''),
      );
    }
  }

  /// depth1 + depth2에서 시 단위 추출
  String _extractCity(String depth1, String depth2) {
    // 광역시/특별시 — depth1 자체가 시
    final fullName = _fullCityName(depth1);
    if (fullName != null) return fullName;
    if (depth1.endsWith('시')) return depth1;

    // 도 단위 — depth2에서 시 추출 ("성남시 분당구" → "성남시")
    for (final part in depth2.split(' ')) {
      if (part.endsWith('시')) return part;
    }

    return depth2.isNotEmpty ? depth2 : depth1;
  }

  String? _fullCityName(String short) {
    const map = {
      '서울': '서울특별시',
      '인천': '인천광역시',
      '부산': '부산광역시',
      '대구': '대구광역시',
      '광주': '광주광역시',
      '대전': '대전광역시',
      '울산': '울산광역시',
      '세종': '세종특별자치시',
    };
    return map[short];
  }
}

final locationProvider =
    StateNotifierProvider<LocationNotifier, LocationState>((ref) {
  return LocationNotifier(ref.watch(kakaoLocalApiProvider));
});
