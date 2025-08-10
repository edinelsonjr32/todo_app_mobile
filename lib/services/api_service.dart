import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/task.dart';
import '../env.dart';

class ApiService {
  static const _tokenKey = 'auth_token';

  Future<void> saveToken(String token) async {
    final sp = await SharedPreferences.getInstance();
    await sp.setString(_tokenKey, token);
  }

  Future<String?> getToken() async {
    final sp = await SharedPreferences.getInstance();
    return sp.getString(_tokenKey);
  }

  Future<void> clearToken() async {
    final sp = await SharedPreferences.getInstance();
    await sp.remove(_tokenKey);
  }

  Map<String, String> _headers({String? token}) => {
        HttpHeaders.contentTypeHeader: 'application/json',
        if (token != null) HttpHeaders.authorizationHeader: 'Bearer $token',
      };

  /**Autenticação */

  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final res = await http.post(Uri.parse('$baseUrl/api/register'),
        headers: _headers(),
        body: jsonEncode({
          'name': name,
          'email': email,
          'password': password,
          'password_confirmation': password
        }));
    if (res.statusCode != 201) {
      throw Exception(res.body.isNotEmpty ? res.body : 'Falha no cadastro');
    }
    final data = jsonDecode(res.body);
    await saveToken(data['token'] as String);
  }

  Future<void> login({required String email, required String password}) async {
    final res = await http.post(
      Uri.parse('$baseUrl/api/login'),
      headers: _headers(),
      body: jsonEncode({'email': email, 'password': password}),
    );
    if (res.statusCode != 200) {
      throw Exception(res.body.isNotEmpty ? res.body : 'Falha no login');
    }
    final data = jsonDecode(res.body);
    await saveToken(data['token'] as String);
  }

  Future<void> logout() async {
    final token = await getToken();
    if (token == null) return;
    await http.post(Uri.parse('$baseUrl/api/logout'),
        headers: _headers(token: token));
    await clearToken();
  }

  // ---------- TASKS ----------
  Future<List<Task>> listTasks() async {
    final token = await getToken();
    if (token == null || token.isEmpty) {
      throw Exception('Sem token. Faça login novamente.');
    }

    final url = Uri.parse('$baseUrl/api/tasks');
    final res = await http.get(url, headers: _headers(token: token));

    // 🔎 DEBUG: veja a resposta crua no terminal do "flutter run"
    // ignore: avoid_print
    print('[GET] $url => ${res.statusCode}\n${res.body}');

    if (res.statusCode != 200) {
      throw Exception('Erro ao listar tarefas (${res.statusCode})');
    }

    final body = jsonDecode(res.body);

    // Suporte a paginação do Laravel ({ data: [...] }) ou lista direta [...]
    final items = (body is Map && body['data'] is List) ? body['data'] : body;

    // Parse tolerante: se faltou "id", tentamos outras chaves ou pulamos o item
    final list = <Task>[];
    for (final it in (items as List)) {
      final m = it as Map<String, dynamic>;
      // tente id, task_id, uuid (alguns recursos custom trocam o nome)
      final dynamic possibleId = m['id'] ?? m['task_id'] ?? m['uuid'];

      if (possibleId == null) {
        // ignore: avoid_print
        print('❌ Item sem id (ignorado): $m');
        continue; // não quebra a tela; você verá esse log
      }

      try {
        list.add(Task.fromJson(m));
      } catch (e) {
        // ignore: avoid_print
        print('❌ Falha ao parsear item: $m\nErro: $e');
      }
    }
    return list;
  }

  Future<Task> createTask(
      {required String title, String? notes, DateTime? dueAt}) async {
    final token = await getToken();
    final res = await http.post(
      Uri.parse('$baseUrl/api/tasks'),
      headers: _headers(token: token),
      body: jsonEncode(
          {'title': title, 'notes': notes, 'due_at': dueAt?.toIso8601String()}),
    );
    if (res.statusCode != 201)
      throw Exception(_message(res.body) ?? 'Erro ao criar tarefa');
    return Task.fromJson(jsonDecode(res.body));
  }

  Future<Task> updateTask(Task t) async {
    final token = await getToken();
    final res = await http.put(
      Uri.parse('$baseUrl/api/tasks/${t.id}'),
      headers: _headers(token: token),
      body: jsonEncode(t.toJson()),
    );
    if (res.statusCode != 200)
      throw Exception(_message(res.body) ?? 'Erro ao atualizar tarefa');
    return Task.fromJson(jsonDecode(res.body));
  }

  Future<void> deleteTask(int id) async {
    final token = await getToken();
    final res = await http.delete(
      Uri.parse('$baseUrl/api/tasks/$id'),
      headers: _headers(token: token),
    );
    if (res.statusCode != 204) throw Exception('Erro ao excluir tarefa');
  }

  String? _message(String body) {
    try {
      final j = jsonDecode(body);
      return (j is Map && j['message'] is String)
          ? j['message'] as String
          : null;
    } catch (_) {
      return null;
    }
  }
}
