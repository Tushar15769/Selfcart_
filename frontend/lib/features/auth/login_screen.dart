import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/utils/validators.dart';
import '../../providers/auth_provider.dart';
import 'auth_widgets.dart';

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
      Validators.validateEmail(email) == null &&
      Validators.validatePassword(password) == null;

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
  @override
  LoginFormState build() => const LoginFormState();

  void setEmail(String value) {
    state = state.copyWith(
      email: value,
      emailError: () =>
          state.showValidationErrors ? Validators.validateEmail(value) : null,
      errorMessage: () => null,
      loginSucceeded: false,
    );
  }

  void setPassword(String value) {
    state = state.copyWith(
      password: value,
      passwordError: () => state.showValidationErrors
          ? Validators.validatePassword(value)
          : null,
      errorMessage: () => null,
      loginSucceeded: false,
    );
  }

  void togglePasswordVisibility() {
    state = state.copyWith(obscurePassword: !state.obscurePassword);
  }

  Future<void> submit() async {
    debugPrint("Login button pressed");

    final emailError = Validators.validateEmail(state.email);
    final passwordError = Validators.validatePassword(state.password);

    state = state.copyWith(
      showValidationErrors: true,
      emailError: () => emailError,
      passwordError: () => passwordError,
      errorMessage: () => null,
      loginSucceeded: false,
    );

    if (emailError != null || passwordError != null) {
      debugPrint("Login validation failed");
      return;
    }

    debugPrint("Login validation passed");
    state = state.copyWith(isLoading: true);

    debugPrint("Calling AuthProvider login");
    final success = await ref.read(authProvider.notifier).login(
          email: state.email,
          password: state.password,
        );

    final authState = ref.read(authProvider);

    if (success) {
      debugPrint("Navigation to Home from login");
      state = state.copyWith(isLoading: false, loginSucceeded: true);
    } else {
      debugPrint("Login failed with error: ${authState.errorMessage}");
      state = state.copyWith(
        isLoading: false,
        errorMessage: () =>
            authState.errorMessage ??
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
                if (!formState.isLoading) {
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
              onPressed: formState.isLoading ? null : notifier.submit,
            ),
            const SizedBox(height: 28),
            const AuthOrDivider(),
            const SizedBox(height: 20),
            AuthSocialButtons(
              enabled: !formState.isLoading,
              onGooglePressed: () async {
                debugPrint("Login screen callback");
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
              prompt: "Don't have an account? ",
              actionLabel: 'Sign up',
              onPressed:
                  formState.isLoading ? null : () => context.go('/login'),
            ),
          ],
        ),
      ),
    );
  }
}
