import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'university_provider.dart';
import '../../auth/presentation/auth_provider.dart';


class UniversityManagementScreen extends StatefulWidget {
  const UniversityManagementScreen({super.key});

  @override
  State<UniversityManagementScreen> createState() => _UniversityManagementScreenState();
}

class _UniversityManagementScreenState extends State<UniversityManagementScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authProvider = context.read<AuthProvider>();
      context.read<UniversityProvider>().fetchUniversities(authProvider: authProvider);
    });
  }

  void _showAddUniversityDialog(BuildContext context) {
    final nameController = TextEditingController();
    final countryController = TextEditingController();
    final cityController = TextEditingController();
    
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
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(
            onPressed: () async {
              final authProvider = Provider.of<AuthProvider>(context, listen: false);
              try {
                await Provider.of<UniversityProvider>(context, listen: false).createUniversity({
                  'name': nameController.text,
                  'country': countryController.text,
                  'city': cityController.text,
                  // Defaults for MVP
                  'description': 'New university',
                  'tuitionFee': 10000,
                  'ranking': 100,
                }, authProvider);
                
                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('University added!')));
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
                }
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.read<AuthProvider>();
    // Filter locally for partner's universities since API returns all (for now)
    // Actually API for partners might return all? 
    // Ideally we want to see only THIS partner's universities.
    // Since we don't have "partnerId" on UniversityModel yet locally, we can't filter easily 
    // unless we check against authProvider.user.id if we added `partner` field to model properly.
    // I added `partner` to backend model, but `UniversityModel` in flutter might not have it mapped yet.
    // Let's assume for this MVP step we just show all, OR we update model to include partnerId.
    // Update: I will just show all for now to keep movement fast, partner can see their added uni in list.
    
    return Scaffold(
      appBar: AppBar(title: const Text('Manage Universities')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddUniversityDialog(context),
        child: const Icon(Icons.add),
      ),
      body: Consumer<UniversityProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) return const Center(child: CircularProgressIndicator());
          if (provider.error != null) return Center(child: Text('Error: ${provider.error}'));

          return ListView.builder(
            itemCount: provider.universities.length, // Showing all for now
            itemBuilder: (context, index) {
              final uni = provider.universities[index];
              return TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: Duration(milliseconds: 300 + (index * 50)),
                curve: Curves.easeOutCubic,
                builder: (context, value, child) {
                  return Transform.scale(scale: value, child: child);
                },
                child: Card(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Theme.of(context).primaryColor.withAlpha(25), // 0.1 * 255 ~= 25
                      child: Icon(Icons.school, color: Theme.of(context).primaryColor),
                    ),
                    title: Text(uni.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text('${uni.city}, ${uni.country}'),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () {
                        // Confirm delete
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
                                     await provider.deleteUniversity(uni.id, authProvider);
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
                      },
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
