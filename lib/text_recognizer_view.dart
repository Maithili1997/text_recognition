import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:text_recognition/controller/process_image_controller.dart';
import 'package:text_recognition/detector_view.dart';

class TextRecognizerView extends StatefulWidget {
  const TextRecognizerView({super.key});

  @override
  State<TextRecognizerView> createState() => _TextRecognizerViewState();
}

class _TextRecognizerViewState extends State<TextRecognizerView> {
  @override
  Widget build(BuildContext context) {
    final imageController = context.watch<ProcessImageController>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Text Recognition'),
        centerTitle: true,
        backgroundColor: Colors.blueAccent,
      ),
      body: Column(
        children: [
          Expanded(
            flex: 2,
            child: Container(color: Colors.black, child: DetectorView()),
          ),

          Expanded(
            flex: 3,
            child: Container(
              width: double.infinity,
              color: Colors.grey.shade100,
              padding: const EdgeInsets.all(12.0),
              child: SingleChildScrollView(
                child: Text(imageController.text.toString()),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    final imageController = context.read<ProcessImageController>();
    imageController.textRecognizer.close();
    super.dispose();
  }
}
