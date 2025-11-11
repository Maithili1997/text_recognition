import 'dart:convert';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:text_recognition/convert_to_json.dart';
import 'package:text_recognition/detector_view.dart';

class TextRecognizerView extends StatefulWidget {
  const TextRecognizerView({super.key});

  @override
  State<TextRecognizerView> createState() => _TextRecognizerViewState();
}

class _TextRecognizerViewState extends State<TextRecognizerView> {
  var cameraLensDirection = CameraLensDirection.back;
  final bool canProcess = true;
  bool isBusy = false;
  String? text;
  var textRecognizer = TextRecognizer();

  @override
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Text Recognition'),
        centerTitle: true,
        backgroundColor: Colors.blueAccent,
      ),
      body: Column(
        children: [
          Expanded(
            flex: 3,
            child: Container(
              color: Colors.black,
              child: DetectorView(
                onImage: processImage,
                initialCameraLensDirection: cameraLensDirection,
                onCameraLensDirectionChanged: (value) =>
                    cameraLensDirection = value,
              ),
            ),
          ),

          Expanded(
            flex: 2,
            child: Container(
              width: double.infinity,
              color: Colors.grey.shade100,
              padding: const EdgeInsets.all(12.0),
              child: SingleChildScrollView(child: Text(text.toString())),
            ),
          ),
        ],
      ),
    );
  }


  Future<void> processImage(InputImage inputImage) async {
    if (!canProcess) return; // flag to enable/disable text recognition
    if (isBusy) return; // to prevent processing multiple frame at once
    isBusy = true; // block other frames until current one finishes.

    final recognizedText = await textRecognizer.processImage(
      inputImage,
    ); // sends the image to ML Kit text recognition model

    final jsonResult = recognisedTextToJson(recognizedText);

    final jsonString = jsonEncode(jsonResult);

    final value = jsonDecode(jsonString);

    final String extractedText = value['text'] ?? '';

    debugPrint('Recognized JSON:\n$extractedText');

    setState(() {
      text = extractedText;
    });

    isBusy = false;

    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    textRecognizer.close();
    super.dispose();
  }
}
