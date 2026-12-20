import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:safestep/CaregiverScreen.dart';
import 'package:safestep/HomeScreen.dart';
import 'package:safestep/MessageScreen.dart';
import 'package:geocoding/geocoding.dart';

class LocationScreen extends StatefulWidget {
  const LocationScreen({super.key});

  @override
  State<LocationScreen> createState() => _LocationScreenState();
}

class _LocationScreenState extends State<LocationScreen> {
  bool isLocationSharing = false;
  bool _isLoadingLocation = false;
  String selectedDuration = 'Always on';
  int _currentIndex = 1;

  final MapController _mapController = MapController();
  LatLng? _currentPosition;
  String _lastUpdatedText = 'Location not loaded yet';
  String _currentCity = 'Tap to load location';

  @override
  void initState() {
    super.initState();
    _checkAndFetchLocation();
  }

  Future<void> _checkAndFetchLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      if (!mounted) return;
      setState(() {
        isLocationSharing = false;
        _lastUpdatedText = 'GPS is turned off';
      });
      return;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.always ||
        permission == LocationPermission.whileInUse) {
      await _getCurrentLocation();
    } else {
      if (!mounted) return;
      setState(() {
        isLocationSharing = false;
        _lastUpdatedText = 'Permission required';
      });
    }
  }

  Future<void> _getCurrentLocation() async {
    setState(() {
      _isLoadingLocation = true;
    });

    try {
      Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      if (!mounted) return;

      final latLng = LatLng(position.latitude, position.longitude);
      setState(() {
        _currentPosition = latLng;
        isLocationSharing = true;
        _isLoadingLocation = false;
        _lastUpdatedText = 'Updated just now';
      });

      _mapController.move(latLng, 15.0);
      await _updateCityName(position.latitude, position.longitude);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoadingLocation = false;
        _lastUpdatedText = 'Unable to get location';
      });
    }
  }

  Future<void> _updateCityName(double lat, double lng) async {
    try {
      final List<Placemark> placemarks = await placemarkFromCoordinates(lat, lng);
      if (!mounted || placemarks.isEmpty) return;

      final Placemark place = placemarks.first;
      final String city =
          place.locality ??
              place.subAdministrativeArea ??
              place.administrativeArea ??
              'Unknown location';

      setState(() {
        _currentCity = city;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _currentCity = 'Current location';
      });
    }
  }

  Future<void> _handleAllowLocation() async {
    //  Check mobile GPS/Location service
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      await Geolocator.openLocationSettings();
      return;
    }

    // Permission check and request
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        if (!mounted) return;
        setState(() {
          isLocationSharing = false;
          _lastUpdatedText = 'Permission denied';
        });
        return;
      }
    }

    // Opens phone settings if access denied

    if (permission == LocationPermission.deniedForever) {
      await Geolocator.openAppSettings();
      return;
    }

    // fetch Current location And show on map
    await _getCurrentLocation();
  }

  void _requestLocationPermission(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text(
            'Allow Location Access',
            style: TextStyle(
              color: Color(0xFF1E549A),
              fontWeight: FontWeight.bold,
            ),
          ),
          content: const Text(
            'The SafeStep app needs your device\'s location access to share your live location.',
          ),
          actions: [
            TextButton(
              child: const Text('Deny', style: TextStyle(color: Colors.red)),
              onPressed: () {
                setState(() {
                  isLocationSharing = false;
                });
                Navigator.of(dialogContext).pop();
              },
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF002D5D),
              ),
              child: const Text('Allow', style: TextStyle(color: Colors.white)),
              onPressed: () async {
                Navigator.of(dialogContext).pop();
                await _handleAllowLocation();
              },
            ),
          ],
        );
      },
    );
  }

  void _showDurationBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (BuildContext context) {
        return Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Select Duration',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF002D5D),
                ),
              ),
              const SizedBox(height: 10),
              ListTile(
                title: const Text('Always on'),
                onTap: () {
                  setState(() => selectedDuration = 'Always on');
                  Navigator.pop(context);
                },
              ),
              ListTile(
                title: const Text('For 1 Hour'),
                onTap: () {
                  setState(() => selectedDuration = 'For 1 Hour');
                  Navigator.pop(context);
                },
              ),
              ListTile(
                title: const Text('Until turned off'),
                onTap: () {
                  setState(() => selectedDuration = 'Until turned off');
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final LatLng displayCenter =
        _currentPosition ?? const LatLng(32.0709, 73.6880);

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF063465)),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Live Location',
          style: TextStyle(
            color: Color(0xFF063465),
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: Stack(
        children: [
          Column(
            children: [
              // Real Map Section
              Expanded(
                flex: 3,
                child: Stack(
                  children: [
                    FlutterMap(
                      mapController: _mapController,
                      options: MapOptions(
                        initialCenter: displayCenter,
                        initialZoom: 15.0,
                      ),
                      children: [
                        TileLayer(
                          urlTemplate:
                          'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                          userAgentPackageName: 'com.example.safestep',
                        ),
                        if (_currentPosition != null)
                          MarkerLayer(
                            markers: [
                              Marker(
                                point: _currentPosition!,
                                width: 45,
                                height: 45,
                                child: const Icon(
                                  Icons.location_pin,
                                  color: Color(0xFF063465),
                                  size: 42,
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                    if (_isLoadingLocation)
                      const Center(
                        child: CircularProgressIndicator(
                          color: Color(0xFF063465),
                        ),
                      ),
                  ],
                ),
              ),

              Expanded(
                flex: 4,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(20, 55, 20, 20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(24)),
                    border: Border(
                      top: BorderSide(
                        color: Colors.blue.shade300,
                        width: 1,
                      ),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Location sharing',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF063465),
                            ),
                          ),
                          Switch(
                            value: isLocationSharing,
                            onChanged: (value) {
                              if (value) {
                                _requestLocationPermission(context);
                              } else {
                                setState(() {
                                  isLocationSharing = false;
                                });
                              }
                            },
                            activeColor: Colors.green.shade600,
                          ),
                        ],
                      ),
                      const Divider(height: 24),
                      InkWell(
                        onTap: () => _showDurationBottomSheet(context),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4.0),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Duration',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF063465),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    selectedDuration,
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                ],
                              ),
                              const Icon(Icons.chevron_right, color: Colors.grey),
                            ],
                          ),
                        ),
                      ),
                      const Divider(height: 24),
                      const Text(
                        'Caregiver No.',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF063465),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 10,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              '+92 3459149862',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            InkWell(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                    const CaregiverScreen(),
                                  ),
                                );
                              },
                              borderRadius: BorderRadius.circular(20),
                              child: const Padding(
                                padding: EdgeInsets.all(4.0),
                                child:
                                Icon(Icons.chevron_right, color: Colors.grey),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          Positioned(
            top: MediaQuery.of(context).size.height * 0.30,
            left: 50,
            right: 50,
            child: InkWell(
              onTap: _handleAllowLocation,
              borderRadius: BorderRadius.circular(24),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: Colors.blue.shade300, width: 1),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 8,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.location_pin,
                      color: Color(0xFF063465),
                      size: 28,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _currentPosition != null
                                ? _currentCity
                                : 'Tap to load location',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _currentPosition != null
                                ? '${_currentPosition!.latitude.toStringAsFixed(4)}, ${_currentPosition!.longitude.toStringAsFixed(4)} • $_lastUpdatedText'
                                : _lastUpdatedText,
                            style: const TextStyle(
                              fontSize: 11,
                              color: Colors.grey,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),

      // Bottom Navigation Bar
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          border: const Border(
            top: BorderSide(
              color: Color(0xFF063465),
              width: 1,
            ),
          ),
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(24),
            topRight: Radius.circular(24),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.2),
              spreadRadius: 2,
              blurRadius: 10,
              offset: const Offset(0, -3),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(24),
            topRight: Radius.circular(24),
          ),
          child: BottomNavigationBar(
            currentIndex: _currentIndex,
            onTap: (index) {
              if (index == 0) {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const HomeScreen(),
                  ),
                      (route) => false,
                );
              } else if (index == 1) {
                return;
              } else if (index == 2) {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const MessagesScreen(),
                  ),
                      (route) => false,
                );
              }
            },
            type: BottomNavigationBarType.fixed,
            backgroundColor: Colors.white,
            selectedItemColor: const Color(0xFF063465),
            unselectedItemColor: const Color(0xFF063465),
            items: [
              const BottomNavigationBarItem(
                icon: Icon(Icons.home_outlined),
                activeIcon: Icon(Icons.home),
                label: 'Home',
              ),
              const BottomNavigationBarItem(
                icon: Icon(Icons.location_on_outlined),
                activeIcon: Icon(Icons.location_on),
                label: 'Location',
              ),
              BottomNavigationBarItem(
                icon: SizedBox(
                  width: 20,
                  height: 20,
                  child: Image.asset(
                    'assets/icons/msglogo.png',
                    fit: BoxFit.contain,
                  ),
                ),
                activeIcon: SizedBox(
                  width: 24,
                  height: 24,
                  child: Image.asset(
                    'assets/icons/send.png',
                    fit: BoxFit.contain,
                    color: const Color(0xFF063465),
                    colorBlendMode: BlendMode.srcIn,
                  ),
                ),
                label: 'Messages',
              ),
            ],
          ),
        ),
      ),
    );
  }
}