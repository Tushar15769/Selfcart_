import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:selfcart/features/auth/auth_widgets.dart';

class SignupFormState {
  const SignupFormState({
    this.name = '',
    this.email = '',
    this.password = '',
    this.confirmPassword = '',
    this.isLoading = false,
    this.errorMessage,
    this.nameError,
    this.emailError,
    this.passwordError,
    this.confirmPasswordError,
    this.obscurePassword = true,
    this.obscureConfirmPassword = true,
    this.showValidationErrors = false,
    this.signupSucceeded = false,
  });

  final String name;
  final String email;
  final String password;
  final String confirmPassword;
  final bool isLoading;
  final String? errorMessage;
  final String? nameError;
  final String? emailError;
  final String? passwordError;
  final String? confirmPasswordError;
  final bool obscurePassword;
  final bool obscureConfirmPassword;
  final bool showValidationErrors;
  final bool signupSucceeded;

  bool get isFormValid =>
      SignupFormNotifier.validateName(name) == null &&
      SignupFormNotifier.validateEmail(email) == null &&
      SignupFormNotifier.validatePassword(password) == null &&
      SignupFormNotifier.validateConfirmPassword(password, confirmPassword) ==
          null;

  SignupFormState copyWith({
    String? name,
    String? email,
    String? password,
    String? confirmPassword,
    bool? isLoading,
    String? Function()? errorMessage,
    String? Function()? nameError,
    String? Function()? emailError,
    String? Function()? passwordError,
    String? Function()? confirmPasswordError,
    bool? obscurePassword,
    bool? obscureConfirmPassword,
    bool? showValidationErrors,
    bool? signupSucceeded,
  }) {
    return SignupFormState(
      name: name ?? this.name,
      email: email ?? this.email,
      password: password ?? this.password,
      confirmPassword: confirmPassword ?? this.confirmPassword,
      isLoading: isLoading ?? this.isLoading,
      errorMessage:
          errorMessage != null ? errorMessage() : this.errorMessage,
      nameError: nameError != null ? nameError() : this.nameError,
      emailError: emailError != null ? emailError() : this.emailError,
      passwordError:
          passwordError != null ? passwordError() : this.passwordError,
      confirmPasswordError: confirmPasswordError != null
          ? confirmPasswordError()
          : this.confirmPasswordError,
      obscurePassword: obscurePassword ?? this.obscurePassword,
      obscureConfirmPassword:
          obscureConfirmPassword ?? this.obscureConfirmPassword,
      showValidationErrors:
          showValidationErrors ?? this.showValidationErrors,
      signupSucceeded: signupSucceeded ?? this.signupSucceeded,
    );
  }
}

class SignupFormNotifier extends AutoDisposeNotifier<SignupFormState> {
  static final _emailRegex = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

  @override
  SignupFormState build() => const SignupFormState();

  static String? validateName(String value) {
    if (value.trim().isEmpty) {
      return 'Name is required';
    }
    return null;
  }

  static String? validateEmail(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      return 'Email is required';
    }
    if (!_emailRegex.hasMatch(trimmed)) {
      return 'Enter a valid email address';
    }
    return null;
  }

  static String? validatePassword(String value) {
    if (value.isEmpty) {
      return 'Password is required';
    }
    if (value.length < 8) {
      return 'Password must be at least 8 characters';
    }
    return null;
  }

  static String? validateConfirmPassword(String password, String confirm) {
    if (confirm.isEmpty) {
      return 'Please confirm your password';
    }
    if (confirm != password) {
      return 'Passwords do not match';
    }
    return null;
  }

  void setName(String value) {
    state = state.copyWith(
      name: value,
      nameError: () =>
          state.showValidationErrors ? validateName(value) : null,
      errorMessage: () => null,
      signupSucceeded: false,
    );
  }

  void setEmail(String value) {
    state = state.copyWith(
      email: value,
      emailError: () =>
          state.showValidationErrors ? validateEmail(value) : null,
      errorMessage: () => null,
      signupSucceeded: false,
    );
  }

  void setPassword(String value) {
    state = state.copyWith(
      password: value,
      passwordError: () =>
          state.showValidationErrors ? validatePassword(value) : null,
      confirmPasswordError: () => state.showValidationErrors
          ? validateConfirmPassword(value, state.confirmPassword)
          : null,
      errorMessage: () => null,
      signupSucceeded: false,
    );
  }

  void setConfirmPassword(String value) {
    state = state.copyWith(
      confirmPassword: value,
      confirmPasswordError: () => state.showValidationErrors
          ? validateConfirmPassword(state.password, value)
          : null,
      errorMessage: () => null,
      signupSucceeded: false,
    );
  }

  void togglePasswordVisibility() {
    state = state.copyWith(obscurePassword: !state.obscurePassword);
  }

  void toggleConfirmPasswordVisibility() {
    state = state.copyWith(
      obscureConfirmPassword: !state.obscureConfirmPassword,
    );
  }

  Future<void> submit() async {
    final nameError = validateName(state.name);
    final emailError = validateEmail(state.email);
    final passwordError = validatePassword(state.password);
    final confirmPasswordError =
        validateConfirmPassword(state.password, state.confirmPassword);

    state = state.copyWith(
      showValidationErrors: true,
      nameError: () => nameError,
      emailError: () => emailError,
      passwordError: () => passwordError,
      confirmPasswordError: () => confirmPasswordError,
      errorMessage: () => null,
      signupSucceeded: false,
    );

    if (nameError != null ||
        emailError != null ||
        passwordError != null ||
        confirmPasswordError != null) {
      return;
    }

    state = state.copyWith(isLoading: true);

    await Future<void>.delayed(const Duration(milliseconds: 1200));

    final success = Random().nextBool();

    if (success) {
      state = state.copyWith(isLoading: false, signupSucceeded: true);
    } else {
      state = state.copyWith(
        isLoading: false,
        errorMessage: () =>
            'Sign up failed. Please try again or use another email.',
      );
    }
  }
}

final signupFormProvider =
    NotifierProvider.autoDispose<SignupFormNotifier, SignupFormState>(
  SignupFormNotifier.new,
);

class SignupScreen extends ConsumerStatefulWidget {
  const SignupScreen({super.key});

  @override
  ConsumerState<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends ConsumerState<SignupScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _passwordController;
  late final TextEditingController _confirmPasswordController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _emailController = TextEditingController();
    _passwordController = TextEditingController();
    _confirmPasswordController = TextEditingController();

    ref.listenManual(signupFormProvider, (previous, next) {
      if (next.signupSucceeded && previous?.signupSucceeded != true) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            context.go('/home');
          }
        });
      }
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Widget _passwordToggle({
    required bool obscure,
    required VoidCallback onPressed,
  }) {
    return IconButton(
      onPressed: onPressed,
      icon: Icon(
        obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
        color: AuthColors.muted,
        size: 22,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final formState = ref.watch(signupFormProvider);
    final notifier = ref.read(signupFormProvider.notifier);
    final padding = authHorizontalPadding(context);

    return AuthScaffold(
      errorMessage: formState.errorMessage,
      child: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: EdgeInsets.fromLTRB(
          padding,
          8,
          padding,
          24 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AuthCloseButton(onPressed: () => context.go('/')),
            const SizedBox(height: 24),
            const Text(
              'Create account',
              style: TextStyle(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.bold,
                height: 1.2,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Sign up to get started',
              style: TextStyle(
                color: AuthColors.muted,
                fontSize: 16,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 32),
            TextField(
              controller: _nameController,
              textInputAction: TextInputAction.next,
              textCapitalization: TextCapitalization.words,
              style: const TextStyle(color: Colors.white, fontSize: 16),
              decoration: authFieldDecoration(label: 'Full name'),
              onChanged: notifier.setName,
            ),
            if (formState.showValidationErrors && formState.nameError != null)
              AuthFieldError(message: formState.nameError!),
            const SizedBox(height: 16),
            TextField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autocorrect: false,
              style: const TextStyle(color: Colors.white, fontSize: 16),
              decoration: authFieldDecoration(label: 'Email'),
              onChanged: notifier.setEmail,
            ),
            if (formState.showValidationErrors && formState.emailError != null)
              AuthFieldError(message: formState.emailError!),
            const SizedBox(height: 16),
            TextField(
              controller: _passwordController,
              obscureText: formState.obscurePassword,
              textInputAction: TextInputAction.next,
              style: const TextStyle(color: Colors.white, fontSize: 16),
              decoration: authFieldDecoration(
                label: 'Password',
                suffixIcon: _passwordToggle(
                  obscure: formState.obscurePassword,
                  onPressed: notifier.togglePasswordVisibility,
                ),
              ),
              onChanged: notifier.setPassword,
            ),
            if (formState.showValidationErrors &&
                formState.passwordError != null)
              AuthFieldError(message: formState.passwordError!),
            const SizedBox(height: 16),
            TextField(
              controller: _confirmPasswordController,
              obscureText: formState.obscureConfirmPassword,
              textInputAction: TextInputAction.done,
              style: const TextStyle(color: Colors.white, fontSize: 16),
              decoration: authFieldDecoration(
                label: 'Confirm password',
                suffixIcon: _passwordToggle(
                  obscure: formState.obscureConfirmPassword,
                  onPressed: notifier.toggleConfirmPasswordVisibility,
                ),
              ),
              onChanged: notifier.setConfirmPassword,
              onSubmitted: (_) {
                if (formState.isFormValid && !formState.isLoading) {
                  notifier.submit();
                }
              },
            ),
            if (formState.showValidationErrors &&
                formState.confirmPasswordError != null)
              AuthFieldError(message: formState.confirmPasswordError!),
            const SizedBox(height: 24),
            AuthPrimaryButton(
              label: 'Sign Up',
              isLoading: formState.isLoading,
              onPressed: formState.isFormValid && !formState.isLoading
                  ? notifier.submit
                  : null,
            ),
            const SizedBox(height: 28),
            const AuthOrDivider(),
            const SizedBox(height: 20),
            AuthSocialButtons(enabled: !formState.isLoading),
            const SizedBox(height: 32),
            AuthSwitchLink(
              prompt: 'Already have an account? ',
              actionLabel: 'Log in',
              onPressed:
                  formState.isLoading ? null : () => context.go('/login'),
            ),
          ],
        ),
      ),
    );
  }
}
