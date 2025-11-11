import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'process_image_controller.dart';

class ImagePickerController extends ChangeNotifier {
  File? selectedImage;
  final ImagePicker picker = ImagePicker();
  InputImage? inputImage;

  Future<void> pickImage(BuildContext context) async {
    final processImageController = context.read<ProcessImageController>();

    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile == null) return;

    selectedImage = File(pickedFile.path);

    inputImage = InputImage.fromFile(selectedImage!);

    debugPrint("Picked Image Path: ${pickedFile.path}");

    await processImageController.processImage(inputImage!);

    notifyListeners();
  }
}
