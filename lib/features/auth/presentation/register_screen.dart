import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/widgets/premium_text_field.dart';
import '../../../core/widgets/gold_gradient_button.dart';
import 'auth_provider.dart';

/// Premium Register Screen - Matching vedascholars.com branding
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen>
    with SingleTickerProviderStateMixin {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  String _selectedRole = 'student';
  bool _isPasswordVisible = false;

  late AnimationController _animController;
  late List<Animation<Offset>> _slideAnimations;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();

    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );

    // Create staggered slide animations for 5 elements
    _slideAnimations = List.generate(
      5,
      (index) => Tween<Offset>(
        begin: const Offset(0, 0.3),
        end: Offset.zero,
      ).animate(
        CurvedAnimation(
          parent: _animController,
          curve: Interval(
            index * 0.08,
            0.4 + (index * 0.08),
            curve: Curves.easeOutCubic,
          ),
        ),
      ),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animController,
        curve: const Interval(0.0, 0.5, curve: Curves.easeIn),
      ),
    );

    _animController.forward();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppGradients.hero, // Navy → Blue gradient
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: AppSpacing.paddingXl,
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Logo
                    FadeTransition(
                      opacity: _fadeAnimation,
                      child: Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          color: AppColors.premiumGold,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.premiumGold.withOpacity(0.3),
                              blurRadius: 20,
                              spreadRadius: 3,
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.school,
                          size: 40,
                          color: AppColors.primaryNavy,
                        ),
                      ),
                    ),

                    SizedBox(height: AppSpacing.xl),

                    // Title
                    SlideTransition(
                      position: _slideAnimations[0],
                      child: FadeTransition(
                        opacity: _fadeAnimation,
                        child: Text(
                          'Create Account',
                          style: AppTypography.heroMedium.copyWith(
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),

                    SizedBox(height: AppSpacing.sm),

                    // Subtitle
                    SlideTransition(
                      position: _slideAnimations[0],
                      child: FadeTransition(
                        opacity: _fadeAnimation,
                        child: Text(
                          'Join us on your journey to success',
                          style: AppTypography.bodyLarge.copyWith(
                            color: Colors.white.withOpacity(0.8),
                          ),
                        ),
                      ),
                    ),

                    SizedBox(height: AppSpacing.huge),

                    // Name Field
                    SlideTransition(
                      position: _slideAnimations[1],
                      child: FadeTransition(
                        opacity: _fadeAnimation,
                        child: PremiumTextFieldDark(
                          controller: _nameController,
                          labelText: 'Full Name',
                          hintText: 'Enter your full name',
                          prefixIcon: Icons.person_outline,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter your name';
                            }
                            return null;
                          },
                        ),
                      ),
                    ),

                    SizedBox(height: AppSpacing.lg),

                    // Email Field
                    SlideTransition(
                      position: _slideAnimations[2],
                      child: FadeTransition(
                        opacity: _fadeAnimation,
                        child: PremiumTextFieldDark(
                          controller: _emailController,
                          labelText: 'Email',
                          hintText: 'Enter your email',
                          prefixIcon: Icons.email_outlined,
                          keyboardType: TextInputType.emailAddress,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter your email';
                            }
                            if (!value.contains('@')) {
                              return 'Please enter a valid email';
                            }
                            return null;
                          },
                        ),
                      ),
                    ),

                    SizedBox(height: AppSpacing.lg),

                    // Password Field
                    SlideTransition(
                      position: _slideAnimations[3],
                      child: FadeTransition(
                        opacity: _fadeAnimation,
                        child: PremiumTextFieldDark(
                          controller: _passwordController,
                          labelText: 'Password',
                          hintText: 'Create a password',
                          prefixIcon: Icons.lock_outline,
                          obscureText: !_isPasswordVisible,
                          suffixIcon: IconButton(
                            icon: Icon(
                              _isPasswordVisible
                                  ? Icons.visibility
                                  : Icons.visibility_off,
                              color: AppColors.premiumGold,
                            ),
                            onPressed: () {
                              setState(() {
                                _isPasswordVisible = !_isPasswordVisible;
                              });
                            },
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter a password';
                            }
                            if (value.length < 6) {
                              return 'Password must be at least 6 characters';
                            }
                            return null;
                          },
                        ),
                      ),
                    ),

                    SizedBox(height: AppSpacing.lg),

                    // Role Dropdown
                    SlideTransition(
                      position: _slideAnimations[4],
                      child: FadeTransition(
                        opacity: _fadeAnimation,
                        child: DropdownButtonFormField<String>(
                          value: _selectedRole,
                          dropdownColor: AppColors.primaryNavy,
                          style: AppTypography.bodyLarge.copyWith(
                            color: Colors.white,
                          ),
                          icon: const Icon(Icons.keyboard_arrow_down, color: AppColors.premiumGold),
                          decoration: InputDecoration(
                            labelText: 'I am a',
                            prefixIcon: const Icon(Icons.work_outline, color: AppColors.premiumGold, size: 20),
                            labelStyle: AppTypography.bodyMedium.copyWith(
                              color: Colors.white.withOpacity(0.7),
                            ),
                            floatingLabelStyle: AppTypography.bodySmall.copyWith(
                              color: AppColors.premiumGold,
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 16,
                            ),
                            filled: true,
                            fillColor: Colors.white.withOpacity(0.1),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                              borderSide: BorderSide(
                                color: Colors.white.withOpacity(0.3),
                                width: 1.5,
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                              borderSide: BorderSide(
                                color: Colors.white.withOpacity(0.3),
                                width: 1.5,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                              borderSide: const BorderSide(
                                color: AppColors.premiumGold,
                                width: 2.0,
                              ),
                            ),
                          ),
                          items: [
                            DropdownMenuItem(
                              value: 'student',
                              child: Text(
                                'Student',
                                style: AppTypography.bodyLarge.copyWith(
                                  color: Colors.white,
                                ),
                              ),
                            ),
                            DropdownMenuItem(
                              value: 'partner',
                              child: Text(
                                'Education Partner',
                                style: AppTypography.bodyLarge.copyWith(
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                          onChanged: (value) {
                            setState(() {
                              _selectedRole = value!;
                            });
                          },
                        ),
                      ),
                    ),

                    SizedBox(height: AppSpacing.xxl),

                    // Register Button
                    SlideTransition(
                      position: _slideAnimations[4],
                      child: FadeTransition(
                        opacity: _fadeAnimation,
                        child: Consumer<AuthProvider>(
                          builder: (context, auth, _) {
                            return Column(
                              children: [
                                if (auth.error != null)
                                  Container(
                                    margin: EdgeInsets.only(bottom: AppSpacing.lg),
                                    padding: AppSpacing.paddingMd,
                                    decoration: BoxDecoration(
                                      color: AppColors.error.withOpacity(0.15),
                                      borderRadius:
                                          BorderRadius.circular(AppSpacing.radiusMd),
                                      border: Border.all(color: AppColors.error),
                                    ),
                                    child: Row(
                                      children: [
                                        const Icon(Icons.error_outline,
                                            color: AppColors.error),
                                        SizedBox(width: AppSpacing.sm),
                                        Expanded(
                                          child: Text(
                                            auth.error!,
                                            style: AppTypography.bodySmall.copyWith(
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                GoldGradientButton(
                                  text: 'Create Account',
                                  isLoading: auth.isLoading,
                                  icon: Icons.person_add,
                                  onPressed: () async {
                                    if (_formKey.currentState!.validate()) {
                                      await auth.register(
                                        _nameController.text.trim(),
                                        _emailController.text.trim(),
                                        _passwordController.text,
                                        _selectedRole,
                                      );
                                      if (context.mounted && auth.error == null) {
                                        Navigator.pop(context); // Go back to login
                                      }
                                    }
                                  },
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                    ),

                    SizedBox(height: AppSpacing.xl),

                    // Login Link
                    SlideTransition(
                      position: _slideAnimations[4],
                      child: FadeTransition(
                        opacity: _fadeAnimation,
                        child: TextButton(
                          onPressed: () {
                            Navigator.pop(context);
                          },
                          child: RichText(
                            text: TextSpan(
                              style: AppTypography.bodyMedium.copyWith(
                                color: Colors.white.withOpacity(0.8),
                              ),
                              children: [
                                const TextSpan(text: 'Already have an account? '),
                                TextSpan(
                                  text: 'Sign In',
                                  style: AppTypography.bodyMedium.copyWith(
                                    color: AppColors.premiumGold,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
