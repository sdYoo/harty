import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 카카오 로컬 API 응답: 키워드로 검색된 동네 정보
class KakaoRegionResult {
  final String regionName; // 동 이름 (예: 도화동)
  final String addressName; // 전체 주소 (예: 인천광역시 미추홀구 도화동)
  final String depth1; // 시/도 (예: 인천광역시)
  final String depth2; // 구/군 (예: 미추홀구)
  final String depth3; // 동/읍/면 (예: 도화동)
  final double latitude;
  final double longitude;

  const KakaoRegionResult({
    required this.regionName,
    required this.addressName,
    required this.depth1,
    required this.depth2,
    required this.depth3,
    required this.latitude,
    required this.longitude,
  });

  /// 표시용 부제목 (시/도 + 구/군)
  String get subtitle => '$depth1 $depth2';
}

class KakaoLocalApi {
  late final Dio _dio;
  final String _apiKey;

  KakaoLocalApi()
      : _apiKey = dotenv.env['KAKAO_REST_API_KEY'] ?? '' {
    _dio = Dio(BaseOptions(
      baseUrl: 'https://dapi.kakao.com',
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      headers: {
        'Authorization': 'KakaoAK $_apiKey',
      },
    ));
  }

  bool get hasValidKey =>
      _apiKey.isNotEmpty && _apiKey != 'YOUR_KAKAO_REST_API_KEY_HERE';

  /// 동네 검색: 주소 검색 → 결과 없으면 키워드 검색 fallback
  Future<List<KakaoRegionResult>> searchRegion(String query) async {
    final q = query.trim();
    if (q.isEmpty || !hasValidKey) return [];

    try {
      // 1차: 주소 검색 API
      var results = await _searchByAddress(q);

      // 2차: 결과 없으면 키워드 검색으로 fallback
      if (results.isEmpty) {
        results = await _searchByKeyword(q);
      }

      // 중복 제거 (같은 시/구/동)
      final seen = <String>{};
      return results.where((r) {
        final key = '${r.depth1}_${r.depth2}_${r.depth3}';
        return seen.add(key);
      }).toList();
    } catch (e) {
      debugPrint('[KakaoLocalApi] searchRegion error: $e');
      return [];
    }
  }

  /// 주소 검색 API: /v2/local/search/address.json
  Future<List<KakaoRegionResult>> _searchByAddress(String query) async {
    final response = await _dio.get(
      '/v2/local/search/address.json',
      queryParameters: {
        'query': query,
        'size': 15,
        'analyze_type': 'similar',
      },
    );

    final documents = response.data['documents'] as List? ?? [];
    final results = <KakaoRegionResult>[];

    for (final doc in documents) {
      final parsed = _parseAddressDocument(doc as Map<String, dynamic>);
      if (parsed != null) results.add(parsed);
    }

    return results;
  }

  /// 키워드 검색 API: /v2/local/search/keyword.json
  /// "야탑동" 같은 동 이름으로 검색 시 주민센터/동사무소 등 장소를 찾아
  /// 해당 지역의 행정동 정보를 추출
  Future<List<KakaoRegionResult>> _searchByKeyword(String query) async {
    final response = await _dio.get(
      '/v2/local/search/keyword.json',
      queryParameters: {
        'query': query,
        'size': 15,
      },
    );

    final documents = response.data['documents'] as List? ?? [];
    final results = <KakaoRegionResult>[];

    for (final doc in documents) {
      final addressName =
          (doc['address_name'] as String?)?.trim() ?? '';
      if (addressName.isEmpty) continue;

      final parsed = _parseAddressName(
        addressName,
        lat: double.tryParse(doc['y']?.toString() ?? '') ?? 0,
        lng: double.tryParse(doc['x']?.toString() ?? '') ?? 0,
      );
      if (parsed != null) results.add(parsed);
    }

    return results;
  }

  /// 주소 검색 document 파싱 (address 객체 + address_name fallback)
  KakaoRegionResult? _parseAddressDocument(Map<String, dynamic> doc) {
    final address = doc['address'] as Map<String, dynamic>?;

    // address 객체가 있으면 구조화된 데이터 사용
    if (address != null) {
      final depth3 =
          (address['region_3depth_name'] as String?)?.trim() ?? '';
      final depth3H =
          (address['region_3depth_h_name'] as String?)?.trim() ?? '';
      final dong = depth3H.isNotEmpty ? depth3H : depth3;
      if (dong.isEmpty) return null;

      return KakaoRegionResult(
        regionName: dong,
        addressName: doc['address_name'] as String? ?? '',
        depth1: (address['region_1depth_name'] as String?)?.trim() ?? '',
        depth2: (address['region_2depth_name'] as String?)?.trim() ?? '',
        depth3: dong,
        latitude: double.tryParse(address['y']?.toString() ?? '') ?? 0,
        longitude: double.tryParse(address['x']?.toString() ?? '') ?? 0,
      );
    }

    // address 객체가 null이면 address_name 문자열에서 파싱
    final addressName = (doc['address_name'] as String?)?.trim() ?? '';
    return _parseAddressName(
      addressName,
      lat: double.tryParse(doc['y']?.toString() ?? '') ?? 0,
      lng: double.tryParse(doc['x']?.toString() ?? '') ?? 0,
    );
  }

  /// "경기 성남시 분당구 야탑동" 형태의 주소 문자열을 파싱
  KakaoRegionResult? _parseAddressName(
    String addressName, {
    required double lat,
    required double lng,
  }) {
    if (addressName.isEmpty) return null;

    // "경기 성남시 분당구 야탑동" → ["경기", "성남시", "분당구", "야탑동"]
    final parts = addressName.split(' ').where((p) => p.isNotEmpty).toList();
    if (parts.length < 2) return null;

    final depth1 = parts[0]; // 시/도
    final dong = parts.last; // 마지막이 동/읍/면
    // 동/읍/면이 아닌 번지 등이면 무시
    if (!dong.endsWith('동') &&
        !dong.endsWith('읍') &&
        !dong.endsWith('면') &&
        !dong.endsWith('리') &&
        !dong.endsWith('가')) {
      return null;
    }

    // 중간 부분은 구/군/시
    final depth2 = parts.length >= 3
        ? parts.sublist(1, parts.length - 1).join(' ')
        : '';

    return KakaoRegionResult(
      regionName: dong,
      addressName: addressName,
      depth1: depth1,
      depth2: depth2,
      depth3: dong,
      latitude: lat,
      longitude: lng,
    );
  }

  /// 좌표 → 행정동 변환 (역지오코딩)
  /// 에러 시 null이 아닌 예외를 throw하여 호출자가 원인을 알 수 있도록 함
  Future<KakaoRegionResult> reverseGeocode(
    double latitude,
    double longitude,
  ) async {
    if (!hasValidKey) {
      throw Exception('카카오 API 키가 설정되지 않았습니다.');
    }

    final response = await _dio.get(
      '/v2/local/geo/coord2regioncode.json',
      queryParameters: {
        'x': longitude,
        'y': latitude,
      },
    );

    final documents = response.data['documents'] as List? ?? [];

    Map<String, dynamic>? hRegion;
    Map<String, dynamic>? bRegion;

    for (final doc in documents) {
      if (doc['region_type'] == 'H') {
        hRegion = doc as Map<String, dynamic>;
      } else if (doc['region_type'] == 'B') {
        bRegion = doc as Map<String, dynamic>;
      }
    }

    final region = hRegion ?? bRegion;
    if (region == null) {
      throw Exception('해당 좌표의 지역 정보가 없습니다.');
    }

    final depth3 =
        (region['region_3depth_name'] as String?)?.trim() ?? '';
    if (depth3.isEmpty) {
      throw Exception('동 단위 지역 정보를 찾을 수 없습니다.');
    }

    return KakaoRegionResult(
      regionName: depth3,
      addressName: region['address_name'] as String? ?? '',
      depth1: region['region_1depth_name'] as String? ?? '',
      depth2: region['region_2depth_name'] as String? ?? '',
      depth3: depth3,
      latitude: latitude,
      longitude: longitude,
    );
  }
}

final kakaoLocalApiProvider = Provider<KakaoLocalApi>((ref) {
  return KakaoLocalApi();
});
