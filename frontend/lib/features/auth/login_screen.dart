import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:selfcart/features/auth/auth_widgets.dart';

class LoginFormState {
  const LoginFormState({
    this.email = '',
    this.password = '',
    this.isLoading = false,
    this.errorMessage,
    this.emailError,
    this.passwordError,
    this.obscurePassword = true,
    this.showValidationErrors = false,
    this.loginSucceeded = false,
  });

  final String email;
  final String password;
  final bool isLoading;
  final String? errorMessage;
  final String? emailError;
  final String? passwordError;
  final bool obscurePassword;
  final bool showValidationErrors;
  final bool loginSucceeded;

  bool get isFormValid =>
      LoginFormNotifier.validateEmail(email) == null &&
      LoginFormNotifier.validatePassword(password) == null;

  LoginFormState copyWith({
    String? email,
    String? password,
    bool? isLoading,
    String? Function()? errorMessage,
    String? Function()? emailError,
    String? Function()? passwordError,
    bool? obscurePassword,
    bool? showValidationErrors,
    bool? loginSucceeded,
  }) {
    return LoginFormState(
      email: email ?? this.email,
      password: password ?? this.password,
      isLoading: isLoading ?? this.isLoading,
      errorMessage:
          errorMessage != null ? errorMessage() : this.errorMessage,
      emailError: emailError != null ? emailError() : this.emailError,
      passwordError:
          passwordError != null ? passwordError() : this.passwordError,
      obscurePassword: obscurePassword ?? this.obscurePassword,
      showValidationErrors:
          showValidationErrors ?? this.showValidationErrors,
      loginSucceeded: loginSucceeded ?? this.loginSucceeded,
    );
  }
}

class LoginFormNotifier extends AutoDisposeNotifier<LoginFormState> {
  static final _emailRegex = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

  @override
  LoginFormState build() => const LoginFormState();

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

  void setEmail(String value) {
    state = state.copyWith(
      email: value,
      emailError: () => state.showValidationErrors ? validateEmail(value) : null,
      errorMessage: () => null,
      loginSucceeded: false,
    );
  }

  void setPassword(String value) {
    state = state.copyWith(
      password: value,
      passwordError: () =>
          state.showValidationErrors ? validatePassword(value) : null,
      errorMessage: () => null,
      loginSucceeded: false,
    );
  }

  void togglePasswordVisibility() {
    state = state.copyWith(obscurePassword: !state.obscurePassword);
  }

  Future<void> submit() async {
    final emailError = validateEmail(state.email);
    final passwordError = validatePassword(state.password);

    state = state.copyWith(
      showValidationErrors: true,
      emailError: () => emailError,
      passwordError: () => passwordError,
      errorMessage: () => null,
      loginSucceeded: false,
    );

    if (emailError != null || passwordError != null) {
      return;
    }

    state = state.copyWith(isLoading: true);

    await Future<void>.delayed(const Duration(milliseconds: 1200));

    final success = Random().nextBool();

    if (success) {
      state = state.copyWith(isLoading: false, loginSucceeded: true);
    } else {
      state = state.copyWith(
        isLoading: false,
        errorMessage: () =>
            'Login failed. Please check your credentials and try again.',
      );
    }
  }
}

final loginFormProvider =
    NotifierProvider.autoDispose<LoginFormNotifier, LoginFormState>(
  LoginFormNotifier.new,
);

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  late final TextEditingController _emailController;
  late final TextEditingController _passwordController;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController();
    _passwordController = TextEditingController();

    ref.listenManual(loginFormProvider, (previous, next) {
      if (next.loginSucceeded && previous?.loginSucceeded != true) {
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
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final formState = ref.watch(loginFormProvider);
    final notifier = ref.read(loginFormProvider.notifier);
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
              'Welcome back',
              style: TextStyle(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.bold,
                height: 1.2,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Log in to continue',
              style: TextStyle(
                color: AuthColors.muted,
                fontSize: 16,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 32),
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
              textInputAction: TextInputAction.done,
              style: const TextStyle(color: Colors.white, fontSize: 16),
              decoration: authFieldDecoration(
                label: 'Password',
                suffixIcon: IconButton(
                  onPressed: notifier.togglePasswordVisibility,
                  icon: Icon(
                    formState.obscurePassword
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    color: AuthColors.muted,
                    size: 22,
                  ),
                ),
              ),
              onChanged: notifier.setPassword,
              onSubmitted: (_) {
                if (formState.isFormValid && !formState.isLoading) {
                  notifier.submit();
                }
              },
            ),
            if (formState.showValidationErrors &&
                formState.passwordError != null)
              AuthFieldError(message: formState.passwordError!),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () {},
                style: TextButton.styleFrom(
                  minimumSize: const Size(48, 48),
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text(
                  'Forgot password?',
                  style: TextStyle(
                    color: AuthColors.accent,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            AuthPrimaryButton(
              label: 'Log In',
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
              prompt: "Don't have an account? ",
              actionLabel: 'Sign up',
              onPressed:
                  formState.isLoading ? null : () => context.go('/signup'),
            ),
          ],
        ),
      ),
    );
  }
}
