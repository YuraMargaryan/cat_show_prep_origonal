import 'package:flutter/cupertino.dart';
import 'package:auto_route/auto_route.dart';
import 'package:provider/provider.dart';
import 'package:drift/drift.dart' as drift;
import '../../database/database.dart';
import '../../providers/database_provider.dart';
import '../../router/app_router.dart';
import '../../providers/notification_service.dart';

@RoutePage()
class ShowsScreen extends StatefulWidget {
  const ShowsScreen({super.key});

  @override
  State<ShowsScreen> createState() => _ShowsScreenState();
}

class _ShowsScreenState extends State<ShowsScreen> {
  DateTime _selectedDate = DateTime.now().add(const Duration(days: 1));
  bool _hasReminder = false;
  DateTime _reminderDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    // Set reminder to 1 hour before show date, but ensure it's in the future
    final now = DateTime.now();
    _reminderDate = _selectedDate.subtract(const Duration(seconds: 5));
    if (_reminderDate.isBefore(now)) {
      _reminderDate = now.add(const Duration(minutes: 5));
    }
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        middle: const Text('Shows'),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CupertinoButton(
              padding: EdgeInsets.zero,
              onPressed: () async {
                // Test notification
                final testTime = DateTime.now().add(const Duration(seconds: 5));
                print('Scheduling test notification for: $testTime');
                await NotificationService().scheduleNotification(
                  id: 999,
                  title: 'Test Notification',
                  body: 'This is a test notification',
                  scheduledAt: testTime,
                );
                print('Test notification scheduled for 5 seconds from now');
              },
              child: const Icon(CupertinoIcons.bell, size: 20),
            ),
            const SizedBox(width: 8),
            CupertinoButton(
              padding: EdgeInsets.zero,
              onPressed: _addShow,
              child: const Icon(CupertinoIcons.add),
            ),
          ],
        ),
        backgroundColor: CupertinoColors.black,
      ),
      child: SafeArea(
        child: Consumer<DatabaseProvider>(
          builder: (context, databaseProvider, child) {
            return StreamBuilder<List<Show>>(
              stream: databaseProvider.database.watchAllShows(),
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

                final shows = snapshot.data ?? [];

                if (shows.isEmpty) {
                  return _buildEmptyState();
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16.0),
                  itemCount: shows.length,
                  itemBuilder: (context, index) {
                    final show = shows[index];
                    return SwipeableShowCard(
                      show: show,
                      onEdit: () => _editShow(show),
                      onDelete: () => _deleteShow(show),
                      onTap: () => _openShowDetail(show),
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
            CupertinoIcons.calendar,
            size: 80,
            color: CupertinoColors.systemGrey3,
          ),
          const SizedBox(height: 16),
          const Text(
            'You don\'t have any shows yet',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: CupertinoColors.white,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Add your first show to get started',
            style: TextStyle(
              color: CupertinoColors.systemGrey,
            ),
          ),
          const SizedBox(height: 24),
          CupertinoButton.filled(
            onPressed:  _addShow,
            child: const Text('Create Shows'),
          ),
        ],
      ),
    );
  }

  void _addShow() {
    _showAddShowDialog();
  }

  void _editShow(Show show) {
    _showEditShowDialog(show);
  }

  void _deleteShow(Show show) {
    _showDeleteConfirmation(show);
  }

  void _openShowDetail(Show show) {
    context.router.push(ShowDetailRoute(id: show.id));
  }

  void _showAddShowDialog() {
    final nameController = TextEditingController();
    final locationController = TextEditingController();
    final descriptionController = TextEditingController();
    DateTime selectedDate = _selectedDate;
    bool hasReminder = _hasReminder;
    // Set reminder to 1 hour from now by default
    final now = DateTime.now();
    DateTime reminderDate = now.add(const Duration(seconds: 5));

    showCupertinoDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => CupertinoAlertDialog(
          title: const Text('Show Information'),
          content: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CupertinoTextField(
                  controller: nameController,
                  placeholder: 'Show name',
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                ),
                const SizedBox(height: 8),
                CupertinoTextField(
                  controller: locationController,
                  placeholder: 'Venue',
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                ),
                const SizedBox(height: 8),
                CupertinoTextField(
                  controller: descriptionController,
                  placeholder: 'Description (optional)',
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                ),
                const SizedBox(height: 16),
                
                // Current time info
                Text(
                  'Current time: ${_formatDate(DateTime.now())}',
                  style: const TextStyle(
                    color: CupertinoColors.systemGrey,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 8),
                
                // Date picker
                CupertinoButton(
                  onPressed: () async {
                    final date = await showCupertinoDatePicker(
                      context: context,
                      initialDateTime: selectedDate,
                      minimumDate: DateTime.now(),
                      maximumDate: DateTime.now().add(const Duration(days: 365)),
                    );
                    if (date != null) {
                      setState(() {
                        selectedDate = date;
                        // Update reminder date if it's now in the past
                        if (hasReminder && reminderDate.isAfter(date)) {
                          reminderDate = date.subtract(const Duration(hours: 1));
                          // Ensure reminder is still in the future
                          final now = DateTime.now();
                          if (reminderDate.isBefore(now)) {
                            reminderDate = now.add(const Duration(minutes: 5));
                          }
                        }
                      });
                    }
                  },
                  child: Text('Date: ${_formatDate(selectedDate)}'),
                ),
                
                // Reminder toggle
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Reminder'),
                    CupertinoSwitch(
                      value: hasReminder,
                      onChanged: (value) {
                        setState(() {
                          hasReminder = value;
                          if (value) {
                            // Auto-update reminder time to selected time when turning on
                            reminderDate = selectedDate.subtract(const Duration(seconds: 5));
                          } else {
                            // Reset reminder date when turning off
                            reminderDate = selectedDate.subtract(const Duration(seconds: 5));
                          }
                        });
                      },
                    ),
                  ],
                ),
                
                // Reminder date picker (only show if reminder is enabled)
                if (hasReminder) ...[
                  const SizedBox(height: 16),
                  CupertinoButton(
                    onPressed: () async {
                      // Show time picker for reminder - use current reminder time
                      final now = DateTime.now();
                      
                      final newReminderDate = await showCupertinoDatePicker(
                        context: context,
                        initialDateTime: reminderDate,
                        minimumDate: now,
                        maximumDate: now.add(const Duration(hours: 24)),
                      );
                      if (newReminderDate != null) {
                        setState(() {
                          reminderDate = newReminderDate;
                          print('Reminder date selected: $reminderDate');
                          print('Current time: ${DateTime.now()}');
                          print('Is reminder in future: ${reminderDate.isAfter(DateTime.now())}');
                        });
                      }
                    },
                    child: Text('Reminder date: ${_formatDate(reminderDate)}'),
                  ),
                ],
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
                // Validate required fields
                if (nameController.text.trim().isEmpty) {
                  showCupertinoDialog(
                    context: context,
                    builder: (context) => CupertinoAlertDialog(
                      title: const Text('Missing Information'),
                      content: const Text('Please enter the show name.'),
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
                
                if (locationController.text.trim().isEmpty) {
                  showCupertinoDialog(
                    context: context,
                    builder: (context) => CupertinoAlertDialog(
                      title: const Text('Missing Information'),
                      content: const Text('Please enter the venue location.'),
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
                final newShow = ShowsCompanion(
                  name: drift.Value(nameController.text.trim()),
                  location: drift.Value(locationController.text.trim()),
                  date: drift.Value(selectedDate),
                  hasReminder: drift.Value(hasReminder),
                  reminderDate: drift.Value(hasReminder ? reminderDate : null),
                  description: drift.Value(descriptionController.text.trim().isEmpty
                      ? null
                      : descriptionController.text.trim()),
                );

                final newId = await db.insertShow(newShow);

                if (hasReminder) {
                  // Ensure reminder is set for today if it's in the past
                  final now = DateTime.now();
                  DateTime adjustedReminderDate = reminderDate;
                  
                  // If reminder date is in the past, set it to 5 seconds from now
                  if (reminderDate.isBefore(now)) {
                    adjustedReminderDate = now.add(const Duration(seconds: 5));
                    print('Reminder was in the past, adjusted to: $adjustedReminderDate');
                  }
                  
                  print('Scheduling notification for show $newId at $adjustedReminderDate');
                  await NotificationService().scheduleNotification(
                    id: newId,
                    title: 'Show reminder',
                    body: '${nameController.text.trim()} at ${locationController.text.trim()}',
                    scheduledAt: adjustedReminderDate,
                  );
                  print('Notification scheduled successfully');
                } else {
                  print('Not scheduling notification - hasReminder: $hasReminder');
                }
                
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

  void _showEditShowDialog(Show show) {
    final nameController = TextEditingController(text: show.name);
    final locationController = TextEditingController(text: show.location);
    final descriptionController = TextEditingController(text: show.description ?? '');
    DateTime selectedDate = show.date;
    bool hasReminder = show.hasReminder;
    // Set reminder to 1 hour from now if no existing reminder, or use existing reminder
    final now = DateTime.now();
    DateTime reminderDate = show.reminderDate ?? now.add(const Duration(seconds: 5));

    showCupertinoDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => CupertinoAlertDialog(
          title: const Text('Edit Show'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CupertinoTextField(
                controller: nameController,
                placeholder: 'Show name',
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
              const SizedBox(height: 8),
              CupertinoTextField(
                controller: locationController,
                placeholder: 'Venue',
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
              const SizedBox(height: 8),
              CupertinoTextField(
                controller: descriptionController,
                placeholder: 'Description (optional)',
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
              const SizedBox(height: 16),
              
              // Date picker
              CupertinoButton(
                onPressed: () async {
                  final date = await showCupertinoDatePicker(
                    context: context,
                    initialDateTime: selectedDate,
                    minimumDate: DateTime.now(),
                    maximumDate: DateTime.now().add(const Duration(days: 365)),
                  );
                  if (date != null) {
                    setState(() {
                      selectedDate = date;
                      if (hasReminder && reminderDate.isAfter(date)) {
                        reminderDate = date.subtract(const Duration(hours: 1));
                      }
                    });
                  }
                },
                child: Text('Date: ${_formatDate(selectedDate)}'),
              ),
              
              // Reminder toggle
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Reminder'),
                  CupertinoSwitch(
                    value: hasReminder,
                                         onChanged: (value) {
                       setState(() {
                         hasReminder = value;
                         if (value) {
                           // Auto-update reminder time to selected time when turning on
                           reminderDate = selectedDate.subtract(const Duration(seconds: 5));
                         } else {
                           reminderDate = selectedDate.subtract(const Duration(seconds: 5));
                         }
                       });
                     },
                  ),
                ],
              ),
              
              // Reminder date picker (only show if reminder is enabled)
              if (hasReminder) ...[
                const SizedBox(height: 16),
                CupertinoButton(
                  onPressed: () async {
                    // Show time picker for reminder - use current reminder time
                    final now = DateTime.now();
                    
                    
                    final newReminderDate = await showCupertinoDatePicker(
                      context: context,
                      initialDateTime: reminderDate,
                      minimumDate: now,
                      maximumDate: now.add(const Duration(hours: 24)),
                    );
                    if (newReminderDate != null) {
                      setState(() {
                        reminderDate = newReminderDate;
                        print('Edit - Reminder date selected: $reminderDate');
                        print('Edit - Current time: ${DateTime.now()}');
                        print('Edit - Is reminder in future: ${reminderDate.isAfter(DateTime.now())}');
                      
                      });
                    }
                  },
                  child: Text('Reminder date: ${_formatDate(reminderDate)}'
                  ),
                ),
              ],
            ],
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
                    locationController.text.trim().isNotEmpty) {
                  final db = context.read<DatabaseProvider>().database;
                  final updatedShow = Show(
                    id: show.id,
                    name: nameController.text.trim(),
                    location: locationController.text.trim(),
                    date: selectedDate,
                    hasReminder: hasReminder,
                    reminderDate: hasReminder ? reminderDate : null,
                    description: descriptionController.text.trim().isEmpty
                        ? null
                        : descriptionController.text.trim(),
                    createdAt: show.createdAt,
                    updatedAt: DateTime.now(),
                  );

                  await db.updateShow(updatedShow);

                  // Cancel previous notification
                  await NotificationService().cancelNotification(show.id);

                  if (hasReminder) {
                    print('Scheduling notification for show ${show.id} at $reminderDate');
                    await NotificationService().scheduleNotification(
                      id: show.id,
                      title: 'Show reminder',
                      body: '${nameController.text.trim()} at ${locationController.text.trim()}',
                      scheduledAt: reminderDate,
                    );
                    print('Notification scheduled successfully');
                  } else {
                    print('Not scheduling notification - hasReminder: $hasReminder');
                  }
                  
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

  void _showDeleteConfirmation(Show show) {
    showCupertinoDialog(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: const Text(
          'Delete Show',
          style: TextStyle(color: CupertinoColors.white),
        ),
        content: Text(
          'Are you sure you want to delete "${show.name}"? This action cannot be undone.',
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
              await db.deleteShow(show.id);
              await NotificationService().cancelNotification(show.id);
              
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

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(const Duration(days: 1));
    final showDate = DateTime(date.year, date.month, date.day);

    if (showDate == today) {
      return 'Today, ${_formatTime(date)}';
    } else if (showDate == tomorrow) {
      return 'Tomorrow, ${_formatTime(date)}';
    } else {
      return '${date.day}.${date.month.toString().padLeft(2, '0')}.${date.year}, ${_formatTime(date)}';
    }
  }

  String _formatTime(DateTime date) {
    return '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }

  Future<DateTime?> showCupertinoDatePicker({
    required BuildContext context,
    required DateTime initialDateTime,
    DateTime? minimumDate,
    DateTime? maximumDate,
  }) async {
    // Ensure initialDateTime is valid
    DateTime validInitialDateTime = initialDateTime;
    if (minimumDate != null && validInitialDateTime.isBefore(minimumDate)) {
      validInitialDateTime = minimumDate;
    }
    if (maximumDate != null && validInitialDateTime.isAfter(maximumDate)) {
      validInitialDateTime = maximumDate;
    }

    return showCupertinoModalPopup<DateTime>(
      context: context,
      builder: (context) => Container(
        height: 300,
        color: CupertinoColors.black,
        child: Column(
          children: [
            Container(
              height: 50,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  CupertinoButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Cancel'),
                  ),
                  CupertinoButton(
                    onPressed: () => Navigator.of(context).pop(validInitialDateTime),
                    child: const Text('Done'),
                  ),
                ],
              ),
            ),
            Expanded(
              child: CupertinoDatePicker(
                mode: CupertinoDatePickerMode.dateAndTime,
                initialDateTime: validInitialDateTime,
                minimumDate: minimumDate,
                maximumDate: maximumDate,
                onDateTimeChanged: (date) {
                  validInitialDateTime = date;
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SwipeableShowCard extends StatefulWidget {
  final Show show;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onTap;

  const SwipeableShowCard({
    super.key,
    required this.show,
    required this.onEdit,
    required this.onDelete,
    required this.onTap,
  });

  @override
  State<SwipeableShowCard> createState() => _SwipeableShowCardState();
}

class _SwipeableShowCardState extends State<SwipeableShowCard>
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
          // Show card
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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.show.name,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                  color: CupertinoColors.white,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                widget.show.location,
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: CupertinoColors.systemGrey,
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
                    
                    const SizedBox(height: 12),
                    
                    Row(
                      children: [
                        Icon(
                          CupertinoIcons.calendar,
                          size: 16,
                          color: _getDateColor(widget.show.date),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _formatDate(widget.show.date),
                          style: TextStyle(
                            fontSize: 14,
                            color: _getDateColor(widget.show.date),
                            fontWeight: _isToday(widget.show.date) ? FontWeight.w600 : FontWeight.normal,
                          ),
                        ),
                        
                        const Spacer(),
                        
                        // Reminder indicator
                        if (widget.show.hasReminder)
                          Container(
                            padding: const EdgeInsets.all(4.0),
                            decoration: BoxDecoration(
                              color: CupertinoColors.systemOrange.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12.0),
                            ),
                            child: const Icon(
                              CupertinoIcons.bell,
                              color: CupertinoColors.systemOrange,
                              size: 16,
                            ),
                          ),
                      ],
                    ),
                    
                    // Description
                    if (widget.show.description != null && widget.show.description!.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 12.0),
                        child: Text(
                          widget.show.description!,
                          style: TextStyle(
                            fontSize: 14,
                            color: _isUpcoming(widget.show.date)
                                ? CupertinoColors.systemGrey
                                : CupertinoColors.systemGrey2,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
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

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(const Duration(days: 1));
    final showDate = DateTime(date.year, date.month, date.day);

    if (showDate == today) {
      return 'Today, ${_formatTime(date)}';
    } else if (showDate == tomorrow) {
      return 'Tomorrow, ${_formatTime(date)}';
    } else {
      return '${date.day}.${date.month.toString().padLeft(2, '0')}.${date.year}, ${_formatTime(date)}';
    }
  }

  String _formatTime(DateTime date) {
    return '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }

  bool _isToday(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final showDate = DateTime(date.year, date.month, date.day);
    return showDate == today;
  }

  bool _isUpcoming(DateTime date) {
    return date.isAfter(DateTime.now());
  }

  Color _getDateColor(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final showDate = DateTime(date.year, date.month, date.day);
    final isUpcoming = date.isAfter(now);

    if (showDate == today) {
      return CupertinoColors.activeBlue;
    } else if (isUpcoming) {
      return CupertinoColors.systemGrey;
    } else {
      return CupertinoColors.systemGrey2;
    }
  }
}
