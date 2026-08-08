import 'dart:convert';

import 'package:pdf/widgets.dart' as pw;

abstract class PdfGeneratorThreadHandler {
  static Future<String> handler(String text) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        build: (pw.Context context) {
          return pw.Text(text);
        },
      ),
    );

    return base64Encode(await pdf.save());
  }
}
