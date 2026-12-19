import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:intl/intl.dart';

import '../models/farmer_model.dart';
import '../theme/app_theme.dart';

class GeotagCapture {
  final Uint8List imageBytes;
  final GeotagPhoto photo;

  const GeotagCapture({required this.imageBytes, required this.photo});
}

class GeotagCameraScreen extends StatefulWidget {
  final String pilotName;
  final String locationName;

  const GeotagCameraScreen({
    super.key,
    required this.pilotName,
    required this.locationName,
  });

  @override
  State<GeotagCameraScreen> createState() => _GeotagCameraScreenState();
}

class _GeotagCameraScreenState extends State<GeotagCameraScreen> {
  CameraController? _controller;
  Position? _position;
  bool _isInitializing = true;
  bool _isCapturing = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    setState(() {
      _isInitializing = true;
      _errorMessage = null;
    });

    CameraController? controller;
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        throw StateError('Turn on location services to capture a geotag.');
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        throw StateError('Location permission is required for a geotag.');
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        throw StateError('No camera is available on this device.');
      }
      final camera = cameras.firstWhere(
        (availableCamera) =>
            availableCamera.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );

      controller = CameraController(
        camera,
        ResolutionPreset.high,
        enableAudio: false,
      );
      await controller.initialize();

      if (!mounted) {
        await controller.dispose();
        return;
      }
      setState(() {
        _controller = controller;
        _position = position;
        _isInitializing = false;
      });
    } catch (error) {
      await controller?.dispose();
      if (mounted) {
        setState(() {
          _errorMessage = error.toString().replaceFirst('Bad state: ', '');
          _isInitializing = false;
        });
      }
    }
  }

  Future<void> _capturePhoto() async {
    final controller = _controller;
    final position = _position;
    if (controller == null || position == null || _isCapturing) return;

    setState(() => _isCapturing = true);
    try {
      final photoFile = await controller.takePicture();
      final capturedAt = DateTime.now();
      final timestamp = DateFormat('yyyy-MM-dd HH:mm:ss').format(capturedAt);
      final filename =
          'GEO_TAG_${DateFormat('yyyyMMdd_HHmmss').format(capturedAt)}.png';
      final photo = GeotagPhoto(
        filename: filename,
        timestamp: timestamp,
        latitude: position.latitude,
        longitude: position.longitude,
        locationName: widget.locationName,
      );
      final imageBytes = await _addOverlay(await photoFile.readAsBytes(), [
        'Pilot: ${widget.pilotName}',
        'Date / Time: $timestamp',
        'Location: ${widget.locationName}',
        'Latitude: ${position.latitude.toStringAsFixed(6)}',
        'Longitude: ${position.longitude.toStringAsFixed(6)}',
      ]);

      if (mounted) {
        Navigator.of(context)
            .pop(GeotagCapture(imageBytes: imageBytes, photo: photo));
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Could not capture photo: $error';
          _isCapturing = false;
        });
      }
    }
  }

  Future<Uint8List> _addOverlay(
    Uint8List sourceBytes,
    List<String> lines,
  ) async {
    final codec = await ui.instantiateImageCodec(sourceBytes);
    final frame = await codec.getNextFrame();
    final image = frame.image;
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    canvas.drawImage(image, Offset.zero, Paint());

    final fontSize = math.max(18.0, math.min(34.0, image.width * 0.025));
    final padding = fontSize * 0.55;
    final lineHeight = fontSize * 1.4;
    final panelWidth = image.width * 0.94;
    final panelHeight = lineHeight * lines.length + padding * 2;
    final panelRect = Rect.fromLTWH(
      image.width * 0.03,
      image.height - panelHeight - image.height * 0.03,
      panelWidth,
      panelHeight,
    );

    canvas.drawRRect(
      RRect.fromRectAndRadius(panelRect, Radius.circular(fontSize * 0.4)),
      Paint()..color = const Color.fromARGB(190, 0, 0, 0),
    );
    for (var index = 0; index < lines.length; index++) {
      final text = TextPainter(
        text: TextSpan(
          text: lines[index],
          style: TextStyle(
            color: Colors.white,
            fontSize: fontSize,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: ui.TextDirection.ltr,
        maxLines: 1,
        ellipsis: '...',
      )..layout(maxWidth: panelWidth - padding * 2);
      text.paint(
        canvas,
        Offset(
          panelRect.left + padding,
          panelRect.top + padding + lineHeight * index,
        ),
      );
    }

    final composedImage = await recorder.endRecording().toImage(
      image.width,
      image.height,
    );
    final byteData = await composedImage.toByteData(
      format: ui.ImageByteFormat.png,
    );
    codec.dispose();
    image.dispose();
    composedImage.dispose();
    if (byteData == null) {
      throw StateError('Could not encode the geotagged image.');
    }
    return byteData.buffer.asUint8List(
      byteData.offsetInBytes,
      byteData.lengthInBytes,
    );
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    final position = _position;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: const Text('Arrival Geotag Photo'),
      ),
      body: _isInitializing
          ? const Center(
              child: CircularProgressIndicator(color: AppTheme.primaryGreen),
            )
          : _errorMessage != null
          ? _buildErrorView()
          : Stack(
              fit: StackFit.expand,
              children: [
                if (controller != null) CameraPreview(controller),
                if (position != null)
                  Positioned(
                    left: 16,
                    right: 16,
                    bottom: 24,
                    child: _buildMetadataOverlay(position),
                  ),
                Positioned(
                  left: 24,
                  right: 24,
                  bottom: 200,
                  child: Center(
                    child: ElevatedButton.icon(
                      onPressed: _isCapturing ? null : _capturePhoto,
                      icon: _isCapturing
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.camera_alt),
                      label: Text(
                        _isCapturing ? 'Saving photo...' : 'Capture & Continue',
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryGreen,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 14,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildErrorView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.location_off, color: Colors.white, size: 44),
            const SizedBox(height: 12),
            Text(
              _errorMessage!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _initializeCamera,
              child: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetadataOverlay(Position position) {
    final timestamp = DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now());
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color.fromARGB(185, 0, 0, 0),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: DefaultTextStyle(
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Pilot: ${widget.pilotName}'),
              Text('Date / Time: $timestamp'),
              Text('Location: ${widget.locationName}'),
              Text('GPS: ${position.latitude}, ${position.longitude}'),
            ],
          ),
        ),
      ),
    );
  }
}
