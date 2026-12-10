
import 'dart:convert';
import 'dart:io';

Future<String> convertImageToBase64(File image) async {
  final bytes = await image.readAsBytes();
  return base64Encode(bytes);
}