import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:text_recognition/controller/image_picker_controller.dart';
import 'package:text_recognition/utilities/detection_view_mode.dart';

class GalleryView extends StatefulWidget {
  const GalleryView({super.key});

  @override
  State<GalleryView> createState() => _GalleryViewState();
}

class _GalleryViewState extends State<GalleryView> {
  @override
  Widget build(BuildContext context) {
    final imagePickerController = context.watch<ImagePickerController>();

    return Scaffold(
      body: Stack(
        children: [
          imagePickerController.selectedImage == null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text("No image selected"),
                      const SizedBox(height: 20),
                      ElevatedButton.icon(
                        onPressed: () =>
                            imagePickerController.pickImage(context),
                        icon: const Icon(Icons.photo_library),
                        label: const Text("Pick from Gallery"),
                      ),
                    ],
                  ),
                )
              : Center(
                  child: Column(
                    children: [
                      Expanded(
                        child: Image.file(imagePickerController.selectedImage!),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: ElevatedButton.icon(
                          onPressed: () =>
                              imagePickerController.pickImage(context),
                          icon: const Icon(Icons.photo_library),
                          label: const Text("Pick Another Image"),
                        ),
                      ),
                    ],
                  ),
                ),
          DetectionViewModeToggle(
            backgroundColor: Colors.black,
            child: Icon(
              Icons.camera_alt_outlined,
              size: 25,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}
