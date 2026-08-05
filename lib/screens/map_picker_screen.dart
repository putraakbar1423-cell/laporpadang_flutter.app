import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:laporpadang1/core/theme/app_colors.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

/// Screen untuk memilih lokasi di peta menggunakan OpenStreetMap
/// User bisa tap di peta atau gunakan current location
class MapPickerScreen extends StatefulWidget {
  final LatLng? initialLocation;
  
  const MapPickerScreen({
    super.key,
    this.initialLocation,
  });

  @override
  State<MapPickerScreen> createState() => _MapPickerScreenState();
}

class _MapPickerScreenState extends State<MapPickerScreen> {
  late MapController _mapController;
  LatLng? _selectedLocation;
  bool _loadingLocation = false;
  String? _addressName;
  bool _loadingAddress = false;
  
  // Default location: Kota Padang
  static const LatLng _padangCenter = LatLng(-0.947083, 100.417419);
  
  @override
  void initState() {
    super.initState();
    _mapController = MapController();
    _selectedLocation = widget.initialLocation ?? _padangCenter;
    if (_selectedLocation != null) {
      _getAddressFromCoordinates(_selectedLocation!);
    }
  }

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  /// Get address name from coordinates using Nominatim (OpenStreetMap)
  Future<void> _getAddressFromCoordinates(LatLng location) async {
    setState(() {
      _loadingAddress = true;
      _addressName = null;
    });

    try {
      final url = Uri.parse(
        'https://nominatim.openstreetmap.org/reverse?'
        'format=json&'
        'lat=${location.latitude}&'
        'lon=${location.longitude}&'
        'zoom=18&'
        'addressdetails=1',
      );

      final response = await http.get(
        url,
        headers: {
          'User-Agent': 'LaporPadang/1.0',
          'Accept-Language': 'id',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        
        // Build address from components
        String address = '';
        final addressData = data['address'] as Map<String, dynamic>?;
        
        if (addressData != null) {
          // Priority: road > suburb > city_district > city > state
          final road = addressData['road'] as String?;
          final suburb = addressData['suburb'] as String?;
          final cityDistrict = addressData['city_district'] as String?;
          final city = addressData['city'] as String?;
          
          if (road != null) {
            address = road;
            if (suburb != null) {
              address += ', $suburb';
            } else if (cityDistrict != null) {
              address += ', $cityDistrict';
            }
          } else if (suburb != null) {
            address = suburb;
          } else if (cityDistrict != null) {
            address = cityDistrict;
          } else if (city != null) {
            address = city;
          } else {
            address = data['display_name'] as String? ?? 'Lokasi tidak diketahui';
          }
        } else {
          address = data['display_name'] as String? ?? 'Lokasi tidak diketahui';
        }

        setState(() {
          _addressName = address;
          _loadingAddress = false;
        });
      } else {
        setState(() {
          _addressName = 'Gagal mendapatkan alamat';
          _loadingAddress = false;
        });
      }
    } catch (e) {
      setState(() {
        _addressName = 'Gagal mendapatkan alamat';
        _loadingAddress = false;
      });
    }
  }

  /// Get user's current location
  Future<void> _getCurrentLocation() async {
    setState(() => _loadingLocation = true);
    
    try {
      // Check if location services are enabled
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Layanan lokasi tidak aktif. Aktifkan GPS Anda.'),
              backgroundColor: Colors.orange,
            ),
          );
        }
        setState(() => _loadingLocation = false);
        return;
      }

      // Check permissions
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Izin lokasi ditolak.'),
                backgroundColor: Colors.red,
              ),
            );
          }
          setState(() => _loadingLocation = false);
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Izin lokasi ditolak permanen. Ubah di Settings.'),
              backgroundColor: Colors.red,
            ),
          );
        }
        setState(() => _loadingLocation = false);
        return;
      }

      // Get current position
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      final newLocation = LatLng(position.latitude, position.longitude);
      
      setState(() {
        _selectedLocation = newLocation;
        _loadingLocation = false;
      });

      // Move map to current location
      _mapController.move(_selectedLocation!, 15.0);
      
      // Get address for this location
      _getAddressFromCoordinates(newLocation);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal mendapatkan lokasi: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
      setState(() => _loadingLocation = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pilih Lokasi'),
        backgroundColor: AppColors.primaryGreen,
        foregroundColor: Colors.white,
        actions: [
          if (_selectedLocation != null)
            TextButton.icon(
              onPressed: () {
                // Return both location and address
                Navigator.pop(context, {
                  'location': _selectedLocation,
                  'address': _addressName ?? 'Lokasi dipilih dari peta',
                });
              },
              icon: const Icon(Icons.check, color: Colors.white),
              label: const Text(
                'Pilih',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
              ),
            ),
        ],
      ),
      body: Stack(
        children: [
          // Map
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _selectedLocation ?? _padangCenter,
              initialZoom: 13.0,
              minZoom: 5.0,
              maxZoom: 18.0,
              onTap: (tapPosition, point) {
                setState(() {
                  _selectedLocation = point;
                });
                // Get address for tapped location
                _getAddressFromCoordinates(point);
              },
            ),
            children: [
              // OpenStreetMap Tiles
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.laporpadang1',
                maxZoom: 19,
              ),
              
              // Marker for selected location
              if (_selectedLocation != null)
                MarkerLayer(
                  markers: [
                    Marker(
                      point: _selectedLocation!,
                      width: 60,
                      height: 60,
                      child: const Icon(
                        Icons.location_on,
                        size: 50,
                        color: AppColors.error,
                      ),
                    ),
                  ],
                ),
            ],
          ),
          
          // Info panel at top
          Positioned(
            top: 16,
            left: 16,
            right: 16,
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.info_outline,
                        color: AppColors.primaryGreen,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Text(
                          'Tap di peta untuk memilih lokasi',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (_selectedLocation != null) ...[
                    const SizedBox(height: 8),
                    const Divider(height: 1),
                    const SizedBox(height: 8),
                    if (_loadingAddress)
                      Row(
                        children: const [
                          SizedBox(
                            width: 12,
                            height: 12,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                          SizedBox(width: 8),
                          Text(
                            'Mencari alamat...',
                            style: TextStyle(fontSize: 12, color: AppColors.gray),
                          ),
                        ],
                      )
                    else if (_addressName != null)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.location_on,
                            size: 16,
                            color: AppColors.primaryGreen,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              _addressName!,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.black,
                              ),
                            ),
                          ),
                        ],
                      ),
                    const SizedBox(height: 4),
                    Text(
                      'Lat: ${_selectedLocation!.latitude.toStringAsFixed(6)}, '
                      'Lng: ${_selectedLocation!.longitude.toStringAsFixed(6)}',
                      style: const TextStyle(fontSize: 11, color: AppColors.gray),
                    ),
                  ],
                ],
              ),
            ),
          ),
          
          // Current location button
          Positioned(
            bottom: 100,
            right: 16,
            child: FloatingActionButton(
              heroTag: 'current_location',
              backgroundColor: Colors.white,
              onPressed: _loadingLocation ? null : _getCurrentLocation,
              child: _loadingLocation
                  ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(
                      Icons.my_location,
                      color: AppColors.primaryGreen,
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
