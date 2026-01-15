/*import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_ml_kit/google_ml_kit.dart';
import 'package:camera/camera.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart';

class Scantext extends StatefulWidget {
  @override
  _ScantextState createState() => _ScantextState();
}

class _ScantextState extends State<Scantext> {
  late CameraController _cameraController;
  late List<CameraDescription> cameras;
  bool _isCameraInitialized = false;
  String _recognizedText = '';

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    cameras = await availableCameras();
    _cameraController = CameraController(cameras[0], ResolutionPreset.medium);

    await _cameraController.initialize();
    setState(() {
      _isCameraInitialized = true;
    });
  }

  Future<void> _takePictureAndScanText() async {
    try {
      final Directory directory = await getApplicationDocumentsDirectory();
      final String imagePath =
          join(directory.path, '${DateTime.now()}.png');

      await _cameraController.takePicture().then((XFile file) {
        file.saveTo(imagePath);
        _processImage(File(imagePath));
      });
    } catch (e) {
      print("Error capturing image: $e");
    }
  }

  Future<void> _processImage(File image) async {
    final inputImage = InputImage.fromFile(image);
    final textRecognizer = GoogleMlKit.vision.textRecognizer();

    try {
      final RecognizedText recognizedText =
          await textRecognizer.processImage(inputImage);

      setState(() {
        _recognizedText = recognizedText.text;
      });
    } catch (e) {
      print("Error processing image: $e");
    } finally {
      await textRecognizer.close();
    }
  }

  @override
  void dispose() {
    _cameraController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Scan Text with Camera'),
        backgroundColor: Colors.black,
      ),
      body: Column(
        children: [
          _isCameraInitialized
              ? AspectRatio(
                  aspectRatio: _cameraController.value.aspectRatio,
                  child: CameraPreview(_cameraController),
                )
              : Center(child: CircularProgressIndicator()),
          SizedBox(height: 10),
          ElevatedButton(
            onPressed: _takePictureAndScanText,
            child: Text('Capture and Scan Text'),
          ),
          SizedBox(height: 20),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(12),
              child: Text(
                _recognizedText,
                style: TextStyle(fontSize: 16),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
*/