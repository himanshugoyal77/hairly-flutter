import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:google_generative_ai/google_generative_ai.dart';

class FaceScanScreen extends StatefulWidget {
  const FaceScanScreen({super.key});

  @override
  State<FaceScanScreen> createState() => _FaceScanScreenState();
}

class _FaceScanScreenState extends State<FaceScanScreen> {
  bool _showCameraPermissionModal = true;
  File? _capturedImage;
  CameraController? _cameraController;
  List<CameraDescription>? _cameras;
  bool _isCameraInitialized = false;
  bool _isProcessing = false;
  int _selectedCameraIndex = 1;
  String? _geminiResponse;
  bool _isAnalyzing = false;

  // Replace with your Gemini API key
  static const String _geminiApiKey = 'AIzaSyDVrqKAKYxiS-MUuCOOM_Xo56p4PlN-_RA';

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    try {
      _cameras = await availableCameras();
      if (_cameras != null && _cameras!.isNotEmpty) {
        _selectedCameraIndex = _cameras!.indexWhere(
          (camera) => camera.lensDirection == CameraLensDirection.front,
        );
        if (_selectedCameraIndex == -1) {
          _selectedCameraIndex = 0;
        }
        await _setupCamera(_selectedCameraIndex);
      }
    } catch (e) {
      debugPrint('Error initializing camera: $e');
    }
  }

  Future<void> _setupCamera(int cameraIndex) async {
    if (_cameras == null || _cameras!.isEmpty) return;

    if (_cameraController != null) {
      await _cameraController!.dispose();
    }

    _cameraController = CameraController(
      _cameras![cameraIndex],
      ResolutionPreset.high,
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.jpeg,
    );

    try {
      await _cameraController!.initialize();
      if (mounted) {
        setState(() {
          _isCameraInitialized = true;
        });
      }
    } catch (e) {
      debugPrint('Error setting up camera: $e');
    }
  }

  Future<void> _flipCamera() async {
    if (_cameras == null || _cameras!.length < 2) return;

    setState(() {
      _isCameraInitialized = false;
    });

    _selectedCameraIndex = (_selectedCameraIndex + 1) % _cameras!.length;
    await _setupCamera(_selectedCameraIndex);
  }

  Future<void> _analyzeImageWithGemini(File imageFile) async {
    setState(() {
      _isAnalyzing = true;
      _geminiResponse = null;
    });

    try {
      // Initialize Gemini model
      final model = GenerativeModel(
        model: 'gemini-2.5-flash',
        apiKey: _geminiApiKey,
        generationConfig: GenerationConfig(
          responseMimeType:
              imageFile.path.endsWith('.png') ? 'image/png' : 'image/jpeg',
        ),
      );

      // Read image bytes
      final imageBytes = await imageFile.readAsBytes();
      // load second image from assets for comparison
      final secondImageBytes = await rootBundle
          .load('assets/mask.webp')
          .then((value) => value.buffer.asUint8List());
      // Create prompt for hairstyle transfer from second image to first image
      const prompt = '''
      Transfer the hairstyle from the second image to the first image.
      ''';

      // Create content with image and text
      final content = [
        Content.multi([
          TextPart(prompt),
          DataPart('image/jpeg', imageBytes),
          DataPart('image/jpeg', secondImageBytes),
        ])
      ];

      // Generate response
      final response = await model.generateContent(content);

      setState(() {
        _geminiResponse = response.text ?? 'No response received';
        _isAnalyzing = false;
      });

      // Show results
      _showAnalysisResults();
    } catch (e) {
      setState(() {
        _isAnalyzing = false;
      });
      _showErrorDialog('Failed to analyze image: $e');
    }
  }

  void _showAnalysisResults() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.8,
        decoration: BoxDecoration(
          color: Theme.of(context).brightness == Brightness.dark
              ? const Color(0xFF221019)
              : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            // Handle bar
            Container(
              margin: const EdgeInsets.only(top: 12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.withOpacity(0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            // Header
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Analysis Results',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),
            // Image preview
            if (_capturedImage != null)
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: const Color(0xFFee2b8c),
                    width: 3,
                  ),
                ),
                child: ClipOval(
                  child: Image.file(
                    _capturedImage!,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            const SizedBox(height: 20),
            // Analysis text
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  _geminiResponse ?? 'No analysis available',
                  style: const TextStyle(
                    fontSize: 16,
                    height: 1.6,
                  ),
                ),
              ),
            ),
            // Action buttons
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        setState(() {
                          _capturedImage = null;
                          _geminiResponse = null;
                        });
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.grey.withOpacity(0.2),
                        foregroundColor:
                            Theme.of(context).brightness == Brightness.dark
                                ? Colors.white
                                : Colors.black,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text('Retake'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        // Navigate to next screen or save results
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFee2b8c),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text('Continue'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _captureImage() async {
    if (_showCameraPermissionModal || _cameraController == null) {
      return;
    }

    if (!_cameraController!.value.isInitialized || _isProcessing) {
      return;
    }

    setState(() {
      _isProcessing = true;
    });

    try {
      final XFile image = await _cameraController!.takePicture();

      setState(() {
        _capturedImage = File(image.path);
        _isProcessing = false;
      });

      // Automatically analyze with Gemini
      await _analyzeImageWithGemini(_capturedImage!);
    } catch (e) {
      setState(() {
        _isProcessing = false;
      });
      _showErrorDialog('Failed to capture image: $e');
    }
  }

  Future<void> _pickFromGallery() async {
    if (_showCameraPermissionModal) {
      return;
    }

    setState(() {
      _isProcessing = true;
    });

    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );

      if (image != null) {
        setState(() {
          _capturedImage = File(image.path);
          _isProcessing = false;
        });

        // Automatically analyze with Gemini
        await _analyzeImageWithGemini(_capturedImage!);
      } else {
        setState(() {
          _isProcessing = false;
        });
      }
    } catch (e) {
      setState(() {
        _isProcessing = false;
      });
      _showErrorDialog('Failed to pick image: $e');
    }
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Error'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _hideCameraPermissionModal() {
    setState(() {
      _showCameraPermissionModal = false;
    });
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Background Camera Preview or Captured Image
          _buildBackgroundView(),

          // Main UI Content
          _buildMainUI(isDark),

          // Camera Permission Modal
          if (_showCameraPermissionModal) _buildCameraPermissionModal(isDark),

          // Processing/Analyzing Indicator
          if (_isProcessing || _isAnalyzing) _buildProcessingIndicator(),
        ],
      ),
    );
  }

  Widget _buildBackgroundView() {
    if (_capturedImage != null) {
      return Positioned.fill(
        child: Image.file(
          _capturedImage!,
          fit: BoxFit.cover,
          opacity: const AlwaysStoppedAnimation(0.5),
        ),
      );
    }

    if (_isCameraInitialized && _cameraController != null) {
      return Positioned.fill(
        child: Opacity(
          opacity: 0.5,
          child: FittedBox(
            fit: BoxFit.cover,
            child: SizedBox(
              width: _cameraController!.value.previewSize?.height ?? 100,
              height: _cameraController!.value.previewSize?.width ?? 100,
              child: CameraPreview(_cameraController!),
            ),
          ),
        ),
      );
    }

    return Positioned.fill(
      child: Container(
        color: Colors.black,
        child: const Center(
          child: CircularProgressIndicator(
            color: Color(0xFFee2b8c),
          ),
        ),
      ),
    );
  }

  Widget _buildProcessingIndicator() {
    return Positioned.fill(
      child: Container(
        color: Colors.black.withOpacity(0.7),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(
                color: Color(0xFFee2b8c),
              ),
              const SizedBox(height: 16),
              Text(
                _isAnalyzing ? 'Analyzing your face...' : 'Processing...',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMainUI(bool isDark) {
    return Column(
      children: [
        _buildAppBar(),
        _buildPageIndicators(),
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildTopText(),
              _buildFaceOvalGuide(),
              _buildCameraControls(),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAppBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 48, 16, 8),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(
              Icons.arrow_back,
              color: Colors.white,
              size: 30,
            ),
            style: IconButton.styleFrom(
              minimumSize: const Size(48, 48),
            ),
          ),
          const Expanded(
            child: Text(
              "Face Scan",
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
                height: 1.2,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(width: 48),
        ],
      ),
    );
  }

  Widget _buildPageIndicators() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 32,
          height: 10,
          decoration: BoxDecoration(
            color: const Color(0xFFee2b8c),
            borderRadius: BorderRadius.circular(6),
          ),
        ),
        const SizedBox(width: 12),
        Container(
          width: 32,
          height: 10,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.2),
            borderRadius: BorderRadius.circular(6),
          ),
        ),
      ],
    );
  }

  Widget _buildTopText() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          Text(
            _capturedImage != null
                ? "Image Captured!"
                : "Position your face in the oval",
            style: const TextStyle(
              color: Colors.white,
              fontSize: 32,
              fontWeight: FontWeight.bold,
              height: 1.2,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            _capturedImage != null
                ? "Analyzing with AI..."
                : "Make sure your face is well-lit and in focus.",
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 16,
              fontWeight: FontWeight.normal,
              height: 1.5,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildFaceOvalGuide() {
    return Container(
      width: 200,
      height: 266,
      decoration: BoxDecoration(
        border: Border.all(
          color: const Color(0xFFee2b8c),
          width: 4,
          style: BorderStyle.solid,
        ),
        borderRadius: BorderRadius.circular(100),
      ),
      child: Container(
        margin: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          border: Border.all(
            color: const Color(0xFFee2b8c),
            width: 2,
            style: BorderStyle.solid,
          ),
          borderRadius: BorderRadius.circular(92),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(88),
          child: _capturedImage != null
              ? Image.file(
                  _capturedImage!,
                  fit: BoxFit.cover,
                )
              : (_isCameraInitialized && _cameraController != null)
                  ? FittedBox(
                      fit: BoxFit.cover,
                      child: SizedBox(
                        width:
                            _cameraController!.value.previewSize?.height ?? 100,
                        height:
                            _cameraController!.value.previewSize?.width ?? 100,
                        child: CameraPreview(_cameraController!),
                      ),
                    )
                  : Container(
                      color: Colors.black26,
                    ),
        ),
      ),
    );
  }

  Widget _buildCameraControls() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
      child: Column(
        children: [
          Text(
            _capturedImage != null ? "Ready!" : "Hold still...",
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildControlButton(
                icon: Icons.photo_library,
                onPressed: _pickFromGallery,
                size: 48,
              ),
              const SizedBox(width: 24),
              _buildMainCameraButton(),
              const SizedBox(width: 24),
              _buildControlButton(
                icon: _capturedImage != null
                    ? Icons.refresh
                    : Icons.flip_camera_android,
                onPressed: _capturedImage != null
                    ? () {
                        setState(() {
                          _capturedImage = null;
                          _geminiResponse = null;
                        });
                      }
                    : _flipCamera,
                size: 48,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required VoidCallback onPressed,
    required double size,
  }) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        shape: BoxShape.circle,
      ),
      child: IconButton(
        onPressed: onPressed,
        icon: Icon(
          icon,
          color: Colors.white,
          size: size * 0.5,
        ),
        style: IconButton.styleFrom(
          padding: EdgeInsets.zero,
        ),
      ),
    );
  }

  Widget _buildMainCameraButton() {
    return Container(
      width: 80,
      height: 80,
      decoration: BoxDecoration(
        color: const Color(0xFFee2b8c),
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFee2b8c).withOpacity(0.3),
            blurRadius: 20,
            spreadRadius: 2,
          ),
        ],
      ),
      child: IconButton(
        onPressed: _captureImage,
        icon: const Icon(
          Icons.camera,
          color: Colors.white,
          size: 40,
        ),
        style: IconButton.styleFrom(
          padding: EdgeInsets.zero,
        ),
      ),
    );
  }

  Widget _buildCameraPermissionModal(bool isDark) {
    return Positioned.fill(
      child: Container(
        color: Colors.black.withOpacity(0.6),
        child: Center(
          child: Container(
            width: 320,
            margin: const EdgeInsets.all(24),
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF221019) : const Color(0xFFf8f6f7),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.3),
                  blurRadius: 20,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: const Color(0xFFee2b8c).withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.photo_camera,
                    color: Color(0xFFee2b8c),
                    size: 36,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  "Enable Your Camera",
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : const Color(0xFF1a202c),
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  "We need camera access to scan your face and find the perfect hairstyle for you. Your privacy is important to us.",
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.normal,
                    color: isDark
                        ? const Color(0xFFcbd5e1)
                        : const Color(0xFF4a5568),
                    height: 1.5,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                Column(
                  children: [
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        onPressed: _hideCameraPermissionModal,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFee2b8c),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          "Allow Access",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: TextButton(
                        onPressed: _hideCameraPermissionModal,
                        style: TextButton.styleFrom(
                          foregroundColor: isDark
                              ? const Color(0xFFe2e8f0)
                              : const Color(0xFF4a5568),
                          backgroundColor: isDark
                              ? Colors.white.withOpacity(0.1)
                              : const Color(0xFFe2e8f0),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          "Not Now",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: isDark
                                ? const Color(0xFFe2e8f0)
                                : const Color(0xFF4a5568),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
