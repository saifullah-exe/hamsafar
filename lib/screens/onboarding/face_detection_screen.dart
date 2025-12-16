import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:hamsafar/screens/onboarding/review_screen.dart';
import '../../theme/colors.dart'; // Ensure this points to your colors file

class FaceDetectionScreen extends StatefulWidget {
  const FaceDetectionScreen({super.key});

  @override
  State<FaceDetectionScreen> createState() => _FaceDetectionScreenState();
}

class _FaceDetectionScreenState extends State<FaceDetectionScreen> {
  final FaceDetector faceDetector = FaceDetector(
    options: FaceDetectorOptions(
      enableContours: true,
      enableClassification: true,
      minFaceSize: 0.3,
      performanceMode: FaceDetectorMode.fast,
    ),
  );

  late CameraController cameraController;
  bool isCameraInitialized = false;
  bool isDetecting = false;

  // Actions
  List<String> challengeAction = ['smile', 'blink', 'lookRight', 'lookLeft'];
  int currentActionIndex = 0;
  bool waitingForNeutral = true;
  bool _isCompleted = false;

  // Debug/Detection State
  double? smileProbability;
  double? leftEyeOpenProbability;
  double? rightEyeOpenProbability;
  double? headEulerAngleY;

  @override
  void initState() {
    super.initState();
    challengeAction.shuffle(); // Randomize order
    initializeCamera();
  }

  Future<void> initializeCamera() async {
    final cameras = await availableCameras();
    final frontCamera = cameras.firstWhere(
      (camera) => camera.lensDirection == CameraLensDirection.front,
      orElse: () => cameras.first,
    );

    cameraController = CameraController(
      frontCamera,
      ResolutionPreset.high,
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.yuv420,
    );

    await cameraController.initialize();

    if (mounted) {
      setState(() {
        isCameraInitialized = true;
      });
      startFaceDetecting();
    }
  }

  void startFaceDetecting() {
    cameraController.startImageStream((CameraImage image) {
      if (_isCompleted || isDetecting) return;

      isDetecting = true;
      detectFaces(image).then((_) {
        if (mounted) isDetecting = false;
      });
    });
  }

  Future<void> detectFaces(CameraImage image) async {
    try {
      final WriteBuffer allBytes = WriteBuffer();
      for (Plane plane in image.planes) {
        allBytes.putUint8List(plane.bytes);
      }
      final bytes = allBytes.done().buffer.asUint8List();

      final inputImage = InputImage.fromBytes(
        bytes: bytes,
        metadata: InputImageMetadata(
          size: Size(image.width.toDouble(), image.height.toDouble()),
          rotation:
              InputImageRotation.rotation270deg, // Adjust for portrait mode
          format: InputImageFormat.nv21,
          bytesPerRow: image.planes[0].bytesPerRow,
        ),
      );

      final faces = await faceDetector.processImage(inputImage);

      if (!mounted || faces.isEmpty) return;

      final face = faces.first;
      setState(() {
        smileProbability = face.smilingProbability;
        leftEyeOpenProbability = face.leftEyeOpenProbability;
        rightEyeOpenProbability = face.rightEyeOpenProbability;
        headEulerAngleY = face.headEulerAngleY;
      });

      checkPoses(face);
    } catch (e) {
      print("Face detection error: $e");
    }
  }

  void checkPoses(Face face) {
    if (_isCompleted) return;

    // 1. Reset to Neutral logic
    if (waitingForNeutral) {
      if (isNeutralPosition(face)) {
        setState(() => waitingForNeutral = false);
      }
      return;
    }

    // 2. Check specific action
    String currentAction = challengeAction[currentActionIndex];
    bool actionCompleted = false;

    switch (currentAction) {
      case 'smile':
        actionCompleted = (face.smilingProbability ?? 0) > 0.6;
        break;
      case 'blink':
        // Both eyes closed (or one wink)
        actionCompleted =
            (face.leftEyeOpenProbability ?? 1) < 0.1 &&
            (face.rightEyeOpenProbability ?? 1) < 0.1;
        break;
      case 'lookRight':
        // Head turned right (Negative Y rotation)
        actionCompleted = (face.headEulerAngleY ?? 0) < -20;
        break;
      case 'lookLeft':
        // Head turned left (Positive Y rotation)
        actionCompleted = (face.headEulerAngleY ?? 0) > 20;
        break;
    }

    if (actionCompleted) {
      if (currentActionIndex < challengeAction.length - 1) {
        // Move to next step
        setState(() {
          currentActionIndex++;
          waitingForNeutral = true;
        });
      } else {
        // ALL STEPS DONE
        setState(() {
          _isCompleted = true; // Flag to stop processing
        });
        _finishVerification();
      }
    }
  }

  bool isNeutralPosition(Face face) {
    // Neutral means not smiling, eyes open, looking straight
    return ((face.smilingProbability ?? 0) < 0.1) &&
        ((face.leftEyeOpenProbability ?? 0) > 0.8) &&
        ((face.rightEyeOpenProbability ?? 0) > 0.8) &&
        ((face.headEulerAngleY ?? 0).abs() < 10);
  }

  Future<void> _finishVerification() async {
    // Wait a brief moment to show the success UI
    await Future.delayed(const Duration(milliseconds: 500));
    if (mounted) {
      await cameraController.stopImageStream();
      Navigator.push(
        // ignore: use_build_context_synchronously
        context,
        MaterialPageRoute(builder: (context) => const ReviewScreen()),
      ); // Return success
    }
  }

  @override
  void dispose() {
    if (isCameraInitialized) {
      cameraController.dispose();
    }
    faceDetector.close();
    super.dispose();
  }

  // Helper for UI text
  String _getPromptText(String action) {
    switch (action) {
      case 'smile':
        return "Smile! 😁";
      case 'blink':
        return "Blink your eyes 😉";
      case 'lookRight':
        return "Turn head Right ➡";
      case 'lookLeft':
        return "Turn head Left ⬅";
      default:
        return action;
    }
  }

  @override
  Widget build(BuildContext context) {
    // Handle Camera Aspect Ratio for Full Screen
    if (!isCameraInitialized) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: CircularProgressIndicator(color: AppColors.kPrimaryPink),
        ),
      );
    }

    final size = MediaQuery.of(context).size;
    final deviceRatio = size.width / size.height;
    // Calculate scale to fill screen
    final scale = 1 / (cameraController.value.aspectRatio * deviceRatio);

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // 1. Full Screen Camera
          Transform.scale(
            scale: scale,
            alignment: Alignment.topCenter,
            child: CameraPreview(cameraController),
          ),

          // 2. Dark Overlay with Face Cutout
          CustomPaint(size: Size.infinite, painter: FaceOverlayPainter()),

          // 3. Instructions UI
          Positioned(
            top: 60,
            left: 20,
            right: 20,
            child: Column(
              children: [
                // Progress Bar
                LinearProgressIndicator(
                  value: _isCompleted
                      ? 1.0
                      : (currentActionIndex / challengeAction.length),
                  backgroundColor: Colors.white24,
                  color: AppColors.kPrimaryPink,
                  minHeight: 6,
                  borderRadius: BorderRadius.circular(10),
                ),
                const SizedBox(height: 20),

                // Prompt Card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.6), // Semi-transparent
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: _isCompleted
                          ? Colors.green
                          : (waitingForNeutral
                                ? Colors.white30
                                : AppColors.kPrimaryPink),
                      width: 2,
                    ),
                  ),
                  child: Column(
                    children: [
                      if (_isCompleted) ...[
                        const Icon(
                          Icons.check_circle,
                          color: Colors.green,
                          size: 48,
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          "Verified!",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ] else if (waitingForNeutral) ...[
                        const Text("😐", style: TextStyle(fontSize: 40)),
                        const SizedBox(height: 10),
                        const Text(
                          "Look straight at the camera",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ] else ...[
                        Text(
                          _getPromptText(challengeAction[currentActionIndex]),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),

          // 4. Back Button
          Positioned(
            top: 50,
            left: 10,
            child: IconButton(
              icon: const Icon(Icons.close, color: Colors.white, size: 30),
              onPressed: () => Navigator.pop(context),
            ),
          ),
        ],
      ),
    );
  }
}

// --- Face Overlay Painter (The Cutout) ---
class FaceOverlayPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.black54; // Darken outside

    // Create a path for the whole screen
    final path = Path()..addRect(Rect.fromLTWH(0, 0, size.width, size.height));

    // Create the oval cutout
    final ovalPath = Path()
      ..addOval(
        Rect.fromCenter(
          center: Offset(size.width / 2, size.height / 2),
          width: size.width * 0.75,
          height: size.height * 0.5,
        ),
      );

    // Subtract the oval from the whole screen
    final overlayPath = Path.combine(PathOperation.difference, path, ovalPath);

    canvas.drawPath(overlayPath, paint);

    // Draw a border around the oval
    final borderPaint = Paint()
      ..color = Colors.white30
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width / 2, size.height / 2),
        width: size.width * 0.75,
        height: size.height * 0.5,
      ),
      borderPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
