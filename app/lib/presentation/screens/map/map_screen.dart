import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import '../../../core/constants/app_colors.dart';
import '../../../data/models/rehab_center_model.dart';
import '../../providers/rehab_center_provider.dart';

// 도화동 중심 좌표
const _doHwaDongCenter = LatLng(37.4540, 126.6620);

class MapScreen extends ConsumerStatefulWidget {
  const MapScreen({super.key});

  @override
  ConsumerState<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends ConsumerState<MapScreen> {
  final MapController _mapController = MapController();
  String _selectedFilter = 'ALL';

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(rehabCenterProvider.notifier).fetchByRegion('미추홀구');
    });
  }

  List<RehabCenterModel> _filteredCenters(List<RehabCenterModel> centers) {
    if (_selectedFilter == 'ALL') return centers;
    return centers.where((c) => c.type == _selectedFilter).toList();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(rehabCenterProvider);
    final filtered = _filteredCenters(state.centers);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          '내 근처 재활센터',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.my_location_rounded),
            onPressed: () {
              _mapController.move(_doHwaDongCenter, 14.5);
              ref.read(rehabCenterProvider.notifier).selectCenter(null);
            },
            color: AppColors.hartyBlue,
          ),
        ],
      ),
      body: Column(
        children: [
          // 필터 칩
          _buildFilterChips(),

          // 지도
          Expanded(
            flex: 3,
            child: state.isLoading
                ? const Center(
                    child: CircularProgressIndicator(
                      color: AppColors.hartyBlue,
                      strokeWidth: 2,
                    ),
                  )
                : _buildMap(filtered),
          ),

          // 하단 선택된 센터 정보 또는 리스트
          if (state.selected != null)
            _SelectedCenterCard(
              center: state.selected!,
              onClose: () =>
                  ref.read(rehabCenterProvider.notifier).selectCenter(null),
            )
          else
            _buildCenterList(filtered),
        ],
      ),
    );
  }

  Widget _buildFilterChips() {
    final filters = [
      ('ALL', '전체', Icons.apps_rounded),
      ('HOSPITAL', '병원', Icons.local_hospital_rounded),
      ('REHAB_CENTER', '재활센터', Icons.healing_rounded),
      ('WELFARE_CENTER', '복지관', Icons.volunteer_activism_rounded),
    ];

    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: filters.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final (value, label, icon) = filters[index];
          final isSelected = _selectedFilter == value;
          return FilterChip(
            selected: isSelected,
            label: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 14,
                    color: isSelected ? Colors.white : AppColors.textSecondary),
                const SizedBox(width: 4),
                Text(label),
              ],
            ),
            labelStyle: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: isSelected ? Colors.white : AppColors.textSecondary,
            ),
            selectedColor: AppColors.hartyBlue,
            backgroundColor: AppColors.background,
            showCheckmark: false,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: BorderSide(
                color: isSelected ? AppColors.hartyBlue : AppColors.border,
              ),
            ),
            onSelected: (_) {
              setState(() => _selectedFilter = value);
              ref.read(rehabCenterProvider.notifier).selectCenter(null);
            },
          );
        },
      ),
    );
  }

  Widget _buildMap(List<RehabCenterModel> centers) {
    final selected = ref.watch(rehabCenterProvider).selected;

    return FlutterMap(
      mapController: _mapController,
      options: MapOptions(
        initialCenter: _doHwaDongCenter,
        initialZoom: 14.5,
        onTap: (_, __) {
          ref.read(rehabCenterProvider.notifier).selectCenter(null);
        },
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.harty.app',
        ),
        // 현재 위치 마커 (도화동 기준)
        MarkerLayer(
          markers: [
            Marker(
              point: _doHwaDongCenter,
              width: 20,
              height: 20,
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.hartyBlue,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 3),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.hartyBlue.withValues(alpha: 0.3),
                      blurRadius: 8,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        // 센터 마커들
        MarkerLayer(
          markers: centers.map((center) {
            final isSelected = selected?.id == center.id;
            return Marker(
              point: LatLng(center.latitude, center.longitude),
              width: isSelected ? 48 : 40,
              height: isSelected ? 48 : 40,
              child: GestureDetector(
                onTap: () {
                  ref.read(rehabCenterProvider.notifier).selectCenter(center);
                  _mapController.move(
                    LatLng(center.latitude, center.longitude),
                    15.5,
                  );
                },
                child: _MarkerIcon(
                  type: center.type,
                  isSelected: isSelected,
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildCenterList(List<RehabCenterModel> centers) {
    if (centers.isEmpty) {
      return const SizedBox(
        height: 80,
        child: Center(
          child: Text(
            '검색 결과가 없습니다.',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
          ),
        ),
      );
    }

    return SizedBox(
      height: 130,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        itemCount: centers.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          final center = centers[index];
          return _CenterListCard(
            center: center,
            onTap: () {
              ref.read(rehabCenterProvider.notifier).selectCenter(center);
              _mapController.move(
                LatLng(center.latitude, center.longitude),
                15.5,
              );
            },
          );
        },
      ),
    );
  }
}

class _MarkerIcon extends StatelessWidget {
  final String type;
  final bool isSelected;

  const _MarkerIcon({required this.type, required this.isSelected});

  @override
  Widget build(BuildContext context) {
    final color = switch (type) {
      'HOSPITAL' => const Color(0xFFE53E3E),
      'REHAB_CENTER' => AppColors.hartyBlue,
      'WELFARE_CENTER' => AppColors.healingGreen,
      _ => AppColors.textSecondary,
    };

    final icon = switch (type) {
      'HOSPITAL' => Icons.local_hospital_rounded,
      'REHAB_CENTER' => Icons.healing_rounded,
      'WELFARE_CENTER' => Icons.volunteer_activism_rounded,
      _ => Icons.place_rounded,
    };

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        color: isSelected ? color : Colors.white,
        shape: BoxShape.circle,
        border: Border.all(color: color, width: 2.5),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: isSelected ? 0.4 : 0.2),
            blurRadius: isSelected ? 12 : 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Center(
        child: Icon(
          icon,
          size: isSelected ? 22 : 18,
          color: isSelected ? Colors.white : color,
        ),
      ),
    );
  }
}

class _SelectedCenterCard extends StatelessWidget {
  final RehabCenterModel center;
  final VoidCallback onClose;

  const _SelectedCenterCard({required this.center, required this.onClose});

  @override
  Widget build(BuildContext context) {
    final typeColor = switch (center.type) {
      'HOSPITAL' => const Color(0xFFE53E3E),
      'REHAB_CENTER' => AppColors.hartyBlue,
      'WELFARE_CENTER' => AppColors.healingGreen,
      _ => AppColors.textSecondary,
    };

    return Container(
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: typeColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  center.typeLabel,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: typeColor,
                  ),
                ),
              ),
              const Spacer(),
              GestureDetector(
                onTap: onClose,
                child: const Icon(Icons.close, size: 18, color: AppColors.textHint),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            center.name,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              const Icon(Icons.location_on_outlined, size: 13, color: AppColors.textHint),
              const SizedBox(width: 3),
              Expanded(
                child: Text(
                  center.address,
                  style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                ),
              ),
            ],
          ),
          if (center.phone != null) ...[
            const SizedBox(height: 2),
            Row(
              children: [
                const Icon(Icons.phone_outlined, size: 13, color: AppColors.textHint),
                const SizedBox(width: 3),
                Text(
                  center.phone!,
                  style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                ),
              ],
            ),
          ],
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 4,
            children: center.specialties.map((s) {
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  s,
                  style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class _CenterListCard extends StatelessWidget {
  final RehabCenterModel center;
  final VoidCallback onTap;

  const _CenterListCard({required this.center, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final typeColor = switch (center.type) {
      'HOSPITAL' => const Color(0xFFE53E3E),
      'REHAB_CENTER' => AppColors.hartyBlue,
      'WELFARE_CENTER' => AppColors.healingGreen,
      _ => AppColors.textSecondary,
    };

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 200,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  switch (center.type) {
                    'HOSPITAL' => Icons.local_hospital_rounded,
                    'REHAB_CENTER' => Icons.healing_rounded,
                    'WELFARE_CENTER' => Icons.volunteer_activism_rounded,
                    _ => Icons.place_rounded,
                  },
                  size: 14,
                  color: typeColor,
                ),
                const SizedBox(width: 4),
                Text(
                  center.typeLabel,
                  style: TextStyle(fontSize: 11, color: typeColor, fontWeight: FontWeight.w600),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              center.name,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Text(
              center.address,
              style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const Spacer(),
            Wrap(
              spacing: 4,
              children: center.specialties.take(2).map((s) {
                return Text(
                  '#$s',
                  style: TextStyle(
                    fontSize: 10,
                    color: AppColors.hartyBlue.withValues(alpha: 0.7),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}
