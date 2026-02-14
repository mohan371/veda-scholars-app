import 'package:flutter/material.dart';
import '../../core/design_system/design_system.dart';
import '../../core/constants/constants.dart';
import '../../shared/widgets/section_header.dart';
import 'widgets/destination_card.dart';
import 'widgets/service_tile.dart';

class StudentsScreen extends StatefulWidget {
  const StudentsScreen({super.key});

  @override
  State<StudentsScreen> createState() => _StudentsScreenState();
}

class _StudentsScreenState extends State<StudentsScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = CurvedAnimation(parent: _controller, curve: Curves.easeIn);
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.standardPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              // Search Bar - Adapted for Dark Mode
              Container(
                decoration: BoxDecoration(
                  color: theme.cardTheme.color,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: theme.shadowColor.withOpacity(0.04),
                      blurRadius: 16,
                      offset: const Offset(0, 4),
                    ),
                  ],
                  border: Border.all(
                    color: colorScheme.outline.withOpacity(0.1),
                  ),
                ),
                child: TextFormField(
                  style: TextStyle(color: colorScheme.onSurface),
                  decoration: InputDecoration(
                    hintText: AppStrings.searchHint,
                    hintStyle: TextStyle(
                      color: colorScheme.onSurface.withOpacity(0.5),
                    ),
                    prefixIcon: Icon(
                      Icons.search_rounded, 
                      color: colorScheme.secondary
                    ),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  ),
                ),
              ),
              const SizedBox(height: 32),

              // Header
              Text(
                AppStrings.findYourPath,
                style: theme.textTheme.headlineLarge?.copyWith(
                  fontSize: 32,
                  letterSpacing: -0.5,
                  color: colorScheme.onSurface, // Explicit color for dark mode
                ),
              ),
              const SizedBox(height: 8),
              Text(
                AppStrings.explorePrograms,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontSize: 16,
                  color: colorScheme.onSurface.withOpacity(0.7), // Explicit color for dark mode
                ),
              ),
              const SizedBox(height: 32),
              
              // Course Categories
              Text(
                AppStrings.popularCategories,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 16),
              _buildDestinationsGrid(context),
              
              const SizedBox(height: 32),
              
              // Section 2: Our Services
              const SectionHeader(title: AppStrings.ourServices),
              const SizedBox(height: 16),
              _buildServicesList(),

              const SizedBox(height: 48),

              // CTA Button
              _buildCTAButton(context),
              const SizedBox(height: 80), // Bottom padding
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDestinationsGrid(BuildContext context) {
    final destinations = ["USA", "UK", "Canada", "Australia", "Europe"];
    final width = MediaQuery.of(context).size.width;
    final crossAxisCount = width > 600 ? 4 : (width > 400 ? 3 : 2); // Responsive grid

    return GridView.count(
      crossAxisCount: crossAxisCount,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 16,
      crossAxisSpacing: 16,
      childAspectRatio: 1.1,
      children: destinations.map((country) => DestinationCard(country: country)).toList(),
    );
  }

  Widget _buildServicesList() {
    final services = [
      {"icon": Icons.school, "title": "Admission Counselling"},
      {"icon": Icons.flight_takeoff, "title": "Visa Assistance"},
      {"icon": Icons.edit_note, "title": "Test Preparation"},
      {"icon": Icons.monetization_on, "title": "Scholarships"},
    ];

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: services.length,
      itemBuilder: (context, index) {
        return ServiceTile(
          icon: services[index]["icon"] as IconData,
          title: services[index]["title"] as String,
        );
      },
    );
  }

  Widget _buildCTAButton(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    
     return SizedBox(
       width: double.infinity,
       height: 56,
       child: ElevatedButton(
         onPressed: () {},
         style: ElevatedButton.styleFrom(
           backgroundColor: colorScheme.primary,
           foregroundColor: colorScheme.onPrimary,
           elevation: 4,
           shadowColor: colorScheme.primary.withOpacity(0.4),
           shape: RoundedRectangleBorder(
             borderRadius: BorderRadius.circular(30),
           ),
         ),
         child: const Text(
           AppStrings.bookFreeCounselling,
           style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
         ),
       ),
     );
  }
}
