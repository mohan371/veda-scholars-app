import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/models/university_model.dart';
import '../../application/presentation/application_provider.dart';
import '../../auth/presentation/auth_provider.dart';
import '../../payment/presentation/payment_screen.dart'; // Import

class ApplicationTrackerScreen extends StatefulWidget {
  const ApplicationTrackerScreen({super.key});

  @override
  State<ApplicationTrackerScreen> createState() => _ApplicationTrackerScreenState();
}

class _ApplicationTrackerScreenState extends State<ApplicationTrackerScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authProvider = context.read<AuthProvider>();
      context.read<ApplicationProvider>().getMyApplications(authProvider);
    });
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending': return Colors.blue;
      case 'in_review': return Colors.orange;
      case 'offer_received': return Colors.green;
      case 'visa_process': return Colors.purple;
      case 'completed': return Colors.teal;
      case 'rejected': return Colors.red;
      default: return Colors.grey;
    }
  }

  String _formatStatus(String status) {
    return status.split('_').map((word) => word[0].toUpperCase() + word.substring(1)).join(' ');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Applications')),
      body: Consumer<ApplicationProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.error != null) {
            return Center(child: Text('Error: ${provider.error}'));
          }

          if (provider.myApplications.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.assignment_outlined, size: 64, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  Text('No applications yet.', style: TextStyle(color: Colors.grey[600], fontSize: 16)),
                  const SizedBox(height: 8),
                  Text('Apply to universities to track them here.', style: TextStyle(color: Colors.grey[500])),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
               final authProvider = context.read<AuthProvider>();
               await provider.getMyApplications(authProvider);
            },
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: provider.myApplications.length,
              itemBuilder: (context, index) {
                final application = provider.myApplications[index];
                final university = application.university;

                return Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  elevation: 3,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                university?.name ?? 'Unknown University',
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: _getStatusColor(application.status).withAlpha(25), // 0.1 * 255 ~= 25
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: _getStatusColor(application.status)),
                              ),
                              child: Text(
                                _formatStatus(application.status),
                                style: TextStyle(
                                  color: _getStatusColor(application.status),
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        if (university != null)
                        Row(
                          children: [
                            const Icon(Icons.location_on, size: 16, color: Colors.grey),
                            const SizedBox(width: 4),
                            Text('${university.city}, ${university.country}', style: Theme.of(context).textTheme.bodySmall),
                          ],
                        ),
                        const SizedBox(height: 12),
                        const Divider(),
                         const SizedBox(height: 8),
                        Text(
                          'Applied on: ${application.dateApplied.toString().split(' ')[0]}',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey),
                        ),
                        if (application.notes != null && application.notes!.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 8.0),
                            child: Text('Notes: ${application.notes}', style: const TextStyle(fontStyle: FontStyle.italic)),
                          ),
                        if (application.status == 'pending' || application.status == 'offer_received')
                           Padding(
                             padding: const EdgeInsets.only(top: 16.0),
                             child: ElevatedButton.icon(
                               icon: const Icon(Icons.payment),
                               label: const Text('Pay Application Fee'),
                               style: ElevatedButton.styleFrom(
                                 backgroundColor: Colors.green,
                                 foregroundColor: Colors.white,
                               ),
                               onPressed: () {
                                 Navigator.push(
                                   context,
                                   MaterialPageRoute(
                                     builder: (_) => PaymentScreen(
                                       applicationId: application.id,
                                       amount: 50.0, // Mock amount
                                       universityName: university?.name ?? 'University',
                                     ),
                                   ),
                                 );
                               },
                             ),
                           ),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
