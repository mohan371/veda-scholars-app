import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../auth/presentation/auth_provider.dart';
import '../auth/data/models/user_model.dart';
import '../university/presentation/university_provider.dart';
import '../application/presentation/application_provider.dart';
import 'presentation/admin_provider.dart';
import '../../chat/presentation/pages/admin_chat_dashboard.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      Provider.of<UniversityProvider>(context, listen: false).fetchUniversities(authProvider: authProvider);
      Provider.of<ApplicationProvider>(context, listen: false).getAllApplications(authProvider);
      Provider.of<AdminProvider>(context, listen: false).fetchSystemStats(authProvider);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.chat),
            tooltip: 'Support Messages',
            onPressed: () {
               Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminChatListScreen()));
            },
          ),
        ],
      ),
      body: _buildOverview(),
    );
  }

  Widget _buildOverview() {
    return Consumer<AdminProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (provider.error != null) {
          return Center(child: Text("Error: ${provider.error}"));
        }
        if (provider.stats == null) {
          return const Center(child: Text("No stats available"));
        }

        final overview = provider.stats!['overview'];
        final apps = provider.stats!['applications'];
        final growth = provider.stats!['growth'] as List;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("System Overview", style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 16),
              // Top Row: Total Counts
              Row(
                children: [
                   Expanded(child: _buildStatCard('Users', overview['totalUsers'].toString(), Colors.blue)),
                   const SizedBox(width: 8),
                   Expanded(child: _buildStatCard('Universities', overview['totalUniversities'].toString(), Colors.purple)),
                   const SizedBox(width: 8),
                   Expanded(child: _buildStatCard('Applications', overview['totalApplications'].toString(), Colors.orange)),
                ],
              ),
              const SizedBox(height: 24),
              Text("Application Status", style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 16),
               Row(
                children: [
                   Expanded(child: _buildStatCard('Pending', apps['pending'].toString(), Colors.amber)),
                   const SizedBox(width: 8),
                   Expanded(child: _buildStatCard('Approved', apps['approved'].toString(), Colors.green)),
                   const SizedBox(width: 8),
                   Expanded(child: _buildStatCard('Rejected', apps['rejected'].toString(), Colors.red)),
                ],
              ),
              const SizedBox(height: 32),
              Text("Monthly Growth (Applications)", style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 16),
              Container(
                height: 300,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)],
                ),
                child: BarChart(
                  BarChartData(
                    alignment: BarChartAlignment.spaceAround,
                    maxY: (growth.fold<int>(0, (p, e) => p + (e['count'] as int).toInt()).toDouble()) + 5, // Dynamic MaxY
                    barTouchData: BarTouchData(enabled: false),
                    titlesData: FlTitlesData(
                      show: true,
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          getTitlesWidget: (double value, TitleMeta meta) {
                            if (value.toInt() >= 0 && value.toInt() < growth.length) {
                               final item = growth[value.toInt()];
                               return Padding(
                                 padding: const EdgeInsets.only(top: 8.0),
                                 child: Text('${item['month']}/${item['year']}', style: const TextStyle(fontSize: 10)),
                               );
                            }
                            return const Text('');
                          },
                        ),
                      ),
                      leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    ),
                    gridData: const FlGridData(show: false),
                    borderData: FlBorderData(show: false),
                    barGroups: growth.asMap().entries.map((e) {
                      return BarChartGroupData(
                        x: e.key,
                        barRods: [
                          BarChartRodData(
                            toY: (e.value['count'] as int).toDouble(),
                            color: Theme.of(context).primaryColor,
                            width: 16,
                            borderRadius: BorderRadius.circular(4),
                          )
                        ],
                      );
                    }).toList(),
                  ),
                ),
              ),
              const SizedBox(height: 32),
              Text("Status Distribution", style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 16),
              SizedBox(
                height: 200,
                child: PieChart(
                  PieChartData(
                    sectionsSpace: 0,
                    centerSpaceRadius: 40,
                    sections: [
                      PieChartSectionData(
                        color: Colors.amber,
                        value: (apps['pending'] as int).toDouble(),
                        title: '${apps['pending']}',
                        radius: 50,
                        titleStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                      PieChartSectionData(
                        color: Colors.green,
                        value: (apps['approved'] as int).toDouble(),
                        title: '${apps['approved']}',
                        radius: 50,
                        titleStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                      PieChartSectionData(
                        color: Colors.red,
                        value: (apps['rejected'] as int).toDouble(),
                        title: '${apps['rejected']}',
                        radius: 50,
                        titleStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                      PieChartSectionData(
                        color: Colors.blue,
                        value: (apps['completed'] as int).toDouble(),
                        title: '${apps['completed']}',
                        radius: 50,
                        titleStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatCard(String title, String value, Color color) {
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

  Widget _buildUserManagement() {
    return Consumer<AuthProvider>(
      builder: (context, provider, child) {
        return FutureBuilder<List<UserModel>>(
          future: provider.getAllUsers(), 
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
               return Center(child: Text("Error: ${snapshot.error}"));
            }
            final users = snapshot.data ?? [];
            return ListView.builder(
              itemCount: users.length,
              itemBuilder: (context, index) {
                final user = users[index];
                return ListTile(
                  leading: CircleAvatar(child: Text(user.name[0].toUpperCase())),
                  title: Text(user.name),
                  subtitle: Text('${user.role} • ${user.email}'),
                  trailing: user.role == 'partner' && !user.isApproved
                    ? ElevatedButton(
                        onPressed: () async {
                           try {
                             await provider.approvePartner(user.id);
                             setState(() {}); // Refresh list
                             if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Partner Approved!')));
                           } catch (e) {
                             if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
                           }
                        }, 
                        child: const Text('Approve')
                      )
                    : authChip(user.role),
                );
              },
            );
          }
        );
      }
    );
  }
  
  Widget authChip(String role) {
    Color color;
    switch (role) {
      case 'admin': color = Colors.red; break;
      case 'partner': color = Colors.purple; break;
      default: color = Colors.blue;
    }
    return Chip(label: Text(role.toUpperCase(), style: const TextStyle(fontSize: 10)), backgroundColor: color.withAlpha(50));
  }


  Widget _buildUniversityManagement() {
     return Consumer<UniversityProvider>(
       builder: (context, provider, child) {
         return ListView.builder(
           itemCount: provider.universities.length,
           itemBuilder: (context, index) {
             final uni = provider.universities[index];
             return ListTile(
               title: Text(uni.name),
               subtitle: Text(uni.country),
               trailing: IconButton(
                 icon: const Icon(Icons.delete, color: Colors.red),
                 onPressed: () async {
                    // Dialog confirm
                    final auth = Provider.of<AuthProvider>(context, listen: false);
                    await provider.deleteUniversity(uni.id, auth);
                 },
               ),
             );
           },
         );
       },
     );
  }

  Widget _buildApplicationManagement() {
    return Consumer<ApplicationProvider>(
      builder: (context, provider, child) {
        return ListView.builder(
           itemCount: provider.allApplications.length,
           itemBuilder: (context, index) {
             final app = provider.allApplications[index];
             return ListTile(
               title: Text(app.student?.name ?? 'Unknown Student'),
               subtitle: Text('Applied to ${app.university?.name}'),
               trailing: Chip(label: Text(app.status)),
             );
           },
         );
      }
    );
  }
}
