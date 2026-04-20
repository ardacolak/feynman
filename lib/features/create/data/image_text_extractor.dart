import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

abstract class ImageTextExtractor {
  Future<String> extractText(String filePath);
}

class MlKitImageTextExtractor implements ImageTextExtractor {
  const MlKitImageTextExtractor();

  @override
  Future<String> extractText(String filePath) async {
    final inputImage = InputImage.fromFilePath(filePath);
    final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
    try {
      final recognizedText = await recognizer.processImage(inputImage);
      return recognizedText.text.trim();
    } finally {
      await recognizer.close();
    }
  }
}
