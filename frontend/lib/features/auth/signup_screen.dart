import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/utils/validators.dart';
import '../../providers/auth_provider.dart';
import 'auth_widgets.dart';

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
      Validators.validateName(name) == null &&
      Validators.validateEmail(email) == null &&
      Validators.validatePassword(password) == null &&
      Validators.validateConfirmPassword(password, confirmPassword) == null;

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
  @override
  SignupFormState build() => const SignupFormState();

  void setName(String value) {
    state = state.copyWith(
      name: value,
      nameError: () =>
          state.showValidationErrors ? Validators.validateName(value) : null,
      errorMessage: () => null,
      signupSucceeded: false,
    );
  }

  void setEmail(String value) {
    state = state.copyWith(
      email: value,
      emailError: () =>
          state.showValidationErrors ? Validators.validateEmail(value) : null,
      errorMessage: () => null,
      signupSucceeded: false,
    );
  }

  void setPassword(String value) {
    state = state.copyWith(
      password: value,
      passwordError: () => state.showValidationErrors
          ? Validators.validatePassword(value)
          : null,
      confirmPasswordError: () => state.showValidationErrors
          ? Validators.validateConfirmPassword(value, state.confirmPassword)
          : null,
      errorMessage: () => null,
      signupSucceeded: false,
    );
  }

  void setConfirmPassword(String value) {
    state = state.copyWith(
      confirmPassword: value,
      confirmPasswordError: () => state.showValidationErrors
          ? Validators.validateConfirmPassword(state.password, value)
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
    debugPrint("Signup button pressed");

    final nameError = Validators.validateName(state.name);
    final emailError = Validators.validateEmail(state.email);
    final passwordError = Validators.validatePassword(state.password);
    final confirmPasswordError =
        Validators.validateConfirmPassword(state.password, state.confirmPassword);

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
      debugPrint(
          "Validation failed: nameError=$nameError, emailError=$emailError, passwordError=$passwordError, confirmPasswordError=$confirmPasswordError");
      return;
    }

    debugPrint("Validation passed");
    state = state.copyWith(isLoading: true);

    debugPrint("Calling AuthProvider");
    final success = await ref.read(authProvider.notifier).signUp(
          name: state.name,
          email: state.email,
          password: state.password,
        );

    final authState = ref.read(authProvider);

    if (success) {
      debugPrint("Navigation to Home");
      state = state.copyWith(isLoading: false, signupSucceeded: true);
    } else {
      debugPrint("Signup failed with error: ${authState.errorMessage}");
      state = state.copyWith(
        isLoading: false,
        errorMessage: () =>
            authState.errorMessage ??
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
        debugPrint("Navigation to Home triggered via GoRouter");
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            context.go('/home');
          }
        });
      }
      if (next.errorMessage != null &&
          next.errorMessage != previous?.errorMessage) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(next.errorMessage!),
                backgroundColor: AuthColors.error,
              ),
            );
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
                if (!formState.isLoading) {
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
              onPressed: formState.isLoading ? null : notifier.submit,
            ),
            const SizedBox(height: 28),
            const AuthOrDivider(),
            const SizedBox(height: 20),
            AuthSocialButtons(
              enabled: !formState.isLoading,
              onGooglePressed: () async {
                debugPrint("Signup screen callback");
                final success = await ref
                    .read(authProvider.notifier)
                    .signInWithGoogle();
                if (success && context.mounted) {
                  context.go('/home');
                }
              },
            ),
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
