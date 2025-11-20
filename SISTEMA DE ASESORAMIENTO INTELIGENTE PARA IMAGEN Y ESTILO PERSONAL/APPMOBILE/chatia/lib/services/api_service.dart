import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import '../config/environment.dart';
import 'dart:convert';

class ApiService {
  static Future<http.Response> post(
    String endpoint,
    Map<String, dynamic> data,
  ) {
    final url = Uri.parse("${Environment.apiUrl}/$endpoint");
    return http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(data),
    );
  }

  static Future<http.Response> get(String endpoint) {
    final url = Uri.parse("${Environment.apiUrl}/$endpoint");
    return http.get(url, headers: {"Content-Type": "application/json"});
  }

  // Nuevo método para subir archivos
  static Future<http.StreamedResponse> postMultipart(
    String endpoint, {
    required Map<String, String> fields,
    required File file,
    required String fileKey,
  }) async {
    final uri = Uri.parse("${Environment.apiUrl}/$endpoint");
    var request = http.MultipartRequest('POST', uri);

    // Agregar campos normales
    request.fields.addAll(fields);

    // Agregar archivo
    request.files.add(
      await http.MultipartFile.fromPath(
        fileKey,
        file.path,
        contentType: MediaType('image', 'jpeg'), // o según el tipo de archivo
      ),
    );

    return request.send();
  }
}
