// 가나: widgets/export_screen.dart (example)
import 'package:flutter/material.dart';
import 'export_utility.dart';
import 'dart:io';

main() async {
  WidgetsFlutterBinding.ensureInitialized();
  return runApp(const ExportScreen());

}

class ExportScreen extends StatefulWidget {
  const ExportScreen({super.key});
  @override
  State<ExportScreen> createState() => _ExportScreenState();
}

class _ExportScreenState extends State<ExportScreen> {
  final TextEditingController _ctrl = TextEditingController();
  bool asJson = true, asTxt = false, asDoc = false, asPdf = true;
  String status = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Export Utility')),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Expanded(
              child: TextField(
                controller: _ctrl,
                maxLines: null,
                expands: true,
                decoration: const InputDecoration(
                  hintText: 'Paste JSON or text here...',
                  border: OutlineInputBorder(),
                ),
              ),
            ),
            Wrap(
              spacing: 8,
              children: [
                FilterChip(label: Text('JSON'), selected: asJson, onSelected: (v)=>setState(()=>asJson=v)),
                FilterChip(label: Text('TXT'), selected: asTxt, onSelected: (v)=>setState(()=>asTxt=v)),
                FilterChip(label: Text('DOC'), selected: asDoc, onSelected: (v)=>setState(()=>asDoc=v)),
                FilterChip(label: Text('PDF'), selected: asPdf, onSelected: (v)=>setState(()=>asPdf=v)),
              ],
            ),
            Row(
              children: [
                ElevatedButton(
                  onPressed: () async {
                    final text = _ctrl.text.trim();
                    if (text.isEmpty) return;
                    setState(()=>status='Exporting...');
                    final types = <String>[];
                    if (asJson) types.add('json');
                    if (asTxt) types.add('txt');
                    if (asDoc) types.add('doc');
                    if (asPdf) types.add('pdf');

                    final results = await ExportUtility.exportMultiple(
                      dataList: [text],
                      baseFileName: 'export_${DateTime.now().millisecondsSinceEpoch}',
                      types: types,
                      pdfTitle: 'Exported Data',
                    );

                    setState(()=>status='Saved: ${results.values.join(", ")}');
                  },
                  child: const Text('Export'),
                ),
                const SizedBox(width: 12),
                ElevatedButton(
                  onPressed: () => _ctrl.clear(),
                  child: const Text('Clear'),
                )
              ],
            ),
            const SizedBox(height: 8),
            Text(status),
          ],
        ),
      ),
    );
  }
}
