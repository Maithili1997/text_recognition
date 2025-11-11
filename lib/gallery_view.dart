import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';

class GalleryView extends StatefulWidget {
  final Function()? onDetectorViewModeChanged;
  final Function(InputImage inputImage) onImage;
  const GalleryView({
    super.key,
    required this.onDetectorViewModeChanged,
    required this.onImage,
  });

  @override
  State<GalleryView> createState() => _GalleryViewState();
}

class _GalleryViewState extends State<GalleryView> {
  File? _selectedImage;
  final ImagePicker _picker = ImagePicker();

  Future<void> _pickImage() async {
    final pickedFile = await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile == null) return;

    final imageFile = File(pickedFile.path);

    final inputImage = InputImage.fromFile(imageFile);

    widget.onImage(inputImage);

    setState(() {
      _selectedImage = imageFile;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          _selectedImage == null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text("No image selected"),
                      const SizedBox(height: 20),
                      ElevatedButton.icon(
                        onPressed: _pickImage,
                        icon: const Icon(Icons.photo_library),
                        label: const Text("Pick from Gallery"),
                      ),
                    ],
                  ),
                )
              : Center(
                  child: Column(
                    children: [
                      Expanded(child: Image.file(_selectedImage!)),
                      Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: ElevatedButton.icon(
                          onPressed: _pickImage,
                          icon: const Icon(Icons.photo_library),
                          label: const Text("Pick Another Image"),
                        ),
                      ),
                    ],
                  ),
                ),
          detectionViewModeToggle(),
        ],
      ),
    );
  }

  Widget detectionViewModeToggle() => Positioned(
    bottom: 8,
    left: 8,
    child: SizedBox(
      height: 50.0,
      width: 50.0,
      child: FloatingActionButton(
        heroTag: Object(),
        onPressed: widget.onDetectorViewModeChanged,
        backgroundColor: Colors.black,
        child: Icon(Icons.camera_alt_outlined, size: 25, color: Colors.white),
      ),
    ),
  );
}
