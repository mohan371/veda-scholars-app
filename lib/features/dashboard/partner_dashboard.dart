import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../auth/presentation/auth_provider.dart';
import '../university/presentation/university_provider.dart';
import '../university/data/models/university_model.dart';
import '../application/presentation/application_provider.dart';
import '../chat/presentation/chat_provider.dart';
import '../chat/presentation/chat_screen.dart';

class PartnerDashboard extends StatefulWidget {
  const PartnerDashboard({super.key});

  @override
  State<PartnerDashboard> createState() => _PartnerDashboardState();
}

class _PartnerDashboardState extends State<PartnerDashboard> {
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      // Fetch ONLY partner's universities (backend filters this? No, backend current getUniversities is public/search. 
      // We might need a getMyUniversities or filter by partner ID on client side if getting all. 
      // Actually backend getUniversities is public. Partner might want to see THEIR universities to edit.
      // But implementation plan says "Refactor universityController (CRUD + Role checks)". 
      // The getUniversities I wrote checks keyword.
      // Let's assume for now partner sees all (or we add a filter later).
      // Ideally we need /universities/my or filter by owner. 
      // For this MVP step, let's just fetch all and filter client side or just show all for now.
      Provider.of<UniversityProvider>(context, listen: false).fetchUniversities(
        keyword: null,
        partnerId: authProvider.user?.id, 
        authProvider: authProvider
      );
      Provider.of<ApplicationProvider>(context, listen: false).getAllApplications(authProvider);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Partner Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.chat_bubble_outline),
            tooltip: 'Support Chat',
            onPressed: () => _openSupportChat(context),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => Provider.of<AuthProvider>(context, listen: false).logout(),
          ),
        ],
      ),
      body: _selectedIndex == 0 ? _buildMyUniversities() : _buildApplications(),
      floatingActionButton: _selectedIndex == 0 
        ? FloatingActionButton(
            onPressed: () => _showAddUniversityDialog(context),
            child: const Icon(Icons.add),
          )
        : null,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.school), label: 'My Universities'),
          BottomNavigationBarItem(icon: Icon(Icons.assignment), label: 'Applications'),
        ],
      ),
    );
  }

  Widget _buildMyUniversities() {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    return Consumer<UniversityProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading) return const Center(child: CircularProgressIndicator());
        
        final unis = provider.universities;
        
        if (unis.isEmpty) {
           return Center(
             child: Column(
               mainAxisAlignment: MainAxisAlignment.center,
               children: [
                 Icon(Icons.school_outlined, size: 64, color: Colors.grey[400]),
                 const SizedBox(height: 16),
                 Text('No universities added yet.', style: TextStyle(color: Colors.grey[600])),
                 const SizedBox(height: 8),
                 ElevatedButton(
                   onPressed: () => _showAddUniversityDialog(context),
                   child: const Text('Add University'),
                 )
               ],
             ),
           );
        }

        return RefreshIndicator(
          onRefresh: () async {
            await provider.fetchUniversities(
              keyword: null,
              partnerId: authProvider.user?.id, 
              authProvider: authProvider
            );
          },
          child: ListView.builder(
            padding: const EdgeInsets.all(8),
            itemCount: unis.length,
            itemBuilder: (context, index) {
              final uni = unis[index];
              return Card(
                elevation: 2,
                margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Theme.of(context).primaryColor.withAlpha(25),
                    child: Icon(Icons.school, color: Theme.of(context).primaryColor),
                  ),
                  title: Text(uni.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('${uni.city}, ${uni.country}'),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.redAccent),
                    onPressed: () {
                       _confirmDelete(context, uni, authProvider);
                    },
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  void _confirmDelete(BuildContext context, UniversityModel uni, AuthProvider authProvider) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Delete University'),
          content: Text('Are you sure you want to delete ${uni.name}?'),
          actions: [
            TextButton(onPressed: ()=>Navigator.pop(ctx), child: const Text('Cancel')),
            TextButton(
              onPressed: () async {
                  Navigator.pop(ctx);
                  try {
                    await Provider.of<UniversityProvider>(context, listen: false).deleteUniversity(uni.id, authProvider);
                  } catch (e) {
                    if (context.mounted) {
                       ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
                    }
                  }
              }, 
              child: const Text('Delete')
            ),
          ],
        )
      );
  }

  Widget _buildApplications() {
    return Consumer<ApplicationProvider>(
      builder: (context, provider, child) {
         if (provider.isLoading) return const Center(child: CircularProgressIndicator());
         
         final apps = provider.allApplications;
         final total = apps.length;
         final pending = apps.where((a) => a.status == 'pending').length;
         final approved = apps.where((a) => a.status == 'offer_received' || a.status == 'completed').length;

         return RefreshIndicator(
           onRefresh: () async {
               final auth = Provider.of<AuthProvider>(context, listen: false);
               await provider.getAllApplications(auth);
           },
           child: SingleChildScrollView(
             physics: const AlwaysScrollableScrollPhysics(),
             child: Column(
               children: [
                 // Analytics Layout
                 Padding(
                   padding: const EdgeInsets.all(16.0),
                   child: Row(
                     children: [
                       Expanded(child: _buildStatCard(context, 'Total', total.toString(), Colors.blue)),
                       const SizedBox(width: 12),
                       Expanded(child: _buildStatCard(context, 'Pending', pending.toString(), Colors.orange)),
                       const SizedBox(width: 12),
                       Expanded(child: _buildStatCard(context, 'Approved', approved.toString(), Colors.green)),
                     ],
                   ),
                 ),
                 
                 const Divider(),
                 
                 apps.isEmpty 
                  ? Padding(
                      padding: const EdgeInsets.all(32.0),
                      child: Center(child: Text("No applications yet", style: TextStyle(color: Colors.grey[600]))),
                    )
                  : ListView.builder(
                   shrinkWrap: true,
                   physics: const NeverScrollableScrollPhysics(),
                   itemCount: apps.length,
                   itemBuilder: (context, index) {
                     final app = apps[index];
                     return Card(
                       margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                       child: ListTile(
                         title: Text('${app.student?.name} -> ${app.university?.name}', style: const TextStyle(fontWeight: FontWeight.bold)),
                         subtitle: Text('Status: ${app.status.toUpperCase()}'),
                         trailing: PopupMenuButton<String>(
                           onSelected: (value) async {
                              final authProvider = Provider.of<AuthProvider>(context, listen: false);
                              try {
                                 await provider.updateStatus(app.id, value, authProvider);
                                 ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Status Updated!')));
                              } catch (e) {
                                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
                              }
                           },
                           itemBuilder: (context) => [
                             const PopupMenuItem(value: 'pending', child: Text('Pending')),
                             const PopupMenuItem(value: 'in_review', child: Text('In Review')),
                             const PopupMenuItem(value: 'offer_received', child: Text('Offer Received')),
                             const PopupMenuItem(value: 'rejected', child: Text('Reject')),
                             const PopupMenuItem(value: 'completed', child: Text('Completed')),
                           ],
                         ),
                       ),
                     );
                   },
                 ),
               ],
             ),
           ),
         );
      },
    );
  }
  
  Widget _buildStatCard(BuildContext context, String title, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withAlpha(25),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withAlpha(50)),
      ),
      child: Column(
        children: [
          Text(value, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: color)),
          const SizedBox(height: 4),
          Text(title, style: TextStyle(fontSize: 12, color: color)),
        ],
      ),
    );
  }

  void _showAddUniversityDialog(BuildContext context) {
      // Simplified add dialog
      final nameController = TextEditingController();
      final countryController = TextEditingController();
      final cityController = TextEditingController(); // Added city
      
      showDialog(
          context: context,
          builder: (context) => AlertDialog(
              title: const Text('Add University'),
              content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                      TextField(controller: nameController, decoration: const InputDecoration(labelText: 'Name')),
                      TextField(controller: countryController, decoration: const InputDecoration(labelText: 'Country')),
                      TextField(controller: cityController, decoration: const InputDecoration(labelText: 'City')),
                  ],
              ),
              actions: [
                  TextButton(onPressed: ()=>Navigator.pop(context), child: const Text('Cancel')),
                  TextButton(
                      onPressed: () async {
                          final authProvider = Provider.of<AuthProvider>(context, listen: false);
                          try {
                              await Provider.of<UniversityProvider>(context, listen: false).createUniversity({
                                  'name': nameController.text,
                                  'country': countryController.text,
                                  'city': cityController.text.isEmpty ? 'Unknown' : cityController.text,
                                  'tuitionFee': 10000,
                                  'description': 'New University'
                              }, authProvider);
                              if (context.mounted) Navigator.pop(context);
                          } catch (e) {
                              if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
                          }
                      },
                      child: const Text('Add'),
                  )
              ],
          )
      );
  }
}
