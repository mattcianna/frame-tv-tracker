import 'dart:async';

import 'package:auth_repository/auth_repository.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frame/features/auth/bloc/auth_cubit.dart';
import 'package:frame/features/auth/bloc/auth_state.dart';
import 'package:frame/l10n/l10n.dart';
import 'package:frame_ui/frame_ui.dart';

/// {@template login_page}
/// Presentation page for user authentication, registration, and
/// saved-account switching in the Cinema Slate & Electric Amber style.
/// {@endtemplate}
class LoginPage extends StatelessWidget {
  /// {@macro login_page}
  const new({
    this.showDevQuickLogin = false,
    this.prefilledEmail,
    this.onSuccess,
    super.key,
  });

  /// Whether to display the QA Test Account login button.
  final bool showDevQuickLogin;

  /// Optional email address to prefill in the email input field.
  final String? prefilledEmail;

  /// Callback executed when authentication succeeds.
  final VoidCallback? onSuccess;

  @override
  Widget build(BuildContext context) {
    // If an AuthCubit is already supplied (e.g. in unit/widget tests), reuse it.
    final existingCubit = context.readOrNull<AuthCubit>();
    if (existingCubit != null) {
      return LoginView(
        showDevQuickLogin: showDevQuickLogin,
        prefilledEmail: prefilledEmail,
        onSuccess: onSuccess,
      );
    }

    return BlocProvider(
      create: (context) =>
          AuthCubit(authRepository: context.read<AuthRepository>()),
      child: LoginView(
        showDevQuickLogin: showDevQuickLogin,
        prefilledEmail: prefilledEmail,
        onSuccess: onSuccess,
      ),
    );
  }
}

/// Extension helper to look up a cubit/bloc if available in [BuildContext].
extension on BuildContext {
  T? readOrNull<T>() {
    try {
      return read<T>();
    } on Object {
      return null;
    }
  }
}

/// {@template login_view}
/// Interactive form and switcher view for authentication.
/// {@endtemplate}
class LoginView extends StatefulWidget {
  /// {@macro login_view}
  const new({
    this.showDevQuickLogin = false,
    this.prefilledEmail,
    this.onSuccess,
    super.key,
  });

  /// Whether to display the QA Test Account button.
  final bool showDevQuickLogin;

  /// Optional prefilled email address.
  final String? prefilledEmail;

  /// Callback executed when authentication succeeds.
  final VoidCallback? onSuccess;

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _emailController;
  late final TextEditingController _passwordController;
  late final TextEditingController _displayNameController;
  final _passwordFocusNode = FocusNode();
  bool _obscurePassword = true;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController(text: widget.prefilledEmail ?? '');
    _passwordController = TextEditingController();
    _displayNameController = TextEditingController();
  }

  @override
  void didUpdateWidget(covariant LoginView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.prefilledEmail != null &&
        widget.prefilledEmail != oldWidget.prefilledEmail &&
        _emailController.text.isEmpty) {
      _emailController.text = widget.prefilledEmail!;
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _displayNameController.dispose();
    _passwordFocusNode.dispose();
    super.dispose();
  }

  void _submit(AuthState state) {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    unawaited(
      context.read<AuthCubit>().submitCredentials(
        email: _emailController.text,
        password: _passwordController.text,
        displayName: state.isSignUp ? _displayNameController.text : null,
      ),
    );
  }

  void _onSavedAccountTapped(SavedAccount account) {
    if (account.providerId == 'google.com') {
      unawaited(
        context.read<AuthCubit>().signInWithGoogle(loginHint: account.email),
      );
    } else {
      setState(() {
        _emailController.text = account.email;
      });
      final cubit = context.read<AuthCubit>();
      if (cubit.state.isSignUp) {
        cubit.toggleMode();
      }
      _passwordFocusNode.requestFocus();
    }
  }

  String _getAuthErrorMessage(BuildContext context, AuthErrorCode code) {
    final l10n = context.l10n;
    return switch (code) {
      AuthErrorCode.invalidCredentials => l10n.authInvalidCredentialsError,
      AuthErrorCode.emailAlreadyInUse => l10n.authEmailAlreadyInUseError,
      AuthErrorCode.weakPassword => l10n.authWeakPasswordError,
      AuthErrorCode.googleCancelled => l10n.authGoogleCancelledError,
      AuthErrorCode.network => l10n.authNetworkError,
      AuthErrorCode.unknown => l10n.authUnknownError,
    };
  }

  Widget _buildErrorBanner(BuildContext context, AuthErrorCode code) {
    final message = _getAuthErrorMessage(context, code);
    final spacing = context.frameSpacing;
    final colors = context.colorScheme;

    return Semantics(
      container: true,
      liveRegion: true,
      child: Container(
        key: const Key('auth_error_banner'),
        margin: EdgeInsetsDirectional.only(bottom: spacing.md),
        padding: spacing.allMd,
        decoration: BoxDecoration(
          color: colors.errorContainer,
          borderRadius: BorderRadiusDirectional.circular(spacing.xs)
              .resolve(Directionality.of(context)),
          border: Border.all(color: colors.error.withValues(alpha: 0.3)),
        ),
        child: Row(
          children: [
            Icon(Icons.error_outline_rounded, color: colors.onErrorContainer),
            SizedBox(width: spacing.sm),
            Expanded(
              child: Text(
                message,
                style: context.textTheme.bodyMedium?.copyWith(
                  color: colors.onErrorContainer,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSavedAccountsSwitcher(
    BuildContext context,
    List<SavedAccount> accounts,
  ) {
    final colors = context.colorScheme;
    final spacing = context.frameSpacing;

    return Container(
      key: const Key('auth_saved_accounts_section'),
      margin: EdgeInsetsDirectional.only(bottom: spacing.lg),
      padding: spacing.allMd,
      decoration: BoxDecoration(
        color: colors.surfaceContainer,
        borderRadius: BorderRadiusDirectional.circular(16)
            .resolve(Directionality.of(context)),
        border: Border.all(
          color: context.frameColors.cinemaBorder.withValues(alpha: 0.5),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(
                Icons.switch_account_rounded,
                size: 20,
                color: colors.primary,
              ),
              SizedBox(width: spacing.xs),
              Expanded(
                child: Text(
                  'Saved Accounts',
                  style: context.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: colors.onSurface,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: spacing.sm),
          ...accounts.map((account) {
            final isGoogle = account.providerId == 'google.com';
            final avatarInitial = account.email.isNotEmpty
                ? account.email[0].toUpperCase()
                : '?';

            return Padding(
              padding: EdgeInsetsDirectional.only(bottom: spacing.xs),
              child: Material(
                color: colors.surfaceContainerHigh,
                borderRadius: BorderRadiusDirectional.circular(12)
                    .resolve(Directionality.of(context)),
                child: InkWell(
                  key: Key('saved_account_tile_${account.uid}'),
                  borderRadius: BorderRadiusDirectional.circular(12)
                      .resolve(Directionality.of(context)),
                  onTap: () => _onSavedAccountTapped(account),
                  child: Padding(
                    padding: EdgeInsetsDirectional.symmetric(
                      horizontal: spacing.sm,
                      vertical: spacing.xs,
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 18,
                          backgroundColor: colors.primaryContainer,
                          child: Text(
                            avatarInitial,
                            style: context.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: colors.onPrimaryContainer,
                            ),
                          ),
                        ),
                        SizedBox(width: spacing.sm),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                account.displayName?.isNotEmpty == true
                                    ? account.displayName!
                                    : account.email,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: context.textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: colors.onSurface,
                                ),
                              ),
                              Row(
                                children: [
                                  if (isGoogle)
                                    Padding(
                                      padding: EdgeInsetsDirectional.only(
                                        end: spacing.xxs,
                                      ),
                                      child: Icon(
                                        Icons.g_mobiledata_rounded,
                                        size: 16,
                                        color: colors.primary,
                                      ),
                                    ),
                                  Expanded(
                                    child: Text(
                                      account.displayName?.isNotEmpty == true
                                          ? account.email
                                          : (isGoogle
                                                ? 'Google Account'
                                                : 'Email & Password'),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: context.textTheme.bodySmall
                                          ?.copyWith(
                                            color: colors.onSurfaceVariant,
                                          ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          key: Key('remove_saved_account_${account.uid}'),
                          icon: Icon(
                            Icons.close_rounded,
                            size: 18,
                            color: colors.onSurfaceVariant,
                          ),
                          tooltip: 'Remove account',
                          constraints: const BoxConstraints(
                            minWidth: 48,
                            minHeight: 48,
                          ),
                          onPressed: () {
                            unawaited(
                              context.read<AuthCubit>().removeSavedAccount(
                                account.uid,
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final spacing = context.frameSpacing;
    final colors = context.colorScheme;
    final showDev =
        widget.showDevQuickLogin ||
        (kDebugMode || const bool.fromEnvironment('USE_FIREBASE_EMULATOR'));

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: spacing.horizontalLg.add(spacing.verticalMd),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: BlocConsumer<AuthCubit, AuthState>(
                listener: (context, state) {
                  if (state.isSuccess) {
                    widget.onSuccess?.call();
                  } else if (state.isFailure && state.errorCode != null) {
                    final message = _getAuthErrorMessage(
                      context,
                      state.errorCode!,
                    );
                    unawaited(
                      SemanticsService.sendAnnouncement(
                        View.of(context),
                        message,
                        Directionality.of(context),
                      ),
                    );
                  }
                },
                builder: (context, state) {
                  return Form(
                    key: _formKey,
                    child: AutofillGroup(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Center(
                            child: ClipRRect(
                              borderRadius: BorderRadiusDirectional.circular(20)
                                  .resolve(Directionality.of(context)),
                              child: Image.asset(
                                'assets/branding/frame_app_icon.png',
                                width: 72,
                                height: 72,
                                fit: BoxFit.contain,
                                excludeFromSemantics: true,
                                errorBuilder: (ctx, err, stack) => Container(
                                  width: 72,
                                  height: 72,
                                  decoration: BoxDecoration(
                                    color: colors.primaryContainer,
                                    borderRadius:
                                        BorderRadiusDirectional.circular(
                                          20,
                                        ).resolve(Directionality.of(context)),
                                  ),
                                  child: Icon(
                                    Icons.movie_filter_rounded,
                                    size: 40,
                                    color: colors.onPrimaryContainer,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          SizedBox(height: spacing.md),
                          Semantics(
                            header: true,
                            child: Text(
                              FrameBrand.appName,
                              style: context.textTheme.headlineMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: colors.onSurface,
                                letterSpacing: -0.5,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                          SizedBox(height: spacing.xxs),
                          Text(
                            l10n.appTagline,
                            style: context.textTheme.bodyMedium?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          SizedBox(height: spacing.lg),

                          // Saved Accounts Section
                          if (state.hasSavedAccounts)
                            _buildSavedAccountsSwitcher(
                              context,
                              state.savedAccounts,
                            ),

                          // Auth Card
                          Container(
                            padding: spacing.allLg,
                            decoration: BoxDecoration(
                              color: colors.surfaceContainer,
                              borderRadius: BorderRadiusDirectional.circular(24)
                                  .resolve(Directionality.of(context)),
                              border: Border.all(
                                color: context.frameColors.cinemaBorder
                                    .withValues(alpha: 0.7),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Semantics(
                                  header: true,
                                  child: Text(
                                    state.isSignUp
                                        ? l10n.signUpTitle
                                        : l10n.loginTitle,
                                    style: context.textTheme.titleLarge
                                        ?.copyWith(
                                          fontWeight: FontWeight.bold,
                                          color: colors.onSurface,
                                        ),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                                SizedBox(height: spacing.lg),
                                if (state.isFailure && state.errorCode != null)
                                  _buildErrorBanner(context, state.errorCode!),
                                TextFormField(
                                  key: const Key('auth_email_input'),
                                  controller: _emailController,
                                  keyboardType: TextInputType.emailAddress,
                                  autofillHints: const [AutofillHints.email],
                                  textInputAction: TextInputAction.next,
                                  decoration: InputDecoration(
                                    labelText: l10n.emailLabel,
                                    prefixIcon: const Icon(
                                      Icons.email_outlined,
                                    ),
                                  ),
                                  validator: (value) {
                                    if (value == null || value.trim().isEmpty) {
                                      return l10n.authEmailRequiredError;
                                    }
                                    return null;
                                  },
                                ),
                                SizedBox(height: spacing.md),
                                TextFormField(
                                  key: const Key('auth_password_input'),
                                  focusNode: _passwordFocusNode,
                                  controller: _passwordController,
                                  obscureText: _obscurePassword,
                                  autofillHints: [
                                    if (state.isSignUp)
                                      AutofillHints.newPassword
                                    else
                                      AutofillHints.password,
                                  ],
                                  textInputAction: state.isSignUp
                                      ? TextInputAction.next
                                      : TextInputAction.done,
                                  onFieldSubmitted: (_) => _submit(state),
                                  decoration: InputDecoration(
                                    labelText: l10n.passwordLabel,
                                    prefixIcon: const Icon(Icons.lock_outline),
                                    suffixIcon: IconButton(
                                      tooltip: _obscurePassword
                                          ? l10n.showPasswordTooltip
                                          : l10n.hidePasswordTooltip,
                                      icon: Icon(
                                        _obscurePassword
                                            ? Icons.visibility_outlined
                                            : Icons.visibility_off_outlined,
                                      ),
                                      onPressed: () {
                                        setState(() {
                                          _obscurePassword = !_obscurePassword;
                                        });
                                      },
                                    ),
                                  ),
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return l10n.authPasswordRequiredError;
                                    }
                                    return null;
                                  },
                                ),
                                if (state.isSignUp) ...[
                                  SizedBox(height: spacing.md),
                                  TextFormField(
                                    key: const Key('auth_display_name_input'),
                                    controller: _displayNameController,
                                    autofillHints: const [AutofillHints.name],
                                    textInputAction: TextInputAction.done,
                                    onFieldSubmitted: (_) => _submit(state),
                                    decoration: InputDecoration(
                                      labelText: l10n.displayNameLabel,
                                      prefixIcon: const Icon(
                                        Icons.person_outline,
                                      ),
                                    ),
                                  ),
                                ],
                                SizedBox(height: spacing.lg),
                                FilledButton(
                                  key: const Key('auth_submit_button'),
                                  style: FilledButton.styleFrom(
                                    minimumSize: const Size.fromHeight(48),
                                  ),
                                  onPressed: state.isSubmitting
                                      ? null
                                      : () => _submit(state),
                                  child: state.isSubmitting
                                      ? _SubmitLoadingIndicator(
                                          label: l10n.loadingLabel,
                                        )
                                      : Text(
                                          state.isSignUp
                                              ? l10n.signUpButton
                                              : l10n.signInButton,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                ),
                                SizedBox(height: spacing.sm),
                                TextButton(
                                  key: const Key('auth_toggle_mode_button'),
                                  style: TextButton.styleFrom(
                                    minimumSize: const Size.fromHeight(48),
                                  ),
                                  onPressed: state.isSubmitting
                                      ? null
                                      : () => context
                                            .read<AuthCubit>()
                                            .toggleMode(),
                                  child: Text(
                                    state.isSignUp
                                        ? l10n.switchToSignIn
                                        : l10n.switchToSignUp,
                                  ),
                                ),
                                SizedBox(height: spacing.md),
                                Row(
                                  children: [
                                    const Expanded(child: Divider()),
                                    Padding(
                                      padding: EdgeInsetsDirectional.symmetric(
                                        horizontal: spacing.md,
                                      ),
                                      child: Text(
                                        'OR',
                                        style: context.textTheme.labelMedium
                                            ?.copyWith(
                                              color: colors.onSurfaceVariant,
                                              fontWeight: FontWeight.bold,
                                            ),
                                      ),
                                    ),
                                    const Expanded(child: Divider()),
                                  ],
                                ),
                                SizedBox(height: spacing.md),
                                OutlinedButton.icon(
                                  key: const Key('auth_google_button'),
                                  style: OutlinedButton.styleFrom(
                                    minimumSize: const Size.fromHeight(48),
                                  ),
                                  icon: const Icon(
                                    Icons.g_mobiledata_rounded,
                                    size: 28,
                                  ),
                                  label: Text(l10n.continueWithGoogle),
                                  onPressed: state.isSubmitting
                                      ? null
                                      : () {
                                          unawaited(
                                            context
                                                .read<AuthCubit>()
                                                .signInWithGoogle(),
                                          );
                                        },
                                ),
                                if (showDev) ...[
                                  SizedBox(height: spacing.md),
                                  FilledButton.tonalIcon(
                                    key: const Key(
                                      'auth_qa_quick_login_button',
                                    ),
                                    style: FilledButton.styleFrom(
                                      minimumSize: const Size.fromHeight(48),
                                    ),
                                    icon: const Icon(
                                      Icons.developer_mode_rounded,
                                    ),
                                    label: Text(l10n.devQuickLoginButton),
                                    onPressed: state.isSubmitting
                                        ? null
                                        : () {
                                            unawaited(
                                              context
                                                  .read<AuthCubit>()
                                                  .logInWithTestAccount(),
                                            );
                                          },
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SubmitLoadingIndicator extends StatelessWidget {
  const new({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      label: label,
      child: const SizedBox(
        width: 20,
        height: 20,
        child: CircularProgressIndicator.adaptive(strokeWidth: 2),
      ),
    );
  }
}
