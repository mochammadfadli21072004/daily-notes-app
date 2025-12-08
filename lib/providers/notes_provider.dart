import 'package:flutter/material.dart';
import '../models/note.dart';
import '../services/api_service.dart';

class NotesProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();
  List<Note> _notes = [];
  bool _isLoading = false;
  String? _error;

  List<Note> get notes => _notes;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchNotes({String? search, bool? isArchived, String? category}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _notes = await _apiService.getNotes(
        search: search,
        isArchived: isArchived,
        category: category,
      );
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> createNote(String title, String content, {String? color, String? category}) async {
    try {
      await _apiService.createNote(title, content, color: color, category: category);
      await fetchNotes(); // Refresh list
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updateNote(String id, {String? title, String? content, String? color, bool? isArchived, String? category}) async {
    try {
      await _apiService.updateNote(id, title: title, content: content, color: color, isArchived: isArchived, category: category);
      await fetchNotes(); // Refresh list
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deleteNote(String id) async {
    try {
      await _apiService.deleteNote(id);
      await fetchNotes(); // Refresh list
    } catch (e) {
      rethrow;
    }
  }
}
