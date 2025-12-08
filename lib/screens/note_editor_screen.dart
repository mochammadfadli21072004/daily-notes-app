import 'package:flutter/material.dart';
import '../models/note.dart';
import '../services/api_service.dart';

class NoteEditorScreen extends StatefulWidget {
  final Note? note;

  const NoteEditorScreen({super.key, this.note});

  @override
  State<NoteEditorScreen> createState() => _NoteEditorScreenState();
}

class _NoteEditorScreenState extends State<NoteEditorScreen> {
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  final _categoryController = TextEditingController();
  final _apiService = ApiService();
  
  bool _isLoading = false;
  String _selectedColor = '0xFFFFFFFF';
  bool _isArchived = false;

  final List<String> _colors = [
    '0xFFFFFFFF', // White
    '0xFFFFE0E0', // Light Red
    '0xFFE0F2F1', // Light Teal
    '0xFFFFF9C4', // Light Yellow
    '0xFFE1BEE7', // Light Purple
    '0xFFBBDEFB', // Light Blue
    '0xFFF8BBD0', // Pink
    '0xFFDCEDC8', // Light Green
  ];

  @override
  void initState() {
    super.initState();
    if (widget.note != null) {
      _titleController.text = widget.note!.title;
      _contentController.text = widget.note!.content;
      _categoryController.text = widget.note!.category ?? '';
      _selectedColor = widget.note!.color;
      _isArchived = widget.note!.isArchived;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    _categoryController.dispose();
    super.dispose();
  }

  Future<void> _saveNote() async {
    final title = _titleController.text.trim();
    final content = _contentController.text.trim();
    final category = _categoryController.text.trim().isEmpty ? null : _categoryController.text.trim();

    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Title cannot be empty')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      if (widget.note == null) {
        await _apiService.createNote(
          title, 
          content, 
          color: _selectedColor,
          category: category,
        );
      } else {
        await _apiService.updateNote(
          widget.note!.id, 
          title: title, 
          content: content,
          color: _selectedColor,
          category: category,
          isArchived: _isArchived,
        );
      }
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error saving note: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _deleteNote() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Note?'),
        content: const Text('This action cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() => _isLoading = true);
    try {
      await _apiService.deleteNote(widget.note!.id);
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Color _parseColor(String colorStr) {
    try {
      return Color(int.parse(colorStr));
    } catch (_) {
      return Colors.white;
    }
  }

  @override
  Widget build(BuildContext context) {
    // Determine text color for AppBar based on selected background
    final bgColor = _parseColor(_selectedColor);
    final isDarkBg = ThemeData.estimateBrightnessForColor(bgColor) == Brightness.dark;
    final fgColor = isDarkBg ? Colors.white : Colors.black87;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: fgColor,
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(_isArchived ? Icons.unarchive : Icons.archive_outlined),
            tooltip: _isArchived ? 'Unarchive' : 'Archive',
            onPressed: () {
              setState(() {
                _isArchived = !_isArchived;
              });
              if (widget.note != null) _saveNote(); // Auto-save status change if existing
            },
          ),
          if (widget.note != null)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: _isLoading ? null : _deleteNote,
            ),
          IconButton(
            icon: const Icon(Icons.check),
            onPressed: _isLoading ? null : _saveNote,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    controller: _titleController,
                    decoration: InputDecoration(
                      hintText: 'Title',
                      border: InputBorder.none,
                      hintStyle: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: fgColor.withAlpha(150)),
                    ),
                    style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: fgColor),
                    maxLines: null,
                  ),
                  const SizedBox(height: 8),
                  // Category Input
                  TextField(
                    controller: _categoryController,
                    decoration: InputDecoration(
                      hintText: 'Category (e.g. Work)',
                      prefixIcon: Icon(Icons.label_outline, size: 18, color: fgColor.withAlpha(150)),
                      border: InputBorder.none,
                      hintStyle: TextStyle(color: fgColor.withAlpha(128), fontSize: 14),
                    ),
                    style: TextStyle(color: fgColor.withAlpha(200), fontSize: 14),
                  ),
                  const Divider(),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _contentController,
                    decoration: InputDecoration(
                      hintText: 'Note content...',
                      border: InputBorder.none,
                      hintStyle: TextStyle(color: fgColor.withAlpha(150)),
                    ),
                    style: TextStyle(fontSize: 16, height: 1.5, color: fgColor),
                    maxLines: null,
                  ),
                ],
              ),
            ),
      bottomNavigationBar: Container(
        height: 60,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        color: Colors.black.withAlpha(10),
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: _colors.length,
          separatorBuilder: (_, __) => const SizedBox(width: 12),
          itemBuilder: (context, index) {
            final colorStr = _colors[index];
            final color = _parseColor(colorStr);
            final isSelected = _selectedColor == colorStr;
            return GestureDetector(
              onTap: () => setState(() => _selectedColor = colorStr),
              child: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isSelected ? fgColor : Colors.grey.withAlpha(50),
                    width: isSelected ? 2 : 1,
                  ),
                  boxShadow: [
                    if (isSelected)
                      BoxShadow(
                        color: Colors.black.withAlpha(30),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                  ],
                ),
                child: isSelected ? Icon(Icons.check, size: 20, color: isDarkBg ? Colors.white : Colors.black) : null,
              ),
            );
          },
        ),
      ),
    );
  }
}
