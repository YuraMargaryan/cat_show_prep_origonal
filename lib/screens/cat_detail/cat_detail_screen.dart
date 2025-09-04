import 'package:flutter/cupertino.dart';
import 'package:auto_route/auto_route.dart';
import 'package:provider/provider.dart';
import '../../database/database.dart';
import '../../providers/database_provider.dart';

@RoutePage()
class CatDetailScreen extends StatefulWidget {
  final int id;
  
  const CatDetailScreen({
    super.key,
    @PathParam('id') required this.id,
  });

  @override
  State<CatDetailScreen> createState() => _CatDetailScreenState();
}

class _CatDetailScreenState extends State<CatDetailScreen> {
  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      navigationBar: const CupertinoNavigationBar(
        middle: Text('Pet Profile'),
        backgroundColor: CupertinoColors.black,
      ),
      child: SafeArea(
        child: Consumer<DatabaseProvider>(
          builder: (context, databaseProvider, child) {
            return FutureBuilder<Cat?>(
              future: databaseProvider.database.getCatById(widget.id),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CupertinoActivityIndicator(),
                  );
                }

                if (snapshot.hasError || snapshot.data == null) {
                  return const Center(
                    child: Text(
                      'Pet not found',
                      style: TextStyle(
                        color: CupertinoColors.systemRed,
                      ),
                    ),
                  );
                }

                final cat = snapshot.data!;
                return _buildCatDetail(cat);
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildCatDetail(Cat cat) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Photo section
          Center(
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                color: CupertinoColors.systemGrey6,
                borderRadius: BorderRadius.circular(100.0),
              ),
              child: cat.photo != null
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(100.0),
                      child: Image.memory(
                        cat.photo!,
                        fit: BoxFit.cover,
                        width: 200,
                        height: 200,
                      ),
                    )
                  : const Icon(
                      CupertinoIcons.person_circle,
                      size: 100,
                      color: CupertinoColors.systemGrey3,
                    ),
            ),
          ),
          
          const SizedBox(height: 24),
          
          // Basic info
          _buildInfoSection('Basic Information', [
            _buildInfoRow('Name', cat.name),
            _buildInfoRow('Breed', cat.breed),
          ]),
          
          const SizedBox(height: 24),
          
          // Achievements
          if (cat.achievements != null && cat.achievements!.isNotEmpty)
            _buildInfoSection('Achievements', [
              _buildInfoRow('Awards', cat.achievements!),
            ]),
          
          const SizedBox(height: 24),
          
          // Vaccinations
          if (cat.vaccinations != null && cat.vaccinations!.isNotEmpty)
            _buildInfoSection('Vaccinations', [
              _buildInfoRow('Information', cat.vaccinations!),
            ]),
          
          const SizedBox(height: 24),
          
          // Dates
          _buildInfoSection('Dates', [
            _buildInfoRow('Added', _formatDate(cat.createdAt)),
            _buildInfoRow('Updated', _formatDate(cat.updatedAt)),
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
            width: 100,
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

  String _formatDate(DateTime date) {
    return '${date.day}.${date.month.toString().padLeft(2, '0')}.${date.year}';
  }
}
