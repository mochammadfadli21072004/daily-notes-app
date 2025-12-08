import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/note.dart';
import '../providers/notes_provider.dart';
import 'note_editor_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Filters
  String _searchQuery = '';
  String? _selectedCategory;
  bool _showArchived = false;
  Timer? _debounce;
  final TextEditingController _searchController = TextEditingController();

  final List<String> _categories = ['Work', 'Personal', 'Ideas', 'To-Do'];

  @override
  void initState() {
    super.initState();
    // Fetch notes on first load
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchNotes();
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _fetchNotes() {
    context.read<NotesProvider>().fetchNotes(
          search: _searchQuery,
          isArchived: _showArchived,
          category: _selectedCategory,
        );
  }

  void _onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      if (mounted) {
        setState(() {
          _searchQuery = query;
        });
        _fetchNotes();
      }
    });
  }

  Future<void> _navigateToEditor({Note? note}) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => NoteEditorScreen(note: note)),
    );
    // Provider updates automatically if changes were made via provider methods
    // But if we want to ensure list is fresh (e.g. if editor didn't use provider):
    if (mounted) _fetchNotes(); 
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
    return Scaffold(
      body: Consumer<NotesProvider>(
        builder: (context, notesProvider, child) {
          final notes = notesProvider.notes;
          final isLoading = notesProvider.isLoading;
          final error = notesProvider.error;

          return CustomScrollView(
            slivers: [
              SliverAppBar(
                title: const Text('Daily Notes'),
                centerTitle: true,
                floating: true,
                snap: true,
                actions: [
                  PopupMenuButton<bool>(
                    icon: const Icon(Icons.more_vert),
                    onSelected: (value) {
                      setState(() {
                        _showArchived = value;
                        _selectedCategory = null; 
                      });
                      _fetchNotes();
                    },
                    itemBuilder: (context) => [
                      CheckedPopupMenuItem(
                        checked: !_showArchived,
                        value: false,
                        child: const Text('Active Notes'),
                      ),
                      CheckedPopupMenuItem(
                        checked: _showArchived,
                        value: true,
                        child: const Text('Archived Notes'),
                      ),
                    ],
                  ),
                ],
                bottom: PreferredSize(
                  preferredSize: const Size.fromHeight(100),
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        child: TextField(
                          controller: _searchController,
                          onChanged: _onSearchChanged,
                          decoration: InputDecoration(
                            hintText: 'Search notes...',
                            prefixIcon: const Icon(Icons.search),
                            filled: true,
                            fillColor: Theme.of(context).colorScheme.surfaceContainerHighest,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(30),
                              borderSide: BorderSide.none,
                            ),
                            contentPadding: const EdgeInsets.symmetric(vertical: 0),
                          ),
                        ),
                      ),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        child: Row(
                          children: [
                            FilterChip(
                              label: const Text('All'),
                              selected: _selectedCategory == null,
                              onSelected: (selected) {
                                setState(() => _selectedCategory = null);
                                _fetchNotes();
                              },
                            ),
                            const SizedBox(width: 8),
                            ..._categories.map((category) => Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: FilterChip(
                                label: Text(category),
                                selected: _selectedCategory == category,
                                onSelected: (selected) {
                                  setState(() => _selectedCategory = selected ? category : null);
                                  _fetchNotes();
                                },
                              ),
                            )),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (isLoading)
                const SliverFillRemaining(
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (error != null)
                SliverFillRemaining(
                  child: Center(child: Text('Error: $error')),
                )
              else if (notes.isEmpty)
                SliverFillRemaining(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          _showArchived ? Icons.archive_outlined : Icons.note_outlined,
                          size: 64,
                          color: Colors.grey,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          _showArchived
                              ? 'No archived notes'
                              : _searchQuery.isNotEmpty
                                  ? 'No search results'
                                  : 'No notes yet',
                          style: TextStyle(color: Colors.grey.shade600),
                        ),
                      ],
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.all(12),
                  sliver: SliverMasonryGrid.count(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childCount: notes.length,
                    itemBuilder: (context, index) {
                      final note = notes[index];
                      final color = _parseColor(note.color);
                      final textColor = ThemeData.estimateBrightnessForColor(color) == Brightness.dark
                          ? Colors.white
                          : Colors.black87;

                      return GestureDetector(
                        onTap: () => _navigateToEditor(note: note),
                        child: Hero(
                          tag: 'note_${note.id}',
                          child: Card(
                            color: color,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                              side: BorderSide(
                                color: Colors.black.withAlpha(20),
                                width: 0.5,
                              ),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (note.category != null)
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                      margin: const EdgeInsets.only(bottom: 8),
                                      decoration: BoxDecoration(
                                        color: Colors.black.withAlpha(20),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        note.category!,
                                        style: TextStyle(
                                          fontSize: 10,
                                          color: textColor.withAlpha(200),
                                        ),
                                      ),
                                    ),
                                  Text(
                                    note.title,
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                      color: textColor,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    note.content,
                                    maxLines: 6,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(color: textColor.withAlpha(200)),
                                  ),
                                  const SizedBox(height: 16),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        DateFormat.MMMd().format(note.updatedAt),
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: textColor.withAlpha(150),
                                        ),
                                      ),
                                      if (note.isArchived)
                                        Icon(Icons.archive, size: 16, color: textColor.withAlpha(150)),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _navigateToEditor(),
        child: const Icon(Icons.add),
      ),
    );
  }
}
