import 'package:flutter/cupertino.dart';
import 'package:auto_route/auto_route.dart';
import 'package:provider/provider.dart';
import '../../database/database.dart';
import '../../providers/database_provider.dart';
import '../../router/app_router.dart';
import 'package:drift/drift.dart' as drift;

@RoutePage()
class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        middle: const Text('Notes'),
        trailing: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: _addNote,
          child: const Icon(CupertinoIcons.add),
        ),
        backgroundColor: CupertinoColors.black,
      ),
      child: SafeArea(
        child: Consumer<DatabaseProvider>(
          builder: (context, databaseProvider, child) {
            return StreamBuilder<List<Note>>(
              stream: databaseProvider.database.watchAllNotes(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CupertinoActivityIndicator(),
                  );
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          CupertinoIcons.exclamationmark_triangle,
                          size: 60,
                          color: CupertinoColors.systemRed,
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Error loading notes',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: CupertinoColors.white,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Please try again later',
                          style: TextStyle(
                            color: CupertinoColors.systemGrey,
                          ),
                        ),
                        const SizedBox(height: 16),
                        CupertinoButton.filled(
                          onPressed: () => setState(() {}),
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  );
                }

                final notes = snapshot.data ?? [];

                if (notes.isEmpty) {
                  return _buildEmptyState();
                }

                // Sort notes by creation date (newest first)
                notes.sort((a, b) => b.createdAt.compareTo(a.createdAt));

                return ListView.builder(
                  padding: const EdgeInsets.all(16.0),
                  itemCount: notes.length,
                  itemBuilder: (context, index) {
                    final note = notes[index];
                    return SwipeableNoteCard(
                      note: note,
                      onEdit: () => _editNote(note),
                      onDelete: () => _deleteNote(note),
                      onTap: () => _openNoteDetail(note),
                    );
                  },
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            CupertinoIcons.doc_text,
            size: 80,
            color:  CupertinoColors.systemGrey3,
          ),
          const SizedBox(height: 16),
          const Text(
            'You don\'t have any notes yet',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: CupertinoColors.white,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Create your first note with important tips\nand reminders',
            style: TextStyle(
              color: CupertinoColors.systemGrey,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          CupertinoButton.filled(
            onPressed: _addNote,
            child: const Text('Create Note'),
          ),
        ],
      ),
    );
  }

  void _addNote() {
    _showNoteDialog();
  }

  void _editNote(Note note) {
    _showNoteDialog(note: note);
  }

  void _deleteNote(Note note) {
    _showDeleteConfirmation(note);
  }

  void _openNoteDetail(Note note) {
    context.router.push(NoteDetailRoute(id: note.id));
  }

  void _showNoteDialog({Note? note}) {
    final titleController = TextEditingController(text: note?.title ?? '');
    final contentController = TextEditingController(text: note?.content ?? '');

    showCupertinoDialog(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: Text(note == null ? 'New Note' : 'Edit Note'),
        content: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CupertinoTextField(
                controller: titleController,
                placeholder: 'Note title',
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  border: Border.all(color: CupertinoColors.systemGrey4),
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              const SizedBox(height: 12),
              CupertinoTextField(
                controller: contentController,
                placeholder: 'Note content...',
                maxLines: 5,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  border: Border.all(color: CupertinoColors.systemGrey4),
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ],
          ),
        ),
        actions: [
          CupertinoDialogAction(
            child: const Text('Cancel'),
            onPressed: () {
              titleController.dispose();
              contentController.dispose();
              Navigator.of(context).pop();
            },
          ),
          CupertinoDialogAction(
            child: Text(note == null ? 'Save' : 'Update'),
            onPressed: () async {
              // Validate required fields
              if (titleController.text.trim().isEmpty) {
                _showErrorDialog('Please enter the note title.');
                return;
              }
              
              if (contentController.text.trim().isEmpty) {
                _showErrorDialog('Please enter the note content.');
                return;
              }

              try {
                final db = context.read<DatabaseProvider>().database;
                
                if (note == null) {
                  // Add new note
                  final newNote = NotesCompanion(
                    title: drift.Value(titleController.text.trim()),
                    content: drift.Value(contentController.text.trim()),
                  );

                  await db.insertNote(newNote);
                } else {
                  // Update existing note
                  final updatedNote = Note(
                    id: note.id,
                    title: titleController.text.trim(),
                    content: contentController.text.trim(),
                    createdAt: note.createdAt,
                    updatedAt: DateTime.now(),
                  );

                  await db.updateNote(updatedNote);
                }
                
                // Clean up controllers
                titleController.dispose();
                contentController.dispose();
                
                                  if (mounted) {
                    Navigator.of(context).pop();
                  }
              } catch (e) {
                _showErrorDialog('Failed to save note. Please try again.');
              }
            },
          ),
        ],
      ),
    );
  }

  void _showErrorDialog(String message) {
    showCupertinoDialog(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: const Text('Error'),
        content: Text(message),
        actions: [
          CupertinoDialogAction(
            child: const Text('OK'),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirmation(Note note) {
    showCupertinoDialog(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: const Text(
          'Delete Note',
          style: TextStyle(color: CupertinoColors.white),
        ),
        content: Text(
          'Are you sure you want to delete "${note.title}"? This action cannot be undone.',
          style: TextStyle(color: CupertinoColors.systemGrey),
        ),
        actions: [
          CupertinoDialogAction(
            child: const Text(
              'Cancel',
              style: TextStyle(color: CupertinoColors.activeBlue),
            ),
            onPressed: () => Navigator.of(context).pop(),
          ),
          CupertinoDialogAction(
            isDestructiveAction: true,
            child: const Text(
              'Delete',
              style: TextStyle(color: CupertinoColors.systemRed),
            ),
            onPressed: () async {
              try {
                final db = context.read<DatabaseProvider>().database;
                await db.deleteNote(note.id);
                
                if (mounted) {
                  Navigator.of(context).pop();
                }
              } catch (e) {
                Navigator.of(context).pop();
                _showErrorDialog('Failed to delete note. Please try again.');
              }
            },
          ),
        ],
      ),
    );
  }
}

class SwipeableNoteCard extends StatefulWidget {
  final Note note;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onTap;

  const SwipeableNoteCard({
    super.key,
    required this.note,
    required this.onEdit,
    required this.onDelete,
    required this.onTap,
  });

  @override
  State<SwipeableNoteCard> createState() => _SwipeableNoteCardState();
}

class _SwipeableNoteCardState extends State<SwipeableNoteCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  double _dragDistance = 0.0;
  static const double _deleteThreshold = 80.0;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _onDragUpdate(DragUpdateDetails details) {
    if (!mounted) return;
    
    setState(() {
      _dragDistance += details.delta.dx;
      if (_dragDistance < 0) {
        _dragDistance = 0;
      }
      if (_dragDistance > _deleteThreshold) {
        _dragDistance = _deleteThreshold;
      }
    });
  }

  void _onDragEnd(DragEndDetails details) {
    if (!mounted) return;
    
    if (_dragDistance > _deleteThreshold / 2) {
      // Show delete confirmation if swipe was far enough
      widget.onDelete();
    }
    
    // Always reset position when drag ends
    setState(() {
      _dragDistance = 0.0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onHorizontalDragUpdate: _onDragUpdate,
      onHorizontalDragEnd: _onDragEnd,
      child: Stack(
        children: [
          // Delete background
          Positioned.fill(
            child: Container(
              margin: const EdgeInsets.only(bottom: 16.0),
              decoration: BoxDecoration(
                color: CupertinoColors.black,
                borderRadius: BorderRadius.circular(12.0),
              ),
              child: const Center(
                child: Icon(
                  CupertinoIcons.trash,
                  color: CupertinoColors.white,
                  size: 30,
                ),
              ),
            ),
          ),
          // Note card
          Transform.translate(
            offset: Offset(_dragDistance, 0),
            child: Container(
              margin: const EdgeInsets.only(bottom: 16.0),
              decoration: BoxDecoration(
                color: CupertinoColors.black,
                borderRadius: BorderRadius.circular(12.0),
                border: Border.all(
                  color: CupertinoColors.systemGrey6,
                  width: 0.5,
                ),
              ),
              child: CupertinoButton(
                padding: const EdgeInsets.all(16.0),
                onPressed: widget.onTap,
                child: Row(
                  children: [
                    // Note icon
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: CupertinoColors.systemGrey6,
                        borderRadius: BorderRadius.circular(20.0),
                      ),
                      child: const Icon(
                        CupertinoIcons.doc_text,
                        color: CupertinoColors.activeBlue,
                        size: 20,
                      ),
                    ),
                    
                    const SizedBox(width: 16.0),
                    
                    // Note info
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.note.title,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: CupertinoColors.white,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            widget.note.content,
                            style: const TextStyle(
                              fontSize: 14,
                              color: CupertinoColors.systemGrey,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    
                    // Edit button
                    CupertinoButton(
                      padding: EdgeInsets.zero,
                      onPressed: widget.onEdit,
                      child: const Icon(
                        CupertinoIcons.pencil,
                        color: CupertinoColors.activeBlue,
                        size: 16,
                      ),
                    ),
                    
                    const SizedBox(width: 8),
                    
                    // Arrow
                    const Icon(
                      CupertinoIcons.chevron_right,
                      color: CupertinoColors.systemGrey3,
                      size: 16,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
