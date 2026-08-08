import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_multithreading_example/examples/pdf_generator/handlers/pdf_generator_handler.dart';
import 'package:flutter_multithreading_example/thread/thread.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';

class PdfGeneratorExamplePage extends StatefulWidget {
  const PdfGeneratorExamplePage({super.key});

  @override
  State<PdfGeneratorExamplePage> createState() =>
      _PdfGeneratorExamplePageState();
}

class _PdfGeneratorExamplePageState extends State<PdfGeneratorExamplePage> {
  bool _showLoading = false;
  Uint8List? _pdfBytes;

  final _pdfGeneratorThread = Thread(
    PdfGeneratorThreadHandler.handler,
    workerPath: './workers/pdf_generator.js',
    debug: true,
    debugName: 'PdfGeneratorThread',
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Pdf Generator')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            FilledButton(onPressed: _onPressed, child: Text('Generar Pdf')),
            SizedBox(height: 16.0),
            if (_showLoading)
              CircularProgressIndicator()
            else if (_pdfBytes != null)
              Expanded(child: SfPdfViewer.memory(_pdfBytes!)),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _pdfGeneratorThread.stop();
    super.dispose();
  }

  Future<void> _onPressed() async {
    setState(() {
      _showLoading = true;
      _pdfBytes = null;
    });

    final pdfBase64 = await _pdfGeneratorThread.compute('Hola Mundo!');
    _pdfBytes = base64.decode(pdfBase64);

    setState(() {
      _showLoading = false;
    });
  }
}
