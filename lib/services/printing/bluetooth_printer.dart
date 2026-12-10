import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/services.dart';
import 'package:supershop_app/data/restaurant_store.dart';

import 'package:supershop_app/services/printing/receipt_text.dart';

const printerChannel = MethodChannel('restaurant_pos/bluetooth');

Future<List<Map<String, dynamic>>> pairedPrinters() async =>
    (await printerChannel.invokeListMethod<dynamic>('paired') ?? [])
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();

Uint8List escPosBytes(List<String> lines, int width, {String? qrData}) {
  final cols = width == 58 ? 32 : 48;
  final out = <int>[27, 64];
  // Defer the developer footer until after the optional QR code.
  final hasDeveloperFooter = lines.isNotEmpty && lines.last == developerFooter;
  final body = hasDeveloperFooter ? lines.take(lines.length - 1) : lines;
  for (final line in body) {
    if (line.codeUnits.any((c) => c > 127 || (c < 32 && c != 10 && c != 13))) {
      throw StateError(
          'Bluetooth text printing requires ASCII text. Use PDF printing for non-ASCII characters.');
    }
    for (final part in line.replaceAll('\r', '').split('\n')) {
      for (var i = 0; i < part.length; i += cols) {
        out.addAll(ascii.encode(
            part.substring(i, (i + cols).clamp(0, part.length).toInt())));
        out.add(10);
      }
      if (part.isEmpty) out.add(10);
    }
  }
  if (qrData != null && qrData.isNotEmpty) {
    final data = utf8.encode(qrData);
    if (data.length > 512)
      throw StateError('QR payload too long for thermal printing; use PDF.');
    final length = data.length + 3;
    out.addAll([10, 27, 97, 1]); // centre alignment
    out.addAll([29, 40, 107, 4, 0, 49, 65, 50, 0]); // model 2
    out.addAll([29, 40, 107, 3, 0, 49, 67, width == 58 ? 3 : 4]); // module size
    out.addAll([29, 40, 107, 3, 0, 49, 69, 49]); // error correction M
    out.addAll([29, 40, 107, length % 256, length ~/ 256, 49, 80, 48, ...data]);
    out.addAll(
        [29, 40, 107, 3, 0, 49, 81, 48, 10, 27, 97, 0]); // print, left align
  }
  if (hasDeveloperFooter) {
    // Normal character size, Font B, centered; bypass Font A wrapping.
    out.addAll([29, 33, 0, 27, 97, 1, 27, 77, 1]);
    out.addAll(ascii.encode(developerFooter));
    out.addAll([10, 27, 77, 0, 27, 97, 0]);
  }
  out.addAll([10, 10, 10]);
  return Uint8List.fromList(out);
}

Future<void> bluetoothPrint(RestaurantStore s, List<String> lines,
    {String? qrData}) async {
  if (s.printerAddress.isEmpty)
    throw StateError('Select a paired printer in Setup first');
  await printerChannel.invokeMethod<void>('print', {
    'address': s.printerAddress,
    'bytes': escPosBytes(lines, s.paperWidth, qrData: qrData),
  });
}
