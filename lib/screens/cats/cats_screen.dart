import 'dart:typed_data';
import 'package:flutter/cupertino.dart';
import 'package:auto_route/auto_route.dart';
import 'package:provider/provider.dart';
import 'package:drift/drift.dart' as drift;
import 'package:image_picker/image_picker.dart';
import '../../database/database.dart';
import '../../providers/database_provider.dart';
import '../../router/app_router.dart';

@RoutePage()
class CatsScreen extends StatefulWidget {
  const CatsScreen({super.key});

  @override
  State<CatsScreen> createState() => _CatsScreenState();
}

class _CatsScreenState extends State<CatsScreen> {
  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        middle: const Text('My Pets'),
        trailing: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: _addCat,
          child: const Icon(CupertinoIcons.add),
        ),
        backgroundColor: CupertinoColors.black,
      ),
      child: SafeArea(
        child: Consumer<DatabaseProvider>(
          builder: (context, databaseProvider, child) {
            return StreamBuilder<List<Cat>>(
              stream: databaseProvider.database.watchAllCats(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CupertinoActivityIndicator(),
                  );
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Text(
                      'Error: ${snapshot.error}',
                      style: const TextStyle(
                        color: CupertinoColors.systemRed,
                      ),
                    ),
                  );
                }

                final cats = snapshot.data ?? [];

                if (cats.isEmpty) {
                  return _buildEmptyState();
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16.0),
                  itemCount: cats.length,
                  itemBuilder: (context, index) {
                    final cat = cats[index];
                    return SwipeableCatCard(
                      cat: cat,
                      onEdit: () => _editCat(cat),
                      onDelete: () => _deleteCat(cat),
                      onTap: () => _openCatDetail(cat),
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
            CupertinoIcons.person_circle,
            size: 80,
            color: CupertinoColors.systemGrey3,
          ),
          const SizedBox(height: 16),
          const Text(
            'You don\'t have any pets yet',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: CupertinoColors.white,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Add your first pet to get started',
            style: TextStyle(
              color: CupertinoColors.systemGrey,
            ),
          ),
          const SizedBox(height: 24),
          CupertinoButton.filled(
            onPressed:  _addCat,
            child: const Text('Create Shows'),
          ),
        ],
      ),
    );
  }


  void _addCat() {
    _showAddCatDialog();
  }

  void _editCat(Cat cat) {
    _showEditCatDialog(cat);
  }

  void _deleteCat(Cat cat) {
    _showDeleteConfirmation(cat);
  }

  void _openCatDetail(Cat cat) {
    context.router.push(CatDetailRoute(id: cat.id));
  }

  void _showAddCatDialog() {
    final nameController = TextEditingController();
    final breedController = TextEditingController();
    final achievementsController = TextEditingController();
    final vaccinationsController = TextEditingController();
    Uint8List? selectedPhoto;

    showCupertinoDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => CupertinoAlertDialog(
          title: const Text('Add Pet'),
          content: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Photo section
                Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    color: CupertinoColors.black,
                    borderRadius: BorderRadius.circular(60),
                    border: Border.all(
                      color: CupertinoColors.systemGrey4,
                      width: 1,
                    ),
                  ),
                  child: selectedPhoto != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(58),
                          child: Image.memory(
                            selectedPhoto!,
                            fit: BoxFit.cover,
                            width: 116,
                            height: 116,
                          ),
                        )
                      : Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              CupertinoIcons.camera,
                              size: 40,
                              color: CupertinoColors.white,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Add Photo',
                              style: TextStyle(
                                fontSize: 12,
                                color: CupertinoColors.white,
                              ),
                            ),
                          ],
                        ),
                ),
                
                const SizedBox(height: 16),
                
                // Photo picker button
                CupertinoButton(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  color: CupertinoColors.activeBlue,
                  borderRadius: BorderRadius.circular(8),
                  onPressed: () async {
                    final ImagePicker picker = ImagePicker();
                    final XFile? image = await picker.pickImage(
                      source: ImageSource.gallery,
                      maxWidth: 300,
                      maxHeight: 300,
                      imageQuality: 80,
                    );
                    
                    if (image != null) {
                      final bytes = await image.readAsBytes();
                      setState(() {
                        selectedPhoto = bytes;
                      });
                    }
                  },
                  child: const Text(
                    'Select Photo',
                    style: TextStyle(color: CupertinoColors.white),
                  ),
                ),
                
                const SizedBox(height: 16),
                
                // Name field
                CupertinoTextField(
                  controller: nameController,
                  placeholder: 'Pet name',
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    border: Border.all(color: CupertinoColors.systemGrey4),
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                
                const SizedBox(height: 12),
                
                // Breed field
                CupertinoTextField(
                  controller: breedController,
                  placeholder: 'Breed',
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    border: Border.all(color: CupertinoColors.systemGrey4),
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                
                const SizedBox(height: 12),
                
                // Achievements field
                CupertinoTextField(
                  controller: achievementsController,
                  placeholder: 'Achievements (optional)',
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    border: Border.all(color: CupertinoColors.systemGrey4),
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                
                const SizedBox(height: 12),
                
                // Vaccinations field
                CupertinoTextField(
                  controller: vaccinationsController,
                  placeholder: 'Vaccinations (optional)',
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
              onPressed: () => Navigator.of(context).pop(),
            ),
            CupertinoDialogAction(
              child: const Text('Add'),
              onPressed: () async {
                // Validate required fields
                if (nameController.text.trim().isEmpty) {
                  showCupertinoDialog(
                    context: context,
                    builder: (context) => CupertinoAlertDialog(
                      title: const Text('Missing Information'),
                      content: const Text('Please enter the pet name.'),
                      actions: [
                        CupertinoDialogAction(
                          child: const Text('OK'),
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                      ],
                    ),
                  );
                  return;
                }
                
                if (breedController.text.trim().isEmpty) {
                  showCupertinoDialog(
                    context: context,
                    builder: (context) => CupertinoAlertDialog(
                      title: const Text('Missing Information'),
                      content: const Text('Please enter the pet breed.'),
                      actions: [
                        CupertinoDialogAction(
                          child: const Text('OK'),
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                      ],
                    ),
                  );
                  return;
                }
                  final db = context.read<DatabaseProvider>().database;
                  final newCat = CatsCompanion(
                    name: drift.Value(nameController.text.trim()),
                    breed: drift.Value(breedController.text.trim()),
                    photo: selectedPhoto != null ? drift.Value(selectedPhoto) : const drift.Value.absent(),
                    achievements: drift.Value(achievementsController.text.trim().isEmpty
                        ? null
                        : achievementsController.text.trim()),
                    vaccinations: drift.Value(vaccinationsController.text.trim().isEmpty
                        ? null
                        : vaccinationsController.text.trim()),
                  );

                  await db.insertCat(newCat);
                  
                  if (mounted) {
                    this.setState(() {});
                    Navigator.of(context).pop();
                  }
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showDeleteConfirmation(Cat cat) {
    showCupertinoDialog(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: const Text(
          'Delete Pet',
          style: TextStyle(color: CupertinoColors.white),
        ),
        content: Text(
          'Are you sure you want to delete "${cat.name}"? This action cannot be undone.',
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
              final db = context.read<DatabaseProvider>().database;
              await db.deleteCat(cat.id);
              
              if (mounted) {
                setState(() {});
                Navigator.of(context).pop();
              }
            },
          ),
        ],
      ),
    );
  }

  void _showEditCatDialog(Cat cat) {
    final nameController = TextEditingController(text: cat.name);
    final breedController = TextEditingController(text: cat.breed);
    final achievementsController = TextEditingController(text: cat.achievements ?? '');
    final vaccinationsController = TextEditingController(text: cat.vaccinations ?? '');
    Uint8List? selectedPhoto = cat.photo;

    showCupertinoDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => CupertinoAlertDialog(
          title: const Text('Edit Pet'),
          content: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Photo section
                Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    color: CupertinoColors.black,
                    borderRadius: BorderRadius.circular(60),
                    border: Border.all(
                      color: CupertinoColors.systemGrey4,
                      width: 1,
                    ),
                  ),
                  child: selectedPhoto != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(58),
                          child: Image.memory(
                            selectedPhoto!,
                            fit: BoxFit.cover,
                            width: 116,
                            height: 116,
                          ),
                        )
                      : Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              CupertinoIcons.camera,
                              size: 40,
                              color: CupertinoColors.white,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Add Photo',
                              style: TextStyle(
                                fontSize: 12,
                                color: CupertinoColors.white,
                              ),
                            ),
                          ],
                        ),
                ),
                
                const SizedBox(height: 16),
                
                // Photo picker button
                CupertinoButton(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  color: CupertinoColors.activeBlue,
                  borderRadius: BorderRadius.circular(8),
                  onPressed: () async {
                    final ImagePicker picker = ImagePicker();
                    final XFile? image = await picker.pickImage(
                      source: ImageSource.gallery,
                      maxWidth: 300,
                      maxHeight: 300,
                      imageQuality: 80,
                    );
                    
                    if (image != null) {
                      final bytes = await image.readAsBytes();
                      setState(() {
                        selectedPhoto = bytes;
                      });
                    }
                  },
                  child: const Text(
                    'Select Photo',
                    style: TextStyle(color: CupertinoColors.white),
                  ),
                ),
                
                const SizedBox(height: 16),
                
                // Name field
                CupertinoTextField(
                  controller: nameController,
                  placeholder: 'Pet name',
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    border: Border.all(color: CupertinoColors.systemGrey4),
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                
                const SizedBox(height: 12),
                
                // Breed field
                CupertinoTextField(
                  controller: breedController,
                  placeholder: 'Breed',
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    border: Border.all(color: CupertinoColors.systemGrey4),
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                
                const SizedBox(height: 12),
                
                // Achievements field
                CupertinoTextField(
                  controller: achievementsController,
                  placeholder: 'Achievements (optional)',
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    border: Border.all(color: CupertinoColors.systemGrey4),
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                
                const SizedBox(height: 12),
                
                // Vaccinations field
                CupertinoTextField(
                  controller: vaccinationsController,
                  placeholder: 'Vaccinations (optional)',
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
              onPressed: () => Navigator.of(context).pop(),
            ),
            CupertinoDialogAction(
              child: const Text('Save'),
              onPressed: () async {
                if (nameController.text.trim().isNotEmpty &&
                    breedController.text.trim().isNotEmpty) {
                  final db = context.read<DatabaseProvider>().database;
                  final updatedCat = Cat(
                    id: cat.id,
                    name: nameController.text.trim(),
                    breed: breedController.text.trim(),
                    photo: selectedPhoto,
                    achievements: achievementsController.text.trim().isEmpty
                        ? null
                        : achievementsController.text.trim(),
                    vaccinations: vaccinationsController.text.trim().isEmpty
                        ? null
                        : vaccinationsController.text.trim(),
                    createdAt: cat.createdAt,
                    updatedAt: DateTime.now(),
                  );

                  await db.updateCat(updatedCat);
                  
                  if (mounted) {
                    this.setState(() {});
                    Navigator.of(context).pop();
                  }
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}

class SwipeableCatCard extends StatefulWidget {
  final Cat cat;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onTap;

  const SwipeableCatCard({
    super.key,
    required this.cat,
    required this.onEdit,
    required this.onDelete,
    required this.onTap,
  });

  @override
  State<SwipeableCatCard> createState() => _SwipeableCatCardState();
}

class _SwipeableCatCardState extends State<SwipeableCatCard>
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
          // Cat card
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
                    // Cat photo
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: CupertinoColors.systemGrey6,
                        borderRadius: BorderRadius.circular(30.0),
                      ),
                      child: widget.cat.photo != null
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(30.0),
                              child: Image.memory(
                                widget.cat.photo!,
                                fit: BoxFit.cover,
                                width: 60,
                                height: 60,
                              ),
                            )
                          : const Icon(
                              CupertinoIcons.person_circle,
                              size: 30,
                              color: CupertinoColors.systemGrey3,
                            ),
                    ),
                    
                    const SizedBox(width: 16.0),
                    
                    // Cat info
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.cat.name,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: CupertinoColors.white,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            widget.cat.breed,
                            style: const TextStyle(
                              fontSize: 14,
                              color: CupertinoColors.systemGrey,
                            ),
                          ),
                          if (widget.cat.achievements != null && widget.cat.achievements!.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(top: 4.0),
                              child: Text(
                                'Achievements: ${widget.cat.achievements}',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: CupertinoColors.systemGrey2,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          if (widget.cat.vaccinations != null && widget.cat.vaccinations!.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(top: 4.0),
                              child: Text(
                                'Vaccinations: ${widget.cat.vaccinations}',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: CupertinoColors.systemGrey2,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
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
