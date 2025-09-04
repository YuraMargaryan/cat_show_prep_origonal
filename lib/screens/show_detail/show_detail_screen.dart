import 'package:flutter/cupertino.dart';
import 'package:auto_route/auto_route.dart';
import 'package:provider/provider.dart';
import '../../database/database.dart';
import '../../providers/database_provider.dart';

@RoutePage()
class ShowDetailScreen extends StatefulWidget {
  final int id;
  
  const ShowDetailScreen({
    super.key,
    @PathParam('id') required this.id,
  });

  @override
  State<ShowDetailScreen> createState() => _ShowDetailScreenState();
}

class _ShowDetailScreenState extends State<ShowDetailScreen> {
  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      navigationBar: const CupertinoNavigationBar(
        middle: Text('Show Details'),
        backgroundColor: CupertinoColors.black,
      ),
      child: SafeArea(
        child: Consumer<DatabaseProvider>(
          builder: (context, databaseProvider, child) {
            return FutureBuilder<Show?>(
              future: databaseProvider.database.getShowById(widget.id),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CupertinoActivityIndicator(),
                  );
                }

                if (snapshot.hasError || snapshot.data == null) {
                  return const Center(
                    child: Text(
                      'Show not found',
                      style: TextStyle(
                        color: CupertinoColors.systemRed,
                      ),
                    ),
                  );
                }

                final show = snapshot.data!;
                return _buildShowDetail(show);
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildShowDetail(Show show) {
    final now = DateTime.now();
    final isUpcoming = show.date.isAfter(now);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20.0),
            decoration: BoxDecoration(
              color:  CupertinoColors.activeBlue.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16.0),
              border: Border.all(
                color:  CupertinoColors.activeBlue
                    
              ),
            ),
            child: Column(
              children: [
                Icon(
                  CupertinoIcons.calendar,
                  size: 60,
                  color:  CupertinoColors.activeBlue
                ),
                const SizedBox(height: 16),
                Text(
                  show.name,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: isUpcoming
                        ? CupertinoColors.white
                        : CupertinoColors.systemGrey,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  show.location,
                  style: TextStyle(
                    fontSize: 16,
                    color: isUpcoming
                        ? CupertinoColors.systemGrey
                        : CupertinoColors.systemGrey2,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Text(
                  _formatDateTime(show.date),
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color:  CupertinoColors.activeBlue
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 24),
          
          // Description
          if (show.description != null && show.description!.isNotEmpty)
            _buildInfoSection('Description', [
              Text(
                show.description!,
                style: const TextStyle(
                  fontSize: 16,
                  color: CupertinoColors.white,
                  height: 1.5,
                ),
              ),
            ]),
          
          const SizedBox(height: 24),
          
          // Details
          _buildInfoSection('Details', [
            _buildInfoRow('Date and time', _formatDateTime(show.date)),
            _buildInfoRow('Venue', show.location),
            _buildInfoRow('Reminder', show.hasReminder ? 'Enabled' : 'Disabled'),
            if (show.reminderDate != null)
              _buildInfoRow('Reminder time', _formatDateTime(show.reminderDate!)),
          ]),
          
          const SizedBox(height: 24),
          
          // Dates
          _buildInfoSection('Information', [
            _buildInfoRow('Created', _formatDate(show.createdAt)),
            _buildInfoRow('Updated', _formatDate(show.updatedAt)),
          ]),
        ],
      ),
    );
  }

  Widget _buildInfoSection(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: CupertinoColors.white,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16.0),
          decoration: BoxDecoration(
            color: CupertinoColors.black,
            borderRadius: BorderRadius.circular(12.0),
          ),
          child: Column(
            children: children,
          ),
        ),
      ],
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: CupertinoColors.systemGrey,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                color: CupertinoColors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDateTime(DateTime date) {
    return '${date.day}.${date.month.toString().padLeft(2, '0')}.${date.year} at ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }

  String _formatDate(DateTime date) {
    return '${date.day}.${date.month.toString().padLeft(2, '0')}.${date.year}';
  }
}
