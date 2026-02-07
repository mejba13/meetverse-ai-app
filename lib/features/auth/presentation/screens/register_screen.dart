import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/animated_logo.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/router/route_names.dart';
import '../providers/auth_provider.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    await ref.read(authStateProvider.notifier).register(
      name: _nameController.text.trim(),
      email: _emailController.text.trim(),
      password: _passwordController.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authStateProvider);
    final reduceMotion = MediaQuery.of(context).disableAnimations;

    ref.listen(authStateProvider, (prev, next) {
      if (next.hasError) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(next.error.toString()), backgroundColor: AppColors.error),
        );
      }
    });

    Widget anim(Widget child, int index) {
      if (reduceMotion) return child;
      final delay = Duration(milliseconds: index * 100);
      return child.animate().fadeIn(duration: 300.ms, delay: delay).slideY(begin: 0.05, end: 0, duration: 300.ms, delay: delay);
    }

    return Scaffold(
      appBar: AppBar(leading: const BackButton()),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: reduceMotion
                      ? const AnimatedLogo(size: 64)
                      : const AnimatedLogo(size: 64)
                          .animate()
                          .scaleXY(begin: 0.5, end: 1.0, duration: 500.ms, curve: Curves.easeOutBack)
                          .fadeIn(duration: 400.ms),
                ),
                const SizedBox(height: 20),
                anim(
                  Text('Create Account', style: Theme.of(context).textTheme.headlineLarge),
                  1,
                ),
                AppSpacing.smallGap,
                anim(
                  Text('Join MeetVerse AI today', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary)),
                  2,
                ),
                const SizedBox(height: 32),

                anim(
                  AppTextField(
                    label: 'Full Name',
                    hint: 'John Doe',
                    controller: _nameController,
                    validator: Validators.name,
                    textInputAction: TextInputAction.next,
                    prefixIcon: Icons.person_outlined,
                  ),
                  3,
                ),
                AppSpacing.itemGap,
                anim(
                  AppTextField(
                    label: 'Email',
                    hint: 'you@example.com',
                    controller: _emailController,
                    validator: Validators.email,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    prefixIcon: Icons.email_outlined,
                  ),
                  4,
                ),
                AppSpacing.itemGap,
                anim(
                  AppTextField(
                    label: 'Password',
                    hint: 'Min 8 characters',
                    controller: _passwordController,
                    validator: Validators.password,
                    obscureText: true,
                    textInputAction: TextInputAction.next,
                    prefixIcon: Icons.lock_outlined,
                  ),
                  5,
                ),
                AppSpacing.itemGap,
                anim(
                  AppTextField(
                    label: 'Confirm Password',
                    hint: 'Re-enter password',
                    controller: _confirmController,
                    validator: (val) => Validators.confirmPassword(val, _passwordController.text),
                    obscureText: true,
                    textInputAction: TextInputAction.done,
                    prefixIcon: Icons.lock_outlined,
                    onSubmitted: (_) => _register(),
                  ),
                  6,
                ),
                const SizedBox(height: 32),
                anim(
                  AppButton(
                    label: 'Create Account',
                    onPressed: _register,
                    isLoading: authState.isLoading,
                  ),
                  7,
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('Already have an account?', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary)),
                    TextButton(
                      onPressed: () => context.go(RouteNames.login),
                      child: const Text('Sign In'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
