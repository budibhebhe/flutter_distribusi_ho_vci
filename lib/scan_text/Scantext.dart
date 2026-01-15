/*import 'package:flutter/material.dart';
import 'package:google_ml_kit/google_ml_kit.dart';
import 'package:camera/camera.dart';

class Scantext extends StatefulWidget {
  @override
  _ScanTextState createState() => _ScanTextState();
}

class _ScanTextState extends State<Scantext> {
  CameraController? _cameraController;
  bool _isCameraInitialized = false;
  final TextRecognizer _textRecognizer = GoogleMlKit.vision.textRecognizer();
  String extractedText = '';
  Offset? _focusPoint;
bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    final cameras = await availableCameras();
    final camera = cameras.first;
    _cameraController = CameraController(camera, ResolutionPreset.high);

    try {
      await _cameraController!.initialize();
      setState(() {
        _isCameraInitialized = true;
      });
    } catch (e) {
      print('Error initializing camera: $e');
    }
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    _textRecognizer.close();
    super.dispose();
  }

  Future<void> _scanTextFromCamera() async {
  if (!_isCameraInitialized || _isProcessing) return;

  setState(() {
    _isProcessing = true;
  });

  try {
    final image = await _cameraController!.takePicture();
    final inputImage = InputImage.fromFilePath(image.path);
    final recognizedText = await _textRecognizer.processImage(inputImage);

    final text = recognizedText.text;

    // Cari kata setelah 'faktur: '
    final pattern = RegExp(r'(?<=faktur:)(.*)', caseSensitive: false);
    final match = pattern.firstMatch(text);

    if (match != null) {
      setState(() {
        extractedText = match.group(0)?.trim() ?? 'Tidak ditemukan';
      });
    } else {
      setState(() {
        extractedText = 'Teks setelah "faktur:" tidak ditemukan';
      });
    }
  } catch (e) {
    print('Error while processing image: $e');
  } finally {
    setState(() {
      _isProcessing = false;
    });
  }
}


  void _setFocusPoint(TapDownDetails details) {
    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      return;
    }

    final RenderBox renderBox = context.findRenderObject() as RenderBox;
    final size = renderBox.size;
    final dx = details.localPosition.dx / size.width;
    final dy = details.localPosition.dy / size.height;

    _cameraController!.setFocusPoint(Offset(dx, dy));
    setState(() {
      _focusPoint = details.localPosition;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Scan Teks Faktur', style: TextStyle(color: Color(0xFFf0D27f))),
      backgroundColor: Color(0xFF333333),
      iconTheme: IconThemeData(color: Color(0xFFf0D27f)),
       
      ),
      body: Column(
        children: [
          // Kamera setengah layar
          if (_isCameraInitialized)
            GestureDetector(
              onTapDown: (details) {
                _setFocusPoint(details);
              },
              child: Container(
                height: MediaQuery.of(context).size.height * 0.5,
                child: Stack(
                  children: [
                    CameraPreview(_cameraController!),
                    if (_focusPoint != null)
                      Positioned(
                        left: _focusPoint!.dx - 20,
                        top: _focusPoint!.dy - 20,
                        child: Icon(
                          Icons.line_axis,
                          size: 40,
                          color: Colors.white.withOpacity(0.8),
                        ),
                      ),
                  ],
                ),
              ),
            )
          else
            Container(
              height: MediaQuery.of(context).size.height * 0.5,
              child: Center(child: CircularProgressIndicator()),
            ),

          // Konten lainnya
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(16.0),
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Teks hasil scan
                  Text(
                    'Teks yang ditemukan:',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  Expanded(
                    child: Center(
                      child: Text(
                        extractedText,
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 16, color: Colors.black87),
                      ),
                    ),
                  ),

                  // Tombol Scan
               ElevatedButton(
  style: ElevatedButton.styleFrom(
    backgroundColor: _isProcessing ? Colors.grey : Colors.teal, // Warna abu-abu jika tombol nonaktif
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(10),
    ),
  ),
  onPressed: _isProcessing ? null : _scanTextFromCamera,
  child: Padding(
    padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
    child: Text(
      'Ambil Gambar dan Scan Teks',
      style: TextStyle(fontSize: 16,color:Colors.white ),
    ),
  ),
),

                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
*/