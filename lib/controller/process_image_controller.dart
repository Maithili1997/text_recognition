import 'dart:convert';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import '../utilities/convert_to_json.dart';

class ProcessImageController extends ChangeNotifier {
  var cameraLensDirection = CameraLensDirection.back;
  bool isBusy = false;
  String text = '';
  final textRecognizer = TextRecognizer();

  Future<void> processImage(InputImage inputImage) async {
    if (isBusy) return;
    isBusy = true;
    notifyListeners();

    debugPrint("Processing image: ${inputImage.filePath}");

    try {
      final recognizedText = await textRecognizer.processImage(inputImage);

      debugPrint("Recognized Text: ${recognizedText.text}");

      final jsonResult = recognisedTextToJson(recognizedText);
      final jsonString = jsonEncode(jsonResult);
      final value = jsonDecode(jsonString);

      final String extractedText = value['text'] ?? '';

      text = extractedText;

      debugPrint('Extracted Text: $text');
    } catch (e) {
      debugPrint('Error recognizing text: $e');
      text = 'Failed to recognize text';
    }

    isBusy = false;
    notifyListeners();
  }

  @override
  void dispose() {
    textRecognizer.close();
    super.dispose();
  }
}
