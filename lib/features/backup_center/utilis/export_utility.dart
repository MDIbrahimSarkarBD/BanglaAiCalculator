import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class ExportUtility {
  // Save raw JSON string as .json
  static Future<String> saveJsonString({
    required String jsonString,
    required String fileName, // with/without .json
  }) async {
    if (!fileName.endsWith('.json')) fileName = '$fileName.json';
    final dir = await getApplicationDocumentsDirectory();
    final path = '${dir.path}/$fileName';
    final file = File(path);
    await file.writeAsString(jsonString);
    return path;
  }

  // Save as plain text (.txt)
  static Future<String> saveText({
    required String text,
    required String fileName,
  }) async {
    if (!fileName.endsWith('.txt')) fileName = '$fileName.txt';
    final dir = await getApplicationDocumentsDirectory();
    final path = '${dir.path}/$fileName';
    final file = File(path);
    await file.writeAsString(text);
    return path;
  }

  // Save as .doc by writing simple HTML content into file with .doc extension.
  // Most Word readers can open HTML files saved with .doc extension.
  static Future<String> saveAsDocFromHtml({
    required String htmlContent,
    required String fileName,
  }) async {
    if (!fileName.endsWith('.doc')) fileName = '$fileName.doc';
    final dir = await getApplicationDocumentsDirectory();
    final path = '${dir.path}/$fileName';
    final file = File(path);
    // Wrap basic HTML structure
    final wrapped = '''
    <!doctype html>
    <html><head><meta charset="utf-8"><title>Document</title></head>
    <body>$htmlContent</body></html>
    ''';
    await file.writeAsString(wrapped);
    return path;
  }

  // Create a simple PDF from a list of strings (each item becomes a line/row)
  static Future<String> savePdfFromList({
    required List<String> lines,
    required String fileName,
    String? title,
  }) async {
    if (!fileName.endsWith('.pdf')) fileName = '$fileName.pdf';
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        build: (context) {
          final children = <pw.Widget>[];
          if (title != null && title.isNotEmpty) {
            children.add(pw.Header(level: 0, child: pw.Text(title)));
          }
          children.addAll(lines.map((t) => pw.Padding(
            padding: const pw.EdgeInsets.symmetric(vertical: 4),
            child: pw.Text(t),
          )));
          return children;
        },
      ),
    );

    final dir = await getApplicationDocumentsDirectory();
    final path = '${dir.path}/$fileName';
    final file = File(path);
    await file.writeAsBytes(await pdf.save());
    return path;
  }

  // Generic multi-export helper:
  // Takes a list of jsonStrings (or any text blocks) and exports according to types list.
  // types can include: 'json', 'txt', 'doc', 'pdf'
  // Returns map of type -> saved path
  static Future<Map<String, String>> exportMultiple({
    required List<String> dataList, // each entry is a JSON string or text block
    required String baseFileName,   // base name; index will be appended
    required List<String> types,    // e.g. ['json','pdf','doc']
    String pdfTitle = 'Exported List',
  }) async {
    final results = <String, String>{};
    for (var i = 0; i < dataList.length; i++) {
      final data = dataList[i];
      final indexSuffix = dataList.length > 1 ? '_${i + 1}' : '';
      if (types.contains('json')) {
        final fname = '$baseFileName$indexSuffix.json';
        final p = await saveJsonString(jsonString: data, fileName: fname);
        results['json$indexSuffix'] = p;
      }
      if (types.contains('txt')) {
        final fname = '$baseFileName$indexSuffix.txt';
        final p = await saveText(text: data, fileName: fname);
        results['txt$indexSuffix'] = p;
      }
      if (types.contains('doc')) {
        // convert JSON to pretty HTML for doc
        final prettyHtml = '<pre>${_escapeHtml(data)}</pre>';
        final fname = '$baseFileName$indexSuffix.doc';
        final p = await saveAsDocFromHtml(htmlContent: prettyHtml, fileName: fname);
        results['doc$indexSuffix'] = p;
      }
      if (types.contains('pdf')) {
        // For PDF we want a list style: if data is a JSON array or object, user can supply
        // a pre-processed list. For simplicity, we split long text lines.
        final lines = _splitToLines(data);
        final fname = '$baseFileName$indexSuffix.pdf';
        final p = await savePdfFromList(lines: lines, fileName: fname, title: pdfTitle);
        results['pdf$indexSuffix'] = p;
      }
    }
    return results;
  }

  // ---------- helper utils ----------
  static String _escapeHtml(String s) {
    return s
        .replaceAll('&', '&amp;')
        .replaceAll('<', '&lt;')
        .replaceAll('>', '&gt;');
  }

  static List<String> _splitToLines(String text, {int maxLen = 120}) {
    final lines = <String>[];
    final words = text.split(RegExp(r'\s+'));
    var cur = '';
    for (var w in words) {
      if ((cur.length + w.length + 1) <= maxLen) {
        cur = cur.isEmpty ? w : '$cur $w';
      } else {
        lines.add(cur);
        cur = w;
      }
    }
    if (cur.isNotEmpty) lines.add(cur);
    return lines;
  }
}
