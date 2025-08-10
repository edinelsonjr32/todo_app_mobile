import 'package:flutter/foundation.dart';
import 'models/task.dart';
import 'services/api_service.dart';

class AuthStore extends ChangeNotifier {
  final ApiService api;
  bool _logged = false;

  bool get isLogged => _logged;

  AuthStore(this.api);

  Future<void> tryAutoLogin() async {
    _logged = (await api.getToken()) != null;
    notifyListeners();
  }

  Future<void> login(String email, String password) async {
    await api.login(email: email, password: password);
    _logged = true;
    notifyListeners();
  }

  Future<void> register(String name, String email, String password) async {
    await api.register(name: name, email: email, password: password);
    _logged = true;
    notifyListeners();
  }

  Future<void> logout() async {
    await api.logout();
    _logged = false;
    notifyListeners();
  }
}

class TaskStore extends ChangeNotifier {
  final ApiService api;
  List<Task> tasks = [];
  bool loading = false;
  String? lastError;
  TaskStore(this.api);

  Future<void> refresh() async {
    loading = true;
    lastError = null;
    notifyListeners();
    try {
      tasks = await api.listTasks();
    } catch (e) {
      lastError = e.toString();
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> add(String title, {String? notes}) async {
    final t = await api.createTask(title: title, notes: notes);
    tasks.insert(0, t); notifyListeners();
  }

  Future<void> toggle(Task t) async {
    final updated = await api.updateTask(Task(
      id: t.id, title: t.title, notes: t.notes, completed: !t.completed, dueAt: t.dueAt));
    final i = tasks.indexWhere((x) => x.id == t.id);
    tasks[i] = updated; notifyListeners();
  }

  Future<void> remove(int id) async {
    await api.deleteTask(id);
    tasks.removeWhere((x) => x.id == id); notifyListeners();
  }

  
}
