import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/models/university_model.dart';
import '../../application/presentation/application_provider.dart';
import '../../auth/presentation/auth_provider.dart';


class UniversityDetailScreen extends StatelessWidget {
  final UniversityModel university;

  const UniversityDetailScreen({super.key, required this.university});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 200.0,
            floating: false,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                university.name,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  shadows: [Shadow(color: Colors.black45, blurRadius: 10)],
                ),
              ),
              background: Hero(
                tag: 'uni_image_${university.id}',
                child: Container(
                  color: Theme.of(context).primaryColor,
                  child: Center(
                    child: Icon(
                      Icons.school,
                      size: 80,
                      color: Colors.white.withAlpha(204), // 0.8 * 255 ~= 204
                    ),
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.location_on, color: Theme.of(context).primaryColor),
                      const SizedBox(width: 8),
                      Text(
                        '${university.city}, ${university.country}',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  _buildSectionTitle(context, 'Key Info'),
                  const SizedBox(height: 8),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        children: [
                          _buildInfoRow(context, 'Ranking', '#${university.ranking}'),
                          const Divider(),
                          _buildInfoRow(context, 'Tuition Fee', '\$${university.tuitionFee}/year'),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  _buildSectionTitle(context, 'About University'),
                  const SizedBox(height: 8),
                  Text(
                    university.description,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 24),
                  _buildSectionTitle(context, 'Available Intakes'),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: university.intakeMonths
                        .map((m) => Chip(
                              label: Text(m),
                              backgroundColor: Theme.of(context).primaryColor.withAlpha(25), // 0.1 * 255 ~= 25
                              labelStyle: TextStyle(color: Theme.of(context).primaryColor),
                            ))
                        .toList(),
                  ),
                  const SizedBox(height: 24),
                  _buildSectionTitle(context, 'Popular Courses'),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: university.courses
                        .map((c) => Chip(label: Text(c)))
                        .toList(),
                  ),
                  const SizedBox(height: 80), // Space for bottom button
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: SizedBox(
          width: double.infinity,
          height: 50,
          child: Consumer<ApplicationProvider>(
            builder: (context, provider, child) {
              return ElevatedButton(
                onPressed: provider.isLoading
                    ? null
                    : () => _showApplyDialog(context),
                child: provider.isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                      )
                    : const Text('Apply Now'),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: Theme.of(context).primaryColor,
          ),
    );
  }

  Widget _buildInfoRow(BuildContext context, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: Colors.grey[600])),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
          ),
        ],
      ),
    );
  }

   void _showApplyDialog(BuildContext context) {
    final noteController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Apply to ${university.name}'),
        content: TextField(
          controller: noteController,
          decoration: const InputDecoration(
            labelText: 'Statement of Purpose / Notes',
            hintText: 'Why do you want to join this university?',
            border: OutlineInputBorder(),
          ),
          maxLines: 3,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              final authProvider = Provider.of<AuthProvider>(context, listen: false);
              Provider.of<ApplicationProvider>(context, listen: false)
                  .applyToUniversity(university.id, noteController.text, authProvider)
                  .then((_) {
                    Navigator.pop(context); // Close dialog
                    ScaffoldMessenger.of(context).showSnackBar(
                       const SnackBar(content: Text('Application Submitted Successfully! 🎓')));
                     Navigator.pop(context); // Go back to list
                  })
                  .catchError((e) {
                    Navigator.pop(context); // Close dialog
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
                  });
            },
            child: const Text('Submit Application'),
          ),
        ],
      ),
    );
  }
}
