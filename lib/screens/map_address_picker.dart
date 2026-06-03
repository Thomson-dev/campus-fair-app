import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../core/colors.dart';

class MapAddressPicker extends StatefulWidget {
  final LatLng? initial;
  const MapAddressPicker({super.key, this.initial});

  @override
  State<MapAddressPicker> createState() => _MapAddressPickerState();
}

class _MapAddressPickerState extends State<MapAddressPicker> {
  // Default center: UNILAG main campus
  static const _unilag = LatLng(6.5159, 3.3860);

  GoogleMapController? _mapCtrl;
  late LatLng _center;
  String _address = 'Move the map to set your location';
  bool _geocoding = false;
  bool _locating = false;

  @override
  void initState() {
    super.initState();
    _center = widget.initial ?? _unilag;
  }

  @override
  void dispose() {
    _mapCtrl?.dispose();
    super.dispose();
  }

  Future<void> _onCameraIdle() async {
    setState(() => _geocoding = true);
    try {
      final placemarks = await placemarkFromCoordinates(_center.latitude, _center.longitude);
      if (placemarks.isNotEmpty && mounted) {
        final p = placemarks.first;
        final parts = [p.street, p.subLocality, p.locality]
            .where((s) => s != null && s!.isNotEmpty)
            .map((s) => s!)
            .toList();
        setState(() => _address = parts.isNotEmpty ? parts.join(', ') : 'Selected location');
      }
    } catch (_) {
      if (mounted) {
        setState(() => _address = 'Lat ${_center.latitude.toStringAsFixed(5)}, Lng ${_center.longitude.toStringAsFixed(5)}');
      }
    } finally {
      if (mounted) setState(() => _geocoding = false);
    }
  }

  Future<void> _goToCurrentLocation() async {
    setState(() => _locating = true);
    try {
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.deniedForever) {
        Get.snackbar('Permission denied', 'Enable location in device settings.',
            snackPosition: SnackPosition.TOP, backgroundColor: AppColors.surface,
            margin: const EdgeInsets.all(16), duration: const Duration(seconds: 3));
        return;
      }
      final pos = await Geolocator.getCurrentPosition(locationSettings: const LocationSettings(accuracy: LocationAccuracy.high));
      _center = LatLng(pos.latitude, pos.longitude);
      await _mapCtrl?.animateCamera(CameraUpdate.newLatLngZoom(_center, 17));
    } catch (_) {
      Get.snackbar('Could not get location', 'Check your GPS signal.',
          snackPosition: SnackPosition.TOP, backgroundColor: AppColors.surface, margin: const EdgeInsets.all(16));
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomPad = MediaQuery.of(context).padding.bottom;
    final topPad = MediaQuery.of(context).padding.top;

    return Scaffold(
      body: Stack(
        children: [
          // ── Full-screen map ──────────────────────────────────────────
          GoogleMap(
            initialCameraPosition: CameraPosition(target: _center, zoom: 16.5),
            onMapCreated: (c) {
              _mapCtrl = c;
              _onCameraIdle();
            },
            onCameraMove: (pos) => _center = pos.target,
            onCameraIdle: _onCameraIdle,
            myLocationEnabled: true,
            myLocationButtonEnabled: false,
            zoomControlsEnabled: false,
            compassEnabled: false,
            mapToolbarEnabled: false,
          ),

          // ── Fixed center pin ─────────────────────────────────────────
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.location_pin, size: 52, color: AppColors.teal),
                Container(
                  width: 10, height: 5,
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.25),
                    borderRadius: BorderRadius.circular(5),
                  ),
                ),
              ],
            ),
          ),

          // ── Top: back + address bar ──────────────────────────────────
          Positioned(
            top: topPad + 12,
            left: 16,
            right: 16,
            child: Row(
              children: [
                // Back button
                Container(
                  width: 44, height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    shape: BoxShape.circle,
                    boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.12), blurRadius: 8, offset: const Offset(0, 2))],
                  ),
                  child: IconButton(
                    padding: EdgeInsets.zero,
                    icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
                    color: AppColors.textPrimary,
                    onPressed: Get.back,
                  ),
                ),
                const SizedBox(width: 10),
                // Address bar
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 8, offset: const Offset(0, 2))],
                    ),
                    child: _geocoding
                        ? Row(
                            children: [
                              SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.teal)),
                              const SizedBox(width: 10),
                              Text('Finding address…', style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textMuted)),
                            ],
                          )
                        : Row(
                            children: [
                              const Icon(Icons.location_on_rounded, size: 14, color: AppColors.teal),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  _address,
                                  style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textPrimary, height: 1.4),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
              ],
            ),
          ),

          // ── Current location button ──────────────────────────────────
          Positioned(
            bottom: 96 + bottomPad,
            right: 16,
            child: GestureDetector(
              onTap: _locating ? null : _goToCurrentLocation,
              child: Container(
                width: 48, height: 48,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  shape: BoxShape.circle,
                  boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.15), blurRadius: 8, offset: const Offset(0, 2))],
                ),
                child: _locating
                    ? const Padding(
                        padding: EdgeInsets.all(12),
                        child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.teal),
                      )
                    : const Icon(Icons.my_location_rounded, size: 22, color: AppColors.teal),
              ),
            ),
          ),

          // ── Bottom confirm bar ───────────────────────────────────────
          Positioned(
            bottom: 0, left: 0, right: 0,
            child: Container(
              padding: EdgeInsets.fromLTRB(20, 12, 20, 12 + bottomPad),
              decoration: BoxDecoration(
                color: AppColors.surface,
                border: Border(top: BorderSide(color: AppColors.border)),
              ),
              child: SizedBox(
                height: 52,
                child: Material(
                  color: AppColors.teal,
                  borderRadius: BorderRadius.circular(12),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => Get.back(result: _address),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.check_rounded, size: 18, color: Colors.white),
                        const SizedBox(width: 8),
                        Text('Use this location',
                            style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
