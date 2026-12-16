import 'dart:io';
import 'dart:typed_data';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'liveness_challenge.dart';

class FaceScannerScreen extends StatefulWidget {
  @override
  State<FaceScannerScreen> createState() {
    return _FaceScannerScreenState();
  }
}

class _FaceScannerScreenState extends State<FaceScannerScreen> {
  CameraController? cameraController;
  CameraDescription? frontCamera;
  FaceDetector? faceDetector;

  List<ChallengeType> challenges = [];
  int currentStep = 0;

  bool isProcessingFrame = false;
  bool isCapturing = false;
  String instructionText = 'جاري تشغيل الكاميرا الأمامية...';
  String hintText = 'ضع وجهك داخل الدائرة بإضاءة جيدة';
  Color ringColor = Colors.amber;

  @override
  void initState() {
    super.initState();
    challenges = LivenessChallengeHelper.generateRandomChallenges();
    faceDetector = FaceDetector(
      options: FaceDetectorOptions(
        enableClassification: true,
        performanceMode: FaceDetectorMode.fast,
        minFaceSize: 0.25,
      ),
    );
    startCamera();
  }

  Future<void> startCamera() async {
    try {
      List<CameraDescription> cameras = await availableCameras();
      if (cameras.isEmpty) {
        setState(() {
          instructionText = 'لم يتم العثور على كاميرا في هذا الجهاز';
          ringColor = Colors.red;
        });
        return;
      }

      frontCamera = cameras.first;
      for (var cam in cameras) {
        if (cam.lensDirection == CameraLensDirection.front) {
          frontCamera = cam;
          break;
        }
      }

      cameraController = CameraController(
        frontCamera!,
        ResolutionPreset.medium,
        enableAudio: false,
        imageFormatGroup: Platform.isAndroid
            ? ImageFormatGroup.nv21
            : ImageFormatGroup.bgra8888,
      );

      await cameraController!.initialize();
      if (!mounted) return;

      setState(() {
        instructionText = LivenessChallengeHelper.getInstruction(
          challenges[currentStep],
        );
      });

      await cameraController!.startImageStream(processCameraImage);
    } catch (e) {
      setState(() {
        instructionText = 'تعذّر فتح الكاميرا: $e';
        ringColor = Colors.red;
      });
    }
  }

  InputImage? convertCameraImage(CameraImage image) {
    if (frontCamera == null) return null;

    InputImageRotation? rotation = InputImageRotationValue.fromRawValue(
      frontCamera!.sensorOrientation,
    );
    if (rotation == null) return null;

    InputImageFormat? format = InputImageFormatValue.fromRawValue(
      image.format.raw,
    );
    if (format == null) return null;

    if (image.planes.isEmpty) return null;

    return InputImage.fromBytes(
      bytes: image.planes.first.bytes,
      metadata: InputImageMetadata(
        size: Size(image.width.toDouble(), image.height.toDouble()),
        rotation: rotation,
        format: format,
        bytesPerRow: image.planes.first.bytesPerRow,
      ),
    );
  }

  Future<void> processCameraImage(CameraImage image) async {
    if (isProcessingFrame || isCapturing || faceDetector == null) {
      return;
    }
    isProcessingFrame = true;

    try {
      InputImage? inputImage = convertCameraImage(image);
      if (inputImage == null) {
        isProcessingFrame = false;
        return;
      }

      List<Face> faces = await faceDetector!.processImage(inputImage);

      if (!mounted) {
        isProcessingFrame = false;
        return;
      }

      if (faces.isEmpty) {
        setState(() {
          hintText = 'لا يوجد وجه واضح — ضع وجهك داخل الدائرة';
          ringColor = Colors.redAccent;
        });
      } else if (faces.length > 1) {
        setState(() {
          hintText = 'يوجد أكثر من وجه! يجب أن يكون وجهك فقط أمام الكاميرا';
          ringColor = Colors.redAccent;
        });
      } else {
        Face face = faces.first;
        ChallengeType currentChallenge = challenges[currentStep];

        setState(() {
          hintText = 'الخطوة ${currentStep + 1} من ${challenges.length}';
          ringColor = Colors.amber;
        });

        if (LivenessChallengeHelper.isChallengePassed(currentChallenge, face)) {
          if (currentStep < challenges.length - 1) {
            setState(() {
              currentStep = currentStep + 1;
              ringColor = Colors.greenAccent;
              instructionText = LivenessChallengeHelper.getInstruction(
                challenges[currentStep],
              );
            });
            await Future.delayed(Duration(milliseconds: 700));
          } else {
            // نجح الطالب بكل التحديات العشوائية! نلتقط الصورة تلقائياً
            await captureAndReturn();
          }
        }
      }
    } catch (e) {
      // تجاهل أي إطار غير صالح
    }

    isProcessingFrame = false;
  }

  Future<void> captureAndReturn() async {
    if (isCapturing || cameraController == null) return;
    isCapturing = true;

    try {
      setState(() {
        ringColor = Colors.greenAccent;
        instructionText = 'تم التحقق من الحيوية! جاري التقاط الصورة...';
      });

      await cameraController!.stopImageStream();
      XFile file = await cameraController!.takePicture();
      Uint8List bytes = await file.readAsBytes();

      if (mounted) {
        Navigator.pop(context, bytes);
      }
    } catch (e) {
      isCapturing = false;
      if (mounted) {
        setState(() {
          instructionText = 'فشل الالتقاط، حاول مرة أخرى';
          ringColor = Colors.red;
        });
      }
    }
  }

  @override
  void dispose() {
    cameraController?.dispose();
    faceDetector?.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    bool isCameraReady =
        cameraController != null && cameraController!.value.isInitialized;

    return Scaffold(
      backgroundColor: Color.fromARGB(255, 20, 35, 80),
      appBar: AppBar(
        foregroundColor: Colors.white,
        title: Text(
          'فحص حيوية الوجه',
          style: TextStyle(color: Colors.white),
        ),
        centerTitle: true,
        backgroundColor: Color.fromARGB(255, 15, 25, 60),
      ),
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // بطاقة التحدي الحالي
              Card(
                color: Colors.white,
                margin: EdgeInsets.fromLTRB(24, 0, 24, 18),
                child: Padding(
                  padding: EdgeInsets.all(14),
                  child: Column(
                    children: [
                      Text(
                        instructionText,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Color.fromARGB(255, 20, 35, 80),
                        ),
                      ),
                      SizedBox(height: 6),
                      Text(
                        hintText,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.blueGrey,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // دائرة الكاميرا الحية
              Container(
                width: 280,
                height: 280,
                padding: EdgeInsets.all(6),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: ringColor, width: 6),
                ),
                child: ClipOval(
                  child: isCameraReady
                      ? FittedBox(
                          fit: BoxFit.cover,
                          child: SizedBox(
                            width: cameraController!.value.previewSize!.height,
                            height: cameraController!.value.previewSize!.width,
                            child: CameraPreview(cameraController!),
                          ),
                        )
                      : Center(
                          child: Icon(
                            Icons.camera_front,
                            size: 80,
                            color: Colors.white54,
                          ),
                        ),
                ),
              ),

              SizedBox(height: 24),

              Text(
                'التقاط تلقائي فور إتمام الحركات العشوائية',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
