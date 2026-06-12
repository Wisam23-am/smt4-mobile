import 'dart:io';
import 'dart:developer' as developer;
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';

import 'package:flutter_dotenv/flutter_dotenv.dart';

class AiService {
  static String get _apiKey => dotenv.env['GEMINI_API_KEY'] ?? '';

  static Future<String?> extractTextFromPdf(String filePath) async {
    try {
      final File file = File(filePath);
      final List<int> bytes = await file.readAsBytes();
      final PdfDocument document = PdfDocument(inputBytes: bytes);

      PdfTextExtractor extractor = PdfTextExtractor(document);
      String text = extractor.extractText();

      document.dispose();
      return text;
    } catch (e) {
      developer.log("Error extracting PDF: $e");
      return null;
    }
  }

  static Future<Map<String, String>?> generateNoteFromText(
    String pdfText,
    String instructions,
  ) async {
    if (_apiKey == 'Paste-Your-Gemini-API-Key-Here' || _apiKey.isEmpty) {
      throw Exception('API Key is missing. Please add it to ai_service.dart');
    }

    try {
      final model = GenerativeModel(model: 'gemini-2.5-flash', apiKey: _apiKey);

      final prompt =
          """
Anda adalah asisten cerdas pembuat catatan. 
Diberikan teks dokumen berikut dan instruksi tambahan dari pengguna, hasilkan sebuah catatan yang memiliki Judul dan Deskripsi.
Format jawaban Anda **WAJIB** persis seperti ini tanpa tambahan lain:

TITLE: [Judul Singkat Catatan di sini]
BODY:
[Isi catatan di sini, gunakan bullet points jika cocok]

Instruksi tambahan pengguna: $instructions

Teks Dokumen:
$pdfText
""";

      final response = await model.generateContent([Content.text(prompt)]);

      if (response.text != null) {
        final rawText = response.text?.trim() ?? '';
        developer.log("Raw AI Response: $rawText");

        // Parse TITLE and BODY
        final titleMatch = RegExp(r'TITLE:\s*(.*)').firstMatch(rawText);
        final title = titleMatch?.group(1) ?? 'Catatan AI Tanpa Judul';

        final bodySplit = rawText.split('BODY:');
        final body = bodySplit.length > 1 ? bodySplit[1].trim() : rawText;

        return {'title': title, 'description': body};
      }
      return null;
    } catch (e) {
      developer.log("Error generating AI content: $e");
      rethrow;
    }
  }
}
