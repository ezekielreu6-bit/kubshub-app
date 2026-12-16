import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api_service.dart';
import 'data.dart';

Future<String?> pickFile(String mime) => native.invokeMethod<String>('pick', mime);

Future<String> uploadFile(String path) async {
  final cfg = (await ApiService.getConfig())['cloudinary'];
  if (cfg == null) throw Exception('Uploads are not configured on the server');
  final req = http.MultipartRequest('POST', Uri.parse('https://api.cloudinary.com/v1_1/${cfg['cloudName']}/auto/upload'))
    ..fields['upload_preset'] = '${cfg['uploadPreset']}'
    ..files.add(await http.MultipartFile.fromPath('file', path));
  final res = await http.Response.fromStream(await req.send());
  if (res.statusCode != 200) throw Exception('Upload failed');
  return jsonDecode(res.body)['secure_url'];
}
