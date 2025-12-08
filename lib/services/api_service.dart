import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/note.dart';

class ApiService {
  static const String baseUrl = 'http://10.0.2.2:3000/notes';

  Future<List<Note>> getNotes({String? search, bool? isArchived, String? category}) async {
    final queryParams = <String, String>{};
    if (search != null && search.isNotEmpty) queryParams['search'] = search;
    if (isArchived != null) queryParams['isArchived'] = isArchived.toString();
    if (category != null && category.isNotEmpty) queryParams['category'] = category;

    final uri = Uri.parse(baseUrl).replace(queryParameters: queryParams);
    final response = await http.get(uri);

    if (response.statusCode == 200) {
      List<dynamic> body = jsonDecode(response.body);
      return body.map((dynamic item) => Note.fromJson(item)).toList();
    } else {
      throw Exception('Failed to load notes');
    }
  }

  Future<Note> createNote(String title, String content, {String? color, String? category}) async {
    final body = {
      'title': title,
      'content': content,
      if (color != null) 'color': color,
      if (category != null) 'category': category,
    };

    final response = await http.post(
      Uri.parse(baseUrl),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(body),
    );

    if (response.statusCode == 201) {
      return Note.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to create note: ${response.body}');
    }
  }

  Future<Note> updateNote(String id, {String? title, String? content, String? color, bool? isArchived, String? category}) async {
    final Map<String, dynamic> data = {};
    if (title != null) data['title'] = title;
    if (content != null) data['content'] = content;
    if (color != null) data['color'] = color;
    if (isArchived != null) data['isArchived'] = isArchived;
    if (category != null) data['category'] = category;

    final response = await http.patch(
      Uri.parse('$baseUrl/$id'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(data),
    );

    if (response.statusCode == 200) {
      return Note.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to update note: ${response.body}');
    }
  }

  Future<void> deleteNote(String id) async {
    final response = await http.delete(Uri.parse('$baseUrl/$id'));

    if (response.statusCode != 200) {
      throw Exception('Failed to delete note');
    }
  }
}
