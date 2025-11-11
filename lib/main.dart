import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:text_recognition/controller/detector_controller.dart';
import 'package:text_recognition/controller/image_picker_controller.dart';
import 'package:text_recognition/controller/live_camera_controller.dart';
import 'package:text_recognition/controller/process_image_controller.dart';
import 'package:text_recognition/text_recognizer_view.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => DetectorController()),
        ChangeNotifierProvider(create: (_) => ImagePickerController()),
        ChangeNotifierProvider(create: (_) => ProcessImageController()),
        ChangeNotifierProvider(
          create: (context) =>
              LiveCameraController(context.read<ProcessImageController>()),
        ),
      ],
      child: MaterialApp(
        title: 'Flutter Demo',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        ),
        home: TextRecognizerView(),
      ),
    );
  }
}
