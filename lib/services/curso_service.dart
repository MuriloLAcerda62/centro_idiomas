import 'dart:convert';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;

import '../models/curso.dart';

class CursoService {
  // Android emulador: 10.0.2.2 | iOS/Web: localhost
  // Dispositivo físico: troque pelo IP do computador (ex.: 192.168.0.10).
  static String get baseUrl {
    if (!kIsWeb && Platform.isAndroid) return 'http://10.0.2.2:3000/cursos';
    return 'http://localhost:3000/cursos';
  }

  static const _headers = {'Content-Type': 'application/json'};
  static const _timeout = Duration(seconds: 10);

  void _checar(http.Response r) {
    if (r.statusCode < 200 || r.statusCode >= 300) {
      throw Exception('Erro ${r.statusCode} da API');
    }
  }

  Future<List<Curso>> listar() async {
    final r = await http.get(Uri.parse(baseUrl)).timeout(_timeout);
    _checar(r);
    final lista = jsonDecode(utf8.decode(r.bodyBytes)) as List;
    return lista.map((e) => Curso.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> cadastrar(Curso c) async {
    final r = await http
        .post(Uri.parse(baseUrl), headers: _headers, body: jsonEncode(c.toJson()))
        .timeout(_timeout);
    _checar(r);
  }

  Future<void> atualizar(Curso c) async {
    final r = await http
        .put(Uri.parse('$baseUrl/${c.id}'),
            headers: _headers, body: jsonEncode(c.toJson()))
        .timeout(_timeout);
    _checar(r);
  }

  Future<void> excluir(String id) async {
    final r = await http.delete(Uri.parse('$baseUrl/$id')).timeout(_timeout);
    _checar(r);
  }
}
