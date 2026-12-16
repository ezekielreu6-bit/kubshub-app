import 'package:flutter/services.dart';

const native = MethodChannel('kubshub/native');

List<Map<String, dynamic>> listOf(dynamic d, String key) {
  final l = d is List ? d : (d?[key] ?? d?['items'] ?? d?['data'] ?? []);
  return [for (final e in l as List) Map<String, dynamic>.from(e)];
}

String idOf(Map? u) => '${u?['id'] ?? u?['uid'] ?? ''}';
String errorText(Object e) => e.toString().replaceFirst('Exception: ', '');
