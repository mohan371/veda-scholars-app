import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../university/presentation/university_provider.dart';
import '../application/presentation/application_provider.dart';
import '../auth/presentation/auth_provider.dart';
import '../chat/presentation/chat_provider.dart';
import '../chat/presentation/chat_screen.dart';

class StudentDashboard extends StatefulWidget {
  const StudentDashboard({super.key});

  @override
  State<StudentDashboard> createState() => _StudentDashboardState();
}

class _StudentDashboardState extends State<StudentDashboard> {
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      Provider.of<UniversityProvider>(context, listen: false).fetchUniversities(authProvider: authProvider);
      Provider.of<ApplicationProvider>(context, listen: false).getMyApplications(authProvider);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Student Dashboard'),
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
      body: _selectedIndex == 0 ? _buildUniversityList() : _buildMyApplications(),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.school), label: 'Universities'),
          BottomNavigationBarItem(icon: Icon(Icons.assignment), label: 'My Applications'),
        ],
      ),
    );
  }

  Widget _buildUniversityList() {
    return Consumer<UniversityProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading) return const Center(child: CircularProgressIndicator());
        if (provider.error != null) return Center(child: Text('Error: ${provider.error}'));
        
        return ListView.builder(
          itemCount: provider.universities.length,
          itemBuilder: (context, index) {
            final uni = provider.universities[index];
            return ListTile(
              title: Text(uni.name),
              subtitle: Text('${uni.city}, ${uni.country}'),
              trailing: ElevatedButton(
                onPressed: () {
                  // Apply logic here (show dialog)
                  _showApplyDialog(context, uni.id, uni.name);
                },
                child: const Text('Apply'),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildMyApplications() {
    return Consumer<ApplicationProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading) return const Center(child: CircularProgressIndicator());
        if (provider.error != null) return Center(child: Text('Error: ${provider.error}'));

        return ListView.builder(
          itemCount: provider.myApplications.length,
          itemBuilder: (context, index) {
            final app = provider.myApplications[index];
            return ListTile(
              title: Text(app.university?.name ?? 'Unknown University'),
              subtitle: Text('Status: ${app.status}'),
              trailing: Text(app.dateApplied.toString().split(' ')[0]),
            );
          },
        );
      },
    );
  }

  void _showApplyDialog(BuildContext context, String uniId, String uniName) {
    final noteController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Apply to $uniName'),
        content: TextField(
          controller: noteController,
          decoration: const InputDecoration(labelText: 'Notes (Optional)'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              final authProvider = Provider.of<AuthProvider>(context, listen: false);
              Provider.of<ApplicationProvider>(context, listen: false)
                  .applyToUniversity(uniId, noteController.text, authProvider)
                  .then((_) {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Applied successfully!')));
                  })
                  .catchError((e) {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
                  });
            },
            child: const Text('Apply'),
          ),
        ],
      ),
    );
  }

  void _openSupportChat(BuildContext context) async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final chatProvider = Provider.of<ChatProvider>(context, listen: false);
    
    try {
      final chatId = await chatProvider.startSupportChat(authProvider.user!.id);
      if (chatId != null && context.mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ChatScreen(
              conversationId: chatId,
              title: 'Support Chat',
            ),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }
}
