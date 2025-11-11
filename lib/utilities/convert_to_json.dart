import 'dart:ui';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

Map<String, dynamic> recognisedTextToJson(RecognizedText recognizedText) {
  return {
    'text': recognizedText.text,
    'blocks': recognizedText.blocks.map((block) {
      return {
        'text': block.text,
        'boundingBox': rectToMap(block.boundingBox),
        'cornerPoints': block.cornerPoints
            .map((b) => {'x': b.x, 'y': b.y})
            .toList(),
        'lines': block.lines.map((line) {
          return {
            'text': line.text,
            'boundingBox': rectToMap(line.boundingBox),
            'cornerPoints': line.cornerPoints
                .map((l) => {'x': l.x, 'y': l.y})
                .toList(),
            'elements': line.elements.map((element) {
              return {
                'text': element.text,
                'boundingBox': rectToMap(element.boundingBox),
                'cornerPoints': element.cornerPoints
                    .map((e) => {'x': e.x, 'y': e.y})
                    .toList(),
              };
            }).toList(),
          };
        }).toList(),
      };
    }).toList(),
  };
}

Map<String, dynamic> rectToMap(Rect rect) {
  return {
    'left': rect.left,
    'top': rect.top,
    'right': rect.right,
    'bottom': rect.bottom,
  };
}
