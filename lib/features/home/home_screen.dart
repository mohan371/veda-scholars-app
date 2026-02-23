import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart'; // Import
import '../../features/university/presentation/university_provider.dart';
import '../../features/university/data/models/university_model.dart';
import 'widgets/stat_card.dart';
import 'widgets/section_step.dart';
import '../../core/design_system/design_system.dart';
import '../../shared/widgets/section_header.dart';
import '../../core/constants/constants.dart';
import '../../core/utils/animation_utils.dart';
import '../../core/utils/responsive.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _globalFadeAnimation;
  late List<Animation<double>> _staggeredAnimations;
  late ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    _globalFadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.45, curve: Curves.easeOut),
    );

    _staggeredAnimations = AnimationUtils.stagger(
      _controller,
      11,
      itemDuration: 0.5,
      curve: Curves.easeOut,
    );

    _controller.forward();
    
    // Fetch recommendations on load
    Future.microtask(() => 
      Provider.of<UniversityProvider>(context, listen: false).fetchRecommendations()
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Removed duplicate title since it's in AppShell AppBar
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: FadeTransition(
        opacity: _globalFadeAnimation,
        child: SingleChildScrollView(
          controller: _scrollController,
          padding: EdgeInsets.all(context.scale(AppSpacing.standardPadding)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // HERO SECTION - Matching website
              FadeTransition(
                opacity: _staggeredAnimations[0],
                child: Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(
                    vertical: context.scale(AppSpacing.huge),
                    horizontal: context.scale(AppSpacing.xl),
                  ),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        AppColors.primaryNavy.withOpacity(0.05),
                        AppColors.secondaryBlue.withOpacity(0.03),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Main Heading
                      RichText(
                        text: TextSpan(
                          style: AppTypography.heroLarge.copyWith(
                            fontSize: context.scale(40),
                            height: 1.2,
                          ),
                          children: [
                            TextSpan(
                              text: 'Empowering Your Journey\n',
                              style: TextStyle(
                                color: Theme.of(context).textTheme.headlineMedium?.color ?? AppColors.primaryNavy,
                              ),
                            ),
                            TextSpan(
                              text: 'Education to Employment',
                              style: TextStyle(
                                color: AppColors.premiumGold,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                      
                      SizedBox(height: context.scale(AppSpacing.lg)),
                      
                      // Subtitle
                      Text(
                        'Your trusted partner in achieving global education dreams',
                        style: AppTypography.heroSubtitle.copyWith(
                          fontSize: context.scale(16),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              
              SizedBox(height: context.scale(32)),
              
              // STATS SECTION
              FadeTransition(
                  opacity: _staggeredAnimations[1],
                  child: const SectionHeader(title: AppStrings.ourStats),
              ),
              SizedBox(height: context.scale(16)),
              GridView.count(
                crossAxisCount: context.screenWidth > 600 ? 4 : 2,
                physics: const NeverScrollableScrollPhysics(),
                shrinkWrap: true,
                crossAxisSpacing: context.scale(16),
                mainAxisSpacing: context.scale(16),
                childAspectRatio: 1.35,
                children: [
                  _buildAnimatedStatCard(2, "20+", AppStrings.countries),
                  _buildAnimatedStatCard(3, "5k+", AppStrings.studentsGuided),
                  _buildAnimatedStatCard(4, "6-Step", AppStrings.successModel),
                ],
              ),
              SizedBox(height: context.scale(32)),
              
              // Recommendation Section
              Consumer<UniversityProvider>(
                builder: (context, provider, child) {
                  if (provider.recommendations.isEmpty) return const SizedBox.shrink();
                  
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const SectionHeader(title: "Recommended for You"),
                            Container(
                               padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                               decoration: BoxDecoration(
                                 color: Theme.of(context).primaryColor,
                                 borderRadius: BorderRadius.circular(20),
                               ),
                               child: const Row(
                                 children: [
                                   Icon(Icons.auto_awesome, color: Colors.white, size: 16),
                                   SizedBox(width: 4),
                                   Text("AI Match", style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                                 ],
                               ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: context.scale(16)),
                      SizedBox(
                        height: 280,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: provider.recommendations.length,
                          itemBuilder: (context, index) {
                             final uni = provider.recommendations[index];
                             return Container(
                               width: 220,
                               margin: const EdgeInsets.only(right: 16),
                               decoration: BoxDecoration(
                                 color: Theme.of(context).cardColor,
                                 borderRadius: BorderRadius.circular(16),
                                 boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 8, offset: const Offset(0, 4))],
                               ),
                               child: Column(
                                 crossAxisAlignment: CrossAxisAlignment.start,
                                 children: [
                                   Container(
                                     height: 120,
                                     decoration: const BoxDecoration(
                                       borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
                                     ),
                                     clipBehavior: Clip.antiAlias,
                                      child: uni.logoUrl != null && uni.logoUrl!.isNotEmpty
                                          ? CachedNetworkImage(
                                              imageUrl: uni.logoUrl!,
                                              fit: BoxFit.cover,
                                              width: double.infinity,
                                              placeholder: (context, url) => Center(
                                                child: SizedBox(
                                                  width: 24, 
                                                  height: 24, 
                                                  child: CircularProgressIndicator(strokeWidth: 2, color: Theme.of(context).primaryColor)
                                                ),
                                              ),
                                              errorWidget: (context, url, error) => Container(
                                                color: Colors.grey[300],
                                                child: Icon(Icons.school, size: 48, color: Colors.grey[500])
                                              ),
                                            )
                                          : Container(
                                              color: Colors.grey[300],
                                              child: Center(
                                                child: Icon(Icons.school, size: 48, color: Colors.grey[500]),
                                              ),
                                            ),
                                   ),
                                   Padding(
                                     padding: const EdgeInsets.all(12),
                                     child: Column(
                                       crossAxisAlignment: CrossAxisAlignment.start,
                                       children: [
                                         Text(uni.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                         const SizedBox(height: 4),
                                         Text(uni.country, style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                                         const SizedBox(height: 8),
                                         if (uni.matchScore != null) ...[
                                            Row(
                                              children: [
                                                Container(
                                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                                  decoration: BoxDecoration(
                                                    color: Colors.green.withOpacity(0.1),
                                                    borderRadius: BorderRadius.circular(8),
                                                    border: Border.all(color: Colors.green.withOpacity(0.3)),
                                                  ),
                                                  child: Row(
                                                    mainAxisSize: MainAxisSize.min,
                                                    children: [
                                                      const Icon(Icons.auto_awesome, size: 12, color: Colors.green),
                                                      const SizedBox(width: 4),
                                                      Text(
                                                        '${uni.matchScore}% Match',
                                                        style: const TextStyle(
                                                          color: Colors.green,
                                                          fontSize: 11,
                                                          fontWeight: FontWeight.bold,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                       ],
                                     ),
                                   ),
                                 ],
                               ),
                             );
                          },
                        ),
                      ),
                      SizedBox(height: context.scale(32)),
                    ],
                  );
                },
              ),

              FadeTransition(
                opacity: _staggeredAnimations[4],
                child: const SectionHeader(title: AppStrings.ourSuccessModel),
              ),
              SizedBox(height: context.scale(16)),
              _buildAnimatedSectionStep(5, "Career Assessment"),
              SizedBox(height: context.scale(12)),
              _buildAnimatedSectionStep(6, "University Shortlisting"),
              SizedBox(height: context.scale(12)),
              _buildAnimatedSectionStep(7, "Application Assistance"),
              SizedBox(height: context.scale(12)),
              _buildAnimatedSectionStep(8, "Visa Guidance"),
              SizedBox(height: context.scale(12)),
              _buildAnimatedSectionStep(9, "Pre-Departure Briefing"),
              SizedBox(height: context.scale(12)),
              _buildAnimatedSectionStep(10, "Post-Arrival Support"),
              SizedBox(height: context.scale(AppSpacing.standardPadding)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAnimatedStatCard(
    int index,
    String title,
    String subtitle,
  ) {
    return FadeTransition(
      opacity: _staggeredAnimations[index],
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.2),
          end: Offset.zero,
        ).animate(_staggeredAnimations[index]),
        child: StatCard(title: title, subtitle: subtitle),
      ),
    );
  }

  Widget _buildAnimatedSectionStep(int index, String title) {
    return AnimationUtils.fadeSlide(
      animation: _staggeredAnimations[index],
      child: SectionStep(title: title),
    );
  }
}
