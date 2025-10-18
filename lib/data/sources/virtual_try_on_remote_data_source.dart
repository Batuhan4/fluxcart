import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:http/http.dart' as http;

import '../../domain/entities/product.dart';
import '../../domain/entities/virtual_try_on_result.dart';

class VirtualTryOnRemoteDataSource {
  VirtualTryOnRemoteDataSource({
    required http.Client httpClient,
    required String apiKey,
    required String modelName,
  }) : _httpClient = httpClient,
       _apiKey = apiKey,
       _modelName = modelName;

  static const _baseUrl =
      'https://generativelanguage.googleapis.com/v1beta/models';

  final http.Client _httpClient;
  final String _apiKey;
  final String _modelName;

  Uri _endpoint() =>
      Uri.parse('$_baseUrl/$_modelName:generateContent?key=$_apiKey');

  Future<VirtualTryOnResult> generatePreview({
    required Product product,
    required Uint8List userImageBytes,
    required String userImageMimeType,
    String? stylePrompt,
  }) async {
    final productImage = await _fetchProductImage(product.imageUrl);
    final garmentNotes = _buildGarmentNotes(product);
    final promptParts = <Map<String, Object?>>[
      {
        'text':
            '''
You are an AI fashion stylist. Combine the shopper's photo with the provided garment photo to create a realistic virtual try-on preview. Keep the shopper's face, hairstyle, and body proportions intact, ensure the garment drapes naturally, and use consistent studio lighting. Focus on fashion realism; do not invent extra accessories or elaborate backgrounds beyond a simple neutral setting.

Garment category: ${product.category}
Garment notes: $garmentNotes

Respond with the synthesized preview image and, if helpful, a short caption describing the overall look.''',
      },
      if (stylePrompt != null && stylePrompt.trim().isNotEmpty)
        {'text': 'Additional styling guidance: ${stylePrompt.trim()}'},
      _encodeInlineData(userImageMimeType, userImageBytes),
      _encodeInlineData(productImage.mimeType, productImage.bytes),
    ];

    final requestBody = jsonEncode({
      'contents': [
        {'role': 'user', 'parts': promptParts},
      ],
      'generationConfig': {'temperature': 0.6},
    });

    final response = await _httpClient.post(
      _endpoint(),
      headers: {'Content-Type': 'application/json'},
      body: requestBody,
    );

    if (response.statusCode >= 400) {
      throw Exception(_extractErrorMessage(response.body));
    }

    final decoded = jsonDecode(response.body) as Map<String, Object?>;
    final imageBytes = await _extractImageData(decoded);
    final description = _extractText(decoded);

    if (imageBytes == null) {
      if (kDebugMode) {
        debugPrint('Virtual try-on response without image:\n${response.body}');
      }
      throw Exception(
        description ?? 'The virtual try-on preview could not be generated.',
      );
    }

    return VirtualTryOnResult(
      previewBytes: imageBytes,
      description: description,
    );
  }

  Future<_ProductImagePayload> _fetchProductImage(String imageUrl) async {
    if (!imageUrl.toLowerCase().startsWith('http')) {
      try {
        final data = await rootBundle.load(imageUrl);
        return _ProductImagePayload(
          bytes: data.buffer.asUint8List(),
          mimeType: _inferMimeType(imageUrl),
        );
      } catch (_) {
        throw Exception('Unable to load product image for virtual try-on.');
      }
    }

    final uri = Uri.parse(imageUrl);
    final response = await _httpClient.get(uri);
    if (response.statusCode != 200) {
      throw Exception('Unable to load product image for virtual try-on.');
    }
    final mimeType = response.headers['content-type']
        ?.split(';')
        .first
        .trim()
        .toLowerCase();
    return _ProductImagePayload(
      bytes: response.bodyBytes,
      mimeType: mimeType != null && mimeType.startsWith('image/')
          ? mimeType
          : _inferMimeType(imageUrl),
    );
  }

  Future<Uint8List?> _extractImageData(Map<String, Object?> json) async {
    final candidates = json['candidates'];
    if (candidates is! List) return null;
    for (final candidate in candidates) {
      final parts = _readParts(candidate);
      if (parts == null) continue;
      for (final part in parts) {
        final inline = _readInlineData(part);
        if (inline != null) {
          final data = inline['data'];
          if (data is! String || data.isEmpty) continue;
          try {
            return base64Decode(data);
          } catch (_) {
            continue;
          }
        }

        final fileData = _readFileData(part);
        if (fileData != null) {
          final bytes = await _downloadFileData(fileData, _httpClient, _apiKey);
          if (bytes != null) {
            return bytes;
          }
        }
      }
    }
    return null;
  }

  String? _extractText(Map<String, Object?> json) {
    final candidates = json['candidates'];
    if (candidates is! List) return null;
    final buffer = StringBuffer();
    for (final candidate in candidates) {
      final parts = _readParts(candidate);
      if (parts == null) continue;
      for (final part in parts) {
        final text = part['text'];
        if (text is String && text.trim().isNotEmpty) {
          buffer.write(text.trim());
          buffer.write(' ');
        }
      }
    }
    final result = buffer.toString().trim();
    return result.isEmpty ? null : result;
  }

  String _extractErrorMessage(String body) {
    try {
      final decoded = jsonDecode(body) as Map<String, Object?>;
      final error = decoded['error'];
      if (error is Map) {
        final message = error['message'];
        if (message is String && message.isNotEmpty) {
          return message;
        }
      }
    } catch (_) {
      // ignore parse errors and fall through to generic message.
    }
    return 'The virtual try-on preview could not be generated.';
  }
}

class _ProductImagePayload {
  _ProductImagePayload({required this.bytes, required this.mimeType});

  final Uint8List bytes;
  final String mimeType;
}

String _inferMimeType(String path) {
  final extension = path.split('.').last.toLowerCase();
  switch (extension) {
    case 'png':
      return 'image/png';
    case 'gif':
      return 'image/gif';
    case 'webp':
      return 'image/webp';
    case 'bmp':
      return 'image/bmp';
    case 'heic':
    case 'heif':
      return 'image/heic';
    default:
      return 'image/jpeg';
  }
}

String _buildGarmentNotes(Product product) {
  var notes = product.description.trim();
  if (notes.isEmpty) {
    return 'This garment offers a clean, versatile design suitable for everyday styling.';
  }

  final name = product.name.trim();
  if (name.isNotEmpty) {
    final pattern = RegExp(RegExp.escape(name), caseSensitive: false);
    notes = notes.replaceAll(pattern, 'this garment');
  }

  return notes;
}

Map<String, Object?> _encodeInlineData(String mimeType, Uint8List bytes) => {
  'inline_data': {'mime_type': mimeType, 'data': base64Encode(bytes)},
};

List<Map<String, Object?>>? _readParts(Object? candidate) {
  if (candidate is! Map<String, Object?>) return null;
  final content = candidate['content'];
  if (content is Map<String, Object?>) {
    final parts = content['parts'];
    if (parts is List) {
      return parts
          .whereType<Map>()
          .map((part) => part.cast<String, Object?>())
          .toList();
    }
  } else if (content is List) {
    for (final entry in content) {
      if (entry is Map<String, Object?>) {
        final parts = entry['parts'];
        if (parts is List) {
          return parts
              .whereType<Map>()
              .map((part) => part.cast<String, Object?>())
              .toList();
        }
      }
    }
  }
  return null;
}

Map<String, Object?>? _readInlineData(Map<String, Object?> part) {
  final inline = part['inline_data'] ?? part['inlineData'];
  if (inline is Map) {
    return inline.cast<String, Object?>();
  }
  return null;
}

Map<String, Object?>? _readFileData(Map<String, Object?> part) {
  final file = part['file_data'] ?? part['fileData'];
  if (file is Map) {
    return file.cast<String, Object?>();
  }
  return null;
}

Future<Uint8List?> _downloadFileData(
  Map<String, Object?> data,
  http.Client client,
  String apiKey,
) async {
  final rawUri = data['file_uri'] ?? data['fileUri'];
  if (rawUri is! String || rawUri.isEmpty) {
    return null;
  }

  Uri uri;
  if (rawUri.startsWith('http')) {
    uri = Uri.parse(rawUri);
  } else {
    uri = Uri.parse('https://generativelanguage.googleapis.com/v1beta/$rawUri');
  }

  final params = Map<String, String>.from(uri.queryParameters);
  params.putIfAbsent('alt', () => 'media');
  params.putIfAbsent('key', () => apiKey);
  final resolved = uri.replace(queryParameters: params);

  final response = await client.get(resolved);
  if (response.statusCode == 200) {
    return response.bodyBytes;
  }
  if (kDebugMode) {
    debugPrint(
      'Virtual try-on: could not download file data ($rawUri). '
      'Status ${response.statusCode}: ${response.body}',
    );
  }
  return null;
}
