import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

class ReceiptDraft {
  const ReceiptDraft(this.merchant, this.amountPaise, this.category);
  factory ReceiptDraft.fromJson(Map<String, dynamic> json) => ReceiptDraft(
    json['merchant'] as String,
    json['amount_paise'] as int,
    json['category'] as String,
  );
  final String merchant;
  final int amountPaise;
  final String category;
}

class ReceiptPage extends StatefulWidget {
  const ReceiptPage({super.key});
  @override
  State<ReceiptPage> createState() => _ReceiptPageState();
}

class _ReceiptPageState extends State<ReceiptPage> {
  static const _url = String.fromEnvironment('FINORA_API_URL');
  Uint8List? _image;
  ReceiptDraft? _draft;
  String? _error;
  bool _busy = false;

  Future<void> _pick() async {
    setState(() {
      _busy = true;
      _error = null;
      _draft = null;
    });
    try {
      final photo = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 1600,
        imageQuality: 85,
        requestFullMetadata: false,
      );
      if (photo == null) return;
      if (await photo.length() > 2000000) {
        throw const FormatException('Image too large');
      }
      final bytes = await photo.readAsBytes();
      if (mounted) setState(() => _image = bytes);
    } on Exception {
      if (mounted) {
        setState(
          () => _error = 'Could not open photo. Choose a JPEG/PNG under 2 MB.',
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _extract() async {
    final image = _image;
    if (image == null || image.length < 8) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final mime = image[0] == 255 && image[1] == 216
          ? 'image/jpeg'
          : image[0] == 137 && image[1] == 80
          ? 'image/png'
          : null;
      if (mime == null) throw const FormatException('Unsupported image');
      const token = String.fromEnvironment('PORTFOLIO_ACCESS_TOKEN');
      final uri = Uri.parse('$_url/receipt/parse');
      final response = await http
          .post(
            uri,
            headers: {
              'Content-Type': 'application/json',
              if (token.isNotEmpty && uri.scheme == 'https')
                'Authorization': 'Bearer $token',
            },
            body: jsonEncode({
              'image_base64': base64Encode(image),
              'mime_type': mime,
            }),
          )
          .timeout(const Duration(seconds: 40));
      if (response.statusCode != 200) {
        throw const FormatException('Unable to extract receipt');
      }
      final draft = ReceiptDraft.fromJson(
        jsonDecode(response.body) as Map<String, dynamic>,
      );
      if (mounted) setState(() => _draft = draft);
    } on Exception {
      if (mounted) {
        setState(
          () => _error = 'Extraction unavailable. Verify image type or enter details manually.',
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Receipt review')),
    body: ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const Text(
          'Review the extracted details before saving. A photo is sent to the configured AI provider only when you select Extract. Do not upload confidential or payment-card information.',
        ),
        const SizedBox(height: 20),
        if (_image != null)
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image.memory(_image!, height: 240, fit: BoxFit.contain),
          ),
        if (_url.isNotEmpty) ...[
          OutlinedButton.icon(
            onPressed: _busy ? null : _pick,
            icon: const Icon(Icons.photo_library_outlined),
            label: const Text('Choose from gallery'),
          ),
          FilledButton.icon(
            onPressed: _busy || _image == null ? null : _extract,
            icon: const Icon(Icons.document_scanner_outlined),
            label: const Text('Extract receipt with AI'),
          ),
        ] else ...[
          const Text(
            'Demo mode · Sample receipt only. Connect the backend for image extraction.',
          ),
          const Card(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Text('SAMPLE CAFE\n\nLunch and coffee\nTOTAL INR 620.00'),
            ),
          ),
          OutlinedButton(
            onPressed: () => setState(
              () => _draft = const ReceiptDraft('Sample Cafe', 62000, 'Food'),
            ),
            child: const Text('Use sample receipt'),
          ),
        ],
        if (_busy) const LinearProgressIndicator(),
        if (_error != null) Text(_error!),
        if (_draft case final draft?) ...[
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    draft.merchant,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  Text(
                    '₹ ${draft.amountPaise ~/ 100}.${(draft.amountPaise % 100).toString().padLeft(2, '0')}',
                  ),
                  Text(draft.category),
                ],
              ),
            ),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, draft),
            child: const Text('Review & edit transaction'),
          ),
        ],
      ],
    ),
  );
}
