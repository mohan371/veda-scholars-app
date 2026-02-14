import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart'; // Import
import '../data/models/university_model.dart';
import 'university_provider.dart';
import 'university_detail_screen.dart';
import '../../auth/presentation/auth_provider.dart';

class UniversityListScreen extends StatefulWidget {
  const UniversityListScreen({super.key});

  @override
  State<UniversityListScreen> createState() => _UniversityListScreenState();
}

class _UniversityListScreenState extends State<UniversityListScreen> {
  final _searchController = TextEditingController();
  String? _selectedCountry;
  final List<String> _countries = ['All', 'UK', 'USA', 'Canada', 'Australia'];

  @override
  void initState() {
    super.initState();
    // Load universities on Init
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authProvider = context.read<AuthProvider>();
      context.read<UniversityProvider>().fetchUniversities(authProvider: authProvider);
    });
  }
  
  void _filterUniversities() {
      final country = _selectedCountry == 'All' ? null : _selectedCountry;
      // Note: Backend currently only supports 'keyword' for name search. 
      // Country filter needs to be implemented in backend or done client side.
      // My UniversityProvider.fetchUniversities only takes 'keyword'.
      // I will implement client-side filtering for country for now to match UI.
      // Or update provider/repo to support country. 
      // The current repo supports 'keyword'.
      // Let's just fetch all and filter in UI for country, as typical for small lists.
      // If list is large, we need backend support.
      // For this task, I'll invoke fetchUniversities again if I want to refresh, but filtering is done in build.
      setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Universities')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    decoration: const InputDecoration(
                      hintText: 'Search universities...',
                      prefixIcon: Icon(Icons.search),
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (value) {
                       // Implement local search or debounce API call.
                       // For simplicity, we might just rely on the API or filter locally if list is small.
                       // Requirement said "Search bar".
                       // Backend has `name` filter but provider only exposes `country`.
                       // I'll stick to country filter for now as per requirement 4 University List Screen:
                       // "Country filter dropdown". Search bar is listed too.
                       setState(() {}); 
                    },
                  ),
                ),
                const SizedBox(width: 8),
                DropdownButton<String>(
                  value: _selectedCountry ?? 'All',
                  items: _countries.map((String value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Text(value),
                    );
                  }).toList(),
                  onChanged: (newValue) {
                    setState(() {
                      _selectedCountry = newValue;
                    });
                    _filterUniversities();
                  },
                ),
              ],
            ),
          ),
          Expanded(
            child: Consumer<UniversityProvider>(
              builder: (context, provider, child) {
                if (provider.isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (provider.error != null) {
                  return Center(child: Text('Error: ${provider.error}'));
                }

                // Local filtering for search text and country
                final List<UniversityModel> universities = provider.universities.where((u) {
                   final query = _searchController.text.toLowerCase();
                   final matchesName = u.name.toLowerCase().contains(query);
                   final matchesCountry = _selectedCountry == null || _selectedCountry == 'All' || u.country == _selectedCountry;
                   return matchesName && matchesCountry;
                }).toList();

                if (universities.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.search_off, size: 64, color: Colors.grey[400]),
                        const SizedBox(height: 16),
                        Text('No universities found.', style: TextStyle(color: Colors.grey[600], fontSize: 16)),
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () async {
                    final authProvider = context.read<AuthProvider>();
                    await provider.fetchUniversities(authProvider: authProvider);
                  },
                  child: GridView.builder(
                    padding: const EdgeInsets.all(8),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2, // Responsive? 2 for mobile is nice.
                      childAspectRatio: 0.75,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                    ),
                    itemCount: universities.length,
                    itemBuilder: (context, index) {
                      final university = universities[index];
                      return TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0, end: 1),
                        duration: Duration(milliseconds: 300 + (index * 50)),
                        curve: Curves.easeOutCubic,
                        builder: (context, value, child) {
                          return Transform.scale(
                            scale: value,
                            child: child,
                          );
                        },
                        child: GestureDetector(
                          onTap: () {
                             Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => UniversityDetailScreen(university: university),
                              ),
                            );
                          },
                          child: Card(
                            elevation: 4,
                            clipBehavior: Clip.antiAlias,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                // Image with Caching
                                Expanded(
                                  flex: 3,
                                  child: Hero(
                                    tag: 'uni_image_${university.id}',
                                    child: Container(
                                      color: Theme.of(context).primaryColor.withAlpha(25),
                                      child: university.logoUrl != null && university.logoUrl!.isNotEmpty
                                          ? CachedNetworkImage(
                                              imageUrl: university.logoUrl!,
                                              fit: BoxFit.cover,
                                              width: double.infinity,
                                              placeholder: (context, url) => Center(
                                                child: SizedBox(
                                                  width: 24, 
                                                  height: 24, 
                                                  child: CircularProgressIndicator(strokeWidth: 2, color: Theme.of(context).primaryColor)
                                                ),
                                              ),
                                              errorWidget: (context, url, error) => Icon(Icons.school, size: 48, color: Theme.of(context).primaryColor),
                                            )
                                          : Center(
                                              child: Icon(
                                                Icons.school, 
                                                size: 48, 
                                                color: Theme.of(context).primaryColor
                                              ),
                                            ),
                                    ),
                                  ),
                                ),
                                Expanded(
                                  flex: 4,
                                  child: Padding(
                                    padding: const EdgeInsets.all(12.0),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween, // Space out content
                                      children: [
                                        Text(
                                          university.name,
                                          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                            fontWeight: FontWeight.bold,
                                          ),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        Row(
                                          children: [
                                            Icon(Icons.location_on, size: 14, color: Theme.of(context).colorScheme.secondary),
                                            const SizedBox(width: 4),
                                            Expanded(
                                              child: Text(
                                                '${university.city}, ${university.country}',
                                                style: Theme.of(context).textTheme.bodySmall,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                          ],
                                        ),
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              'Rank #${university.ranking}',
                                              style: Theme.of(context).textTheme.labelSmall?.copyWith(fontWeight: FontWeight.bold),
                                            ),
                                            Text(
                                              '\$${university.tuitionFee}/yr',
                                              style: TextStyle(
                                                  fontWeight: FontWeight.bold, 
                                                  color: Theme.of(context).colorScheme.tertiary, // Gold color
                                                  fontSize: 12
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
