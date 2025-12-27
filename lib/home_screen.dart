import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

import 'camera_screen.dart';
import 'map_screen.dart';
import 'chat_screen.dart';
import 'profile_screen.dart';

import 'place_model.dart';
import 'location_service.dart';
import 'firebase_service.dart';
import 'local_storage_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  Position? _position;
  bool _isLoadingLocation = false;
  bool _isLoadingPlaces = true;
  String _errorMessage = '';
  List<Place> _places = [];

  @override
  void initState() {
    super.initState();
    _loadPlaces();
  }

  Future<void> _loadPlaces() async {
    try {
      final cloudPlaces = await FirebaseService.instance.fetchPlaces();

      if (cloudPlaces.isNotEmpty) {
        await LocalStorageService.savePlaces(cloudPlaces);
        _places = cloudPlaces;
      } else {
        _places = await LocalStorageService.getPlaces();
      }
    } catch (e) {
      _errorMessage = 'Failed to load places';
    } finally {
      if (mounted) {
        setState(() => _isLoadingPlaces = false);
      }
    }
  }

  Future<void> _getLocation() async {
    setState(() {
      _isLoadingLocation = true;
      _errorMessage = '';
    });

    final position = await LocationService.getCurrentLocation();

    if (!mounted) return;

    if (position == null) {
      setState(() {
        _isLoadingLocation = false;
        _errorMessage = 'Location permission required';
      });
      return;
    }

    setState(() {
      _position = position;
      _isLoadingLocation = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      _buildHomePage(),
      ChatScreen(),      // ❌ NO const
      ProfileScreen(),   // ❌ NO const
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Smart Location Info'),
        centerTitle: true,
      ),
      body: pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.chat),
            label: 'Chat',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  Widget _buildHomePage() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          FilledButton.icon(
            icon: const Icon(Icons.my_location),
            label: const Text('Detect My Location'),
            onPressed: _isLoadingLocation ? null : _getLocation,
          ),
          const SizedBox(height: 20),
          if (_isLoadingLocation || _isLoadingPlaces)
            const CircularProgressIndicator(),
          if (_position != null) _buildLocationCard(),
          if (_errorMessage.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Text(
                _errorMessage,
                style: const TextStyle(color: Colors.red),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildLocationCard() {
    return Card(
      margin: const EdgeInsets.only(top: 20),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text('Latitude: ${_position!.latitude.toStringAsFixed(5)}'),
            Text('Longitude: ${_position!.longitude.toStringAsFixed(5)}'),
            const SizedBox(height: 16),
            FilledButton.icon(
              icon: const Icon(Icons.camera),
              label: const Text('Open Camera'),
              onPressed: _places.isEmpty
                  ? null
                  : () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => CameraScreen(
                            position: _position!,
                            places: _places,
                          ),
                        ),
                      );
                    },
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              icon: const Icon(Icons.map),
              label: const Text('Open Map'),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const MapScreen(),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
