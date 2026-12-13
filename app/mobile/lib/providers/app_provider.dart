import 'package:image_picker/image_picker.dart';

import 'package:flutter/foundation.dart';

import '../models/models.dart';
import '../services/api_service.dart';

class AppProvider extends ChangeNotifier {
  final api = ApiService();
  Map<String, dynamic>? user;
  List<SavedWord> savedWords = [];
  Map<String, dynamic> stats = {};
  bool busy = false;
  bool restoring = false;
  bool dashboardLoading = false;
  int _session = 0;
  String? error;
  bool get authenticated => user != null;
  Future<void> restore() async {
    restoring = true;
    try {
      if (await api.token != null) user = await api.profile();
    } catch (_) {
      await api.logout();
    } finally {
      restoring = false;
      notifyListeners();
    }
  }

  Future<bool> login(String username, String password) =>
      _auth(() => api.login(username, password));
  Future<bool> register(String name, String username, String password) =>
      _auth(() => api.register(name, username, password));
  Future<bool> _auth(Future<Map<String, dynamic>> Function() action) async {
    busy = true;
    error = null;
    notifyListeners();
    try {
      user = await action();
      return true;
    } catch (e) {
      error = e.toString();
      return false;
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    _session++;
    await api.logout();
    user = null;
    savedWords = [];
    stats = {};
    dashboardLoading = false;
    error = null;
    notifyListeners();
  }

  Future<void> loadDashboard() async {
    final session = _session;
    dashboardLoading = true;
    error = null;
    notifyListeners();
    try {
      final values = await Future.wait([api.savedWords(), api.statistics()]);
      if (session != _session) return;
      savedWords = values[0] as List<SavedWord>;
      stats = values[1] as Map<String, dynamic>;
    } catch (e) {
      if (session == _session) error = e.toString();
    } finally {
      if (session == _session) {
        dashboardLoading = false;
        notifyListeners();
      }
    }
  }

  Future<List<Detection>> detect(XFile file) => api.detect(file);
  Future<void> save(Vocabulary word) async {
    await api.saveWord(word.id, imageUrl: word.imageUrl);
    await loadDashboard();
  }

  Future<void> setWordStatus(String id, String status) async {
    await api.updateSavedWord(id, status);
    await loadDashboard();
  }

  Future<void> remove(String id) async {
    await api.deleteSavedWord(id);
    await loadDashboard();
  }
}
