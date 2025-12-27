import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:geolocator/geolocator.dart';

import 'place_model.dart';

class CameraScreen extends StatefulWidget {
  final Position position;
  final List<Place> places;

  const CameraScreen({
    super.key,
    required this.position,
    required this.places,
  });

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> {
  CameraController? _controller;
  bool _isReady = false;
  String? _error;

  late final List<Place> _nearbyPlaces;

  @override
  void initState() {
    super.initState();
    _nearbyPlaces = _filterNearbyPlaces();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initCamera();
    });
  }

  /// ✅ SAFE CAMERA INIT (NO permission_handler)
  Future<void> _initCamera() async {
    try {
      final cameras = await availableCameras();

      if (cameras.isEmpty) {
        setState(() => _error = 'No camera available');
        return;
      }

      final backCamera = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );

      _controller = CameraController(
        backCamera,
        ResolutionPreset.low, // 🔥 REQUIRED FOR INFINIX
        enableAudio: false,
      );

      await _controller!.initialize();

      if (!mounted) return;

      setState(() {
        _isReady = true;
      });
    } catch (e) {
      debugPrint('Camera error: $e');
      if (mounted) {
        setState(() => _error = 'Camera failed to open');
      }
    }
  }

  List<Place> _filterNearbyPlaces() {
    return widget.places.where((place) {
      final d = Geolocator.distanceBetween(
        widget.position.latitude,
        widget.position.longitude,
        place.latitude,
        place.longitude,
      );
      return d <= 1000;
    }).toList();
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nearby Places')),
      body: Stack(
        children: [
          Positioned.fill(child: _buildCamera()),

          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            height: 220,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.black.withOpacity(0.7),
                  ],
                ),
              ),
            ),
          ),

          Positioned(
            bottom: 16,
            left: 0,
            right: 0,
            child: SizedBox(
              height: 180,
              child: _nearbyPlaces.isEmpty
                  ? _emptyState()
                  : ListView.builder(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      itemCount: _nearbyPlaces.length,
                      itemBuilder: (_, i) => _placeCard(_nearbyPlaces[i]),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCamera() {
    if (_error != null) {
      return Center(
        child: Text(_error!, style: const TextStyle(color: Colors.red)),
      );
    }

    if (!_isReady || _controller == null) {
      return const Center(child: CircularProgressIndicator());
    }

    return CameraPreview(_controller!);
  }

  Widget _emptyState() {
    return const Center(
      child: Text('No nearby places', style: TextStyle(color: Colors.white)),
    );
  }

  Widget _placeCard(Place place) {
    return SizedBox(
      width: 260,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(place.name,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 6),
              Text(
                place.description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
