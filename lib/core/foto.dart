import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

import 'doses.dart' show relogio;

Future<String?> Function() tirarFoto = _camera;

Future<String?> _camera() async {
  final foto = await ImagePicker().pickImage(
    source: ImageSource.camera,
    maxWidth: 1024,
    imageQuality: 80,
  );
  if (foto == null) return null;
  // O arquivo do image_picker fica no cache, que o Android pode limpar.
  final pasta = await getApplicationDocumentsDirectory();
  final destino = '${pasta.path}/foto_${relogio().millisecondsSinceEpoch}.jpg';
  await File(foto.path).copy(destino);
  return destino;
}
