import 'dart:convert';

import 'package:file_picker/file_picker.dart';

import 'gpx_parser.dart';

/// Archivo GPX elegido por la persona.
class PickedGpx {
  const PickedGpx({required this.name, required this.size, this.bytes});

  /// Desde un texto (datos de prueba).
  factory PickedGpx.text(String name, String gpx) {
    final bytes = utf8.encode(gpx);
    return PickedGpx(name: name, size: bytes.length, bytes: bytes);
  }

  final String name;
  final int size;

  /// `null` si pesa más del máximo (no se lee).
  final List<int>? bytes;
}

/// Selector de archivos GPX. Devuelve `null` si la persona lo cierra.
abstract interface class GpxFileSource {
  Future<PickedGpx?> pick();
}

/// Selector del sistema (`file_picker`).
class FilePickerGpxFileSource implements GpxFileSource {
  const FilePickerGpxFileSource();

  @override
  Future<PickedGpx?> pick() async {
    final file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: const ['gpx'],
    );
    if (file == null) return null;
    final size = await file.length() ?? 0;
    return PickedGpx(
      name: file.name,
      size: size,
      bytes: size > GpxParser.maxBytes ? null : await file.readAsBytes(),
    );
  }
}

/// Selector simulado: entrega [next] (o lo cierra si es `null`).
class FakeGpxFileSource implements GpxFileSource {
  FakeGpxFileSource({this.next});

  PickedGpx? next;

  @override
  Future<PickedGpx?> pick() async => next;
}
