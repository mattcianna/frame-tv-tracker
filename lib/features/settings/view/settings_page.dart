import 'dart:async';

import 'package:auth_repository/auth_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frame/features/settings/bloc/settings_cubit.dart';
import 'package:frame/features/settings/bloc/settings_state.dart';
import 'package:frame/l10n/l10n.dart';
import 'package:frame_ui/frame_ui.dart';
import 'package:library_repository/library_repository.dart';
import 'package:notifications_repository/notifications_repository.dart';
import 'package:shows_repository/shows_repository.dart';

/// Labels for preferred content languages.
const Map<String, String> kFrameContentLocaleLabels = {
  'en-US': 'English (United States)',
  'it-IT': 'Italiano (Italia)',
  'ja-JP': '日本語 (日本)',
  'es-ES': 'Español (España)',
  'fr-FR': 'Français (France)',
  'pt-BR': 'Português (Brasil)',
  'zh-CN': '简体中文 (中国)',
  'hi-IN': 'हिन्दी (भारत)',
  'ar-SA': 'العربية (السعودية)',
  'bn-BD': 'বাংলা (বাংলাদেশ)',
  'ru-RU': 'Русский (Россия)',
};

/// Labels for TMDB streaming provider regions.
const Map<String, String> kFrameWatchRegionLabels = {
  'US': 'United States (US)',
  'IT': 'Italy (IT)',
  'GB': 'United Kingdom (GB)',
  'JP': 'Japan (JP)',
  'ES': 'Spain (ES)',
  'FR': 'France (FR)',
  'DE': 'Germany (DE)',
  'BR': 'Brazil (BR)',
  'IN': 'India (IN)',
  'SA': 'Saudi Arabia (SA)',
  'RU': 'Russia (RU)',
  'CN': 'China (CN)',
  'BD': 'Bangladesh (BD)',
};

/// Palette of avatar hex colors for household profiles.
const List<String> kFrameAvatarColorPalette = [
  '#B45309',
  '#DB2777',
  '#0F766E',
  '#2563EB',
  '#7C3AED',
  '#DC2626',
];

/// Accessible labels for avatar palette colors.
const Map<String, String> kFrameAvatarColorNames = {
  '#B45309': 'Electric Amber',
  '#DB2777': 'Hot Pink',
  '#0F766E': 'Teal',
  '#2563EB': 'Blue',
  '#7C3AED': 'Purple',
  '#DC2626': 'Red',
};

/// List of supported icon keys for household profiles.
const List<String> kFrameAvatarIconKeys = [
  'movie',
  'tv',
  'anime',
  'star',
  'bolt',
  'face',
];

/// Accessible labels for avatar icon keys.
const Map<String, String> kFrameAvatarIconNames = {
  'movie': 'Movie',
  'tv': 'TV',
  'anime': 'Anime',
  'star': 'Star',
  'bolt': 'Bolt',
  'face': 'Face',
};

/// Page displaying application settings, preferences, household profiles,
/// and multi-account switching.
class SettingsPage extends StatelessWidget {
  /// Creates a [SettingsPage].
  const new({
    required this.uid,
    this.userEmail,
    this.displayName,
    this.photoUrl,
    this.isEmulatorMode = false,
    this.deviceId = 'device-1',
    this.platform,
    this.onSwitchAccountTap,
    super.key,
  });

  /// The user ID whose preferences are displayed and edited.
  final String uid;

  /// Optional email address for user identification fallback.
  final String? userEmail;

  /// Optional display name.
  final String? displayName;

  /// Optional photo URL.
  final String? photoUrl;

  /// Whether running in Firebase emulator mode.
  final bool isEmulatorMode;

  /// Client device identifier for push notification tokens.
  final String deviceId;

  /// Client platform identifier (`'android'` or `'ios'`).
  final String? platform;

  /// Callback executed when the user requests multi-account switching or
  /// adding.
  final VoidCallback? onSwitchAccountTap;

  @override
  Widget build(BuildContext context) {
    final effectivePlatform =
        platform ??
        (Theme.of(context).platform == TargetPlatform.iOS ? 'ios' : 'android');

    ShowsRepository? showsRepo;
    try {
      showsRepo = context.read<ShowsRepository>();
    } on Exception catch (_) {
      showsRepo = null;
    }

    return BlocProvider(
      create: (context) => SettingsCubit(
        libraryRepository: context.read<LibraryRepository>(),
        authRepository: context.read<AuthRepository>(),
        notificationsRepository: context.read<NotificationsRepository>(),
        showsRepository: showsRepo,
        uid: uid,
        email: userEmail,
        displayName: displayName,
        photoUrl: photoUrl,
        isEmulatorMode: isEmulatorMode,
        deviceId: deviceId,
        platform: effectivePlatform,
      ),
      child: SettingsView(onSwitchAccountTap: onSwitchAccountTap),
    );
  }
}

/// View rendering settings categories for account, household profiles,
/// language & region, notifications & storage, and about.
class SettingsView extends StatelessWidget {
  /// Creates a [SettingsView].
  const new({this.onSwitchAccountTap, super.key});

  /// Callback executed when the user requests account switching.
  final VoidCallback? onSwitchAccountTap;

  void _showSignOutDialog(BuildContext context) {
    final l10n = context.l10n;
    unawaited(
      showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          scrollable: true,
          title: Text(l10n.settingsSignOutConfirmTitle),
          content: Text(l10n.settingsSignOutConfirmBody),
          actions: [
            TextButton(
              key: const Key('settings_sign_out_cancel_button'),
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(l10n.closeAction),
            ),
            FilledButton(
              key: const Key('settings_sign_out_confirm_button'),
              onPressed: () {
                Navigator.of(dialogContext).pop();
                unawaited(context.read<SettingsCubit>().signOut());
              },
              child: Text(l10n.settingsSignOutButton),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddProfileDialog(BuildContext context) {
    final cubit = context.read<SettingsCubit>();
    unawaited(
      showDialog<void>(
        context: context,
        builder: (dialogContext) => ProfileEditorDialog(
          title: dialogContext.l10n.newProfileTitle,
          confirmLabel: dialogContext.l10n.saveAction,
          onSave: (name, color, icon, {required isKids}) {
            unawaited(
              cubit.createHouseholdProfile(
                name: name,
                avatarColor: color,
                avatarIcon: icon,
                isKids: isKids,
              ),
            );
          },
        ),
      ),
    );
  }

  void _showEditProfileDialog(
    BuildContext context,
    HouseholdProfile profile, {
    required bool canDelete,
  }) {
    final cubit = context.read<SettingsCubit>();
    unawaited(
      showDialog<void>(
        context: context,
        builder: (dialogContext) => ProfileEditorDialog(
          title: dialogContext.l10n.editProfileTitle,
          confirmLabel: dialogContext.l10n.saveAction,
          initialName: profile.name,
          initialColor: profile.avatarColor,
          initialIcon: profile.avatarIcon,
          initialIsKids: profile.isKids,
          canDelete: canDelete,
          onDelete: () {
            _showDeleteProfileConfirm(context, profile);
          },
          onSave: (name, color, icon, {required isKids}) {
            unawaited(
              cubit.updateHouseholdProfile(
                profileId: profile.profileId,
                name: name,
                avatarColor: color,
                avatarIcon: icon,
                isKids: isKids,
              ),
            );
          },
        ),
      ),
    );
  }

  void _showDeleteProfileConfirm(
    BuildContext context,
    HouseholdProfile profile,
  ) {
    final l10n = context.l10n;
    final cubit = context.read<SettingsCubit>();
    unawaited(
      showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          scrollable: true,
          title: Text(l10n.deleteProfileConfirmTitle(profile.name)),
          content: Text(l10n.deleteProfileConfirmBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(l10n.closeAction),
            ),
            FilledButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                unawaited(cubit.deleteHouseholdProfile(profile.profileId));
              },
              child: Text(l10n.deleteAction),
            ),
          ],
        ),
      ),
    );
  }

  void _showLocalePicker(
    BuildContext context, {
    required String title,
    required String currentCode,
    required Map<String, String> options,
    required ValueChanged<String> onSelected,
  }) {
    final colors = context.colorScheme;
    unawaited(
      showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(title),
          content: SizedBox(
            width: double.maxFinite,
            child: ListView(
              shrinkWrap: true,
              children: options.entries.map((entry) {
                final isSelected = entry.key == currentCode;
                return ListTile(
                  leading: Icon(
                    isSelected
                        ? Icons.radio_button_checked_rounded
                        : Icons.radio_button_unchecked_rounded,
                    color: isSelected
                        ? colors.primary
                        : colors.onSurfaceVariant,
                  ),
                  title: Text(entry.value),
                  selected: isSelected,
                  onTap: () {
                    onSelected(entry.key);
                    Navigator.of(dialogContext).pop();
                  },
                );
              }).toList(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(dialogContext.l10n.closeAction),
            ),
          ],
        ),
      ),
    );
  }

  Color _parseHexColor(String? hexString, Color fallback) {
    if (hexString == null || hexString.isEmpty) return fallback;
    final cleaned = hexString.replaceAll('#', '').trim();
    if (cleaned.length == 6) {
      final val = int.tryParse('0xFF$cleaned');
      if (val != null) return Color(val);
    } else if (cleaned.length == 8) {
      final val = int.tryParse('0x$cleaned');
      if (val != null) return Color(val);
    }
    return fallback;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colorScheme;
    final frameColors = context.frameColors;
    final spacing = context.frameSpacing;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: BlocConsumer<SettingsCubit, SettingsState>(
        listener: (context, state) {
          if (state.errorMessage != null) {
            final String message;
            if (state.errorMessage == 'cannotDeleteLastProfile') {
              message = l10n.cannotDeleteLastProfile;
            } else {
              message = state.errorMessage!;
            }
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: Text(message),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            context.read<SettingsCubit>().clearErrorMessage();
          } else if (state.infoMessage != null) {
            final String message;
            if (state.infoMessage == 'settingsTokenSyncedMessage') {
              message = l10n.settingsTokenSyncedMessage;
            } else if (state.infoMessage == 'settingsCacheClearedMessage') {
              message = l10n.settingsCacheClearedMessage;
            } else {
              message = l10n.settingsSavedMessage;
            }

            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: Text(message),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            context.read<SettingsCubit>().clearInfoMessage();
          }
        },
        builder: (context, state) {
          if (state.status == SettingsStatus.loading && state.profile == null) {
            return Center(
              child: Semantics(
                liveRegion: true,
                label: l10n.loadingLabel,
                child: const CircularProgressIndicator.adaptive(),
              ),
            );
          }

          if (state.status == SettingsStatus.failure && state.profile == null) {
            return Center(
              child: FrameEmptyState(
                title: l10n.genericErrorTitle,
                description: state.errorMessage ?? '',
                fallbackIcon: Icons.error_outline_rounded,
                actionLabel: l10n.retryAction,
                onActionPressed: () => context
                    .read<SettingsCubit>()
                    .setUiLocale(state.profile?.uiLocale ?? 'en'),
              ),
            );
          }

          final profile = state.profile;
          final candidateEmail =
              profile?.email ??
              context.read<AuthRepository>().currentUser.email;
          final currentEmail =
              (candidateEmail != null && candidateEmail.isNotEmpty)
              ? candidateEmail
              : 'user@frame.local';

          final currentUiLocale = profile?.uiLocale ?? 'en';
          final currentContentLocale =
              profile?.preferredContentLocale ?? 'en-US';
          final currentWatchRegion = profile?.watchRegion ?? 'US';

          return ListView(
            padding: EdgeInsetsDirectional.only(
              start: spacing.md,
              end: spacing.md,
              top: spacing.sm,
              bottom: spacing.xlg,
            ),
            children: [
              // ===============================================================
              // 1. Account & Multi-Account Switcher Section
              // ===============================================================
              _SectionHeader(title: l10n.settingsAccountSection),
              SizedBox(height: spacing.xs),
              Card(
                margin: EdgeInsetsDirectional.zero,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadiusDirectional.circular(12)
                      .resolve(Directionality.of(context)),
                  side: BorderSide(
                    color: colors.outlineVariant.withValues(alpha: 0.5),
                  ),
                ),
                child: Padding(
                  padding: EdgeInsetsDirectional.all(spacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          ExcludeSemantics(
                            child: CircleAvatar(
                              radius: 24,
                              backgroundColor: colors.primaryContainer,
                              child: Icon(
                                Icons.person_rounded,
                                color: colors.onPrimaryContainer,
                                size: 28,
                              ),
                            ),
                          ),
                          SizedBox(width: spacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (profile?.displayName != null &&
                                    profile!.displayName!.isNotEmpty) ...[
                                  Text(
                                    profile.displayName!,
                                    style: context.textTheme.titleMedium
                                        ?.copyWith(fontWeight: FontWeight.bold),
                                  ),
                                  SizedBox(height: spacing.xxs),
                                ],
                                Text(
                                  l10n.settingsSignedInAs(currentEmail),
                                  style: context.textTheme.bodyMedium?.copyWith(
                                    color: colors.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      if (state.savedAccounts.isNotEmpty) ...[
                        SizedBox(height: spacing.md),
                        const Divider(height: 1),
                        SizedBox(height: spacing.sm),
                        Text(
                          'Saved Accounts',
                          style: context.textTheme.labelMedium?.copyWith(
                            color: colors.onSurfaceVariant,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: spacing.xs),
                        Wrap(
                          spacing: spacing.xs,
                          runSpacing: spacing.xs,
                          children: state.savedAccounts.map((account) {
                            final isCurrent = account.uid == profile?.uid;
                            return Chip(
                              avatar: CircleAvatar(
                                radius: 10,
                                backgroundColor: isCurrent
                                    ? colors.primary
                                    : colors.surfaceContainerHighest,
                                child: Icon(
                                  Icons.person_rounded,
                                  size: 12,
                                  color: isCurrent
                                      ? colors.onPrimary
                                      : colors.onSurfaceVariant,
                                ),
                              ),
                              label: Text(
                                account.email.isNotEmpty
                                    ? account.email
                                    : account.uid,
                                style: TextStyle(
                                  fontWeight: isCurrent
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                ),
                              ),
                              deleteIcon: isCurrent
                                  ? null
                                  : const Icon(Icons.close_rounded, size: 16),
                              onDeleted: isCurrent
                                  ? null
                                  : () => context
                                        .read<SettingsCubit>()
                                        .removeSavedAccount(account.uid),
                            );
                          }).toList(),
                        ),
                      ],
                      SizedBox(height: spacing.md),
                      Wrap(
                        spacing: spacing.sm,
                        runSpacing: spacing.sm,
                        children: [
                          OutlinedButton.icon(
                            key: const Key('settings_switch_account_button'),
                            icon: const Icon(Icons.switch_account_rounded),
                            label: const Text('Switch or Add Account'),
                            onPressed: onSwitchAccountTap,
                          ),
                          OutlinedButton.icon(
                            key: const Key('settings_sign_out_button'),
                            icon: const Icon(Icons.logout_rounded),
                            label: Text(l10n.settingsSignOutButton),
                            onPressed: () => _showSignOutDialog(context),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: spacing.lg),

              // ===============================================================
              // 2. Household Profiles Section
              // ===============================================================
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  _SectionHeader(title: l10n.settingsProfilesSection),
                  TextButton.icon(
                    key: const Key('settings_add_profile_button'),
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: Text(l10n.addProfileButton),
                    onPressed: () => _showAddProfileDialog(context),
                  ),
                ],
              ),
              SizedBox(height: spacing.xs),
              Card(
                margin: EdgeInsetsDirectional.zero,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadiusDirectional.circular(12)
                      .resolve(Directionality.of(context)),
                  side: BorderSide(
                    color: colors.outlineVariant.withValues(alpha: 0.5),
                  ),
                ),
                child: Padding(
                  padding: EdgeInsetsDirectional.all(spacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.switchProfileTitle,
                        style: context.textTheme.bodyMedium?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                      SizedBox(height: spacing.sm),
                      Wrap(
                        spacing: spacing.sm,
                        runSpacing: spacing.sm,
                        children: state.householdProfiles.map((hp) {
                          final isActive =
                              hp.profileId == profile?.activeProfileId;
                          final color = _parseHexColor(
                            hp.avatarColor,
                            frameColors.watching,
                          );
                          return Card(
                            elevation: 0,
                            margin: EdgeInsetsDirectional.zero,
                            color: isActive
                                ? colors.primaryContainer.withValues(alpha: 0.3)
                                : colors.surfaceContainerHighest.withValues(
                                    alpha: 0.5,
                                  ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadiusDirectional.circular(12)
                                  .resolve(Directionality.of(context)),
                              side: BorderSide(
                                color: isActive
                                    ? colors.primary
                                    : colors.outlineVariant.withValues(
                                        alpha: 0.3,
                                      ),
                              ),
                            ),
                            child: Padding(
                              padding: EdgeInsetsDirectional.symmetric(
                                horizontal: spacing.sm,
                                vertical: spacing.xs,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Flexible(
                                    child: Semantics(
                                      button: true,
                                      selected: isActive,
                                      label: l10n.switchProfileSemantics(
                                        hp.name,
                                      ),
                                      child: InkWell(
                                        borderRadius:
                                            BorderRadiusDirectional.circular(12)
                                                .resolve(
                                                  Directionality.of(context),
                                                ),
                                        onTap: () => context
                                            .read<SettingsCubit>()
                                            .setActiveProfile(hp.profileId),
                                        child: ConstrainedBox(
                                          constraints: const BoxConstraints(
                                            minHeight: kFrameMinTouchTarget,
                                            minWidth: kFrameMinTouchTarget,
                                          ),
                                          child: Center(
                                            child: FrameProfileAvatar(
                                              name: hp.name,
                                              avatarColor: color,
                                              avatarIconKey: hp.avatarIcon,
                                              isKids: hp.isKids,
                                              isSelected: isActive,
                                              showLabel: true,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: spacing.xs),
                                  IconButton(
                                    icon: const Icon(
                                      Icons.edit_rounded,
                                      size: 20,
                                    ),
                                    constraints: const BoxConstraints(
                                      minWidth: kFrameMinTouchTarget,
                                      minHeight: kFrameMinTouchTarget,
                                    ),
                                    tooltip: l10n.editAction,
                                    onPressed: () => _showEditProfileDialog(
                                      context,
                                      hp,
                                      canDelete:
                                          state.householdProfiles.length > 1,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: spacing.lg),

              // ===============================================================
              // 3. Language & Region Section
              // ===============================================================
              _SectionHeader(title: l10n.settingsAppearanceSection),
              SizedBox(height: spacing.xs),
              Card(
                margin: EdgeInsetsDirectional.zero,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadiusDirectional.circular(12)
                      .resolve(Directionality.of(context)),
                  side: BorderSide(
                    color: colors.outlineVariant.withValues(alpha: 0.5),
                  ),
                ),
                child: Column(
                  children: [
                    ListTile(
                      key: const Key('settings_ui_locale_tile'),
                      title: Text(l10n.settingsUiLanguage),
                      subtitle: Text(
                        kFrameLocaleLabels[currentUiLocale] ?? currentUiLocale,
                      ),
                      trailing: const Icon(Icons.navigate_next_rounded),
                      onTap: () => _showLocalePicker(
                        context,
                        title: l10n.settingsUiLanguage,
                        currentCode: currentUiLocale,
                        options: kFrameLocaleLabels,
                        onSelected: (loc) =>
                            context.read<SettingsCubit>().setUiLocale(loc),
                      ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      key: const Key('settings_content_locale_tile'),
                      title: Text(l10n.settingsContentLocale),
                      subtitle: Text(
                        kFrameContentLocaleLabels[currentContentLocale] ??
                            currentContentLocale,
                      ),
                      trailing: const Icon(Icons.navigate_next_rounded),
                      onTap: () => _showLocalePicker(
                        context,
                        title: l10n.settingsContentLocale,
                        currentCode: currentContentLocale,
                        options: kFrameContentLocaleLabels,
                        onSelected: (loc) => context
                            .read<SettingsCubit>()
                            .setPreferredContentLocale(loc),
                      ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      key: const Key('settings_watch_region_tile'),
                      title: Text(l10n.settingsWatchRegion),
                      subtitle: Text(
                        kFrameWatchRegionLabels[currentWatchRegion] ??
                            currentWatchRegion,
                      ),
                      trailing: const Icon(Icons.navigate_next_rounded),
                      onTap: () => _showLocalePicker(
                        context,
                        title: l10n.settingsWatchRegion,
                        currentCode: currentWatchRegion,
                        options: kFrameWatchRegionLabels,
                        onSelected: (region) => context
                            .read<SettingsCubit>()
                            .setWatchRegion(region),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: spacing.lg),

              // ===============================================================
              // 4. Notifications & Storage Section
              // ===============================================================
              _SectionHeader(title: l10n.settingsNotificationsSection),
              SizedBox(height: spacing.xs),
              Card(
                margin: EdgeInsetsDirectional.zero,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadiusDirectional.circular(12)
                      .resolve(Directionality.of(context)),
                  side: BorderSide(
                    color: colors.outlineVariant.withValues(alpha: 0.5),
                  ),
                ),
                child: Column(
                  children: [
                    SwitchListTile(
                      key: const Key('settings_notifications_switch'),
                      title: Text(l10n.settingsNotificationsToggle),
                      subtitle: Text(l10n.settingsNotificationsSubtitle),
                      value: profile?.notificationsEnabled ?? true,
                      onChanged: (enabled) => context
                          .read<SettingsCubit>()
                          .setNotificationsEnabled(enabled: enabled),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      key: const Key('settings_sync_token_button'),
                      leading: const Icon(Icons.sync_rounded),
                      title: Text(l10n.settingsSyncTokenButton),
                      trailing: state.isSyncingToken
                          ? Semantics(
                              liveRegion: true,
                              label: l10n.loadingLabel,
                              child: const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator.adaptive(
                                  strokeWidth: 2,
                                ),
                              ),
                            )
                          : const Icon(Icons.navigate_next_rounded),
                      onTap: state.isSyncingToken
                          ? null
                          : () => context
                                .read<SettingsCubit>()
                                .syncPushTokenNow(),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      key: const Key('settings_clear_cache_button'),
                      leading: const Icon(Icons.delete_sweep_rounded),
                      title: Text(l10n.settingsClearCacheButton),
                      trailing: state.isClearingCache
                          ? Semantics(
                              liveRegion: true,
                              label: l10n.loadingLabel,
                              child: const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator.adaptive(
                                  strokeWidth: 2,
                                ),
                              ),
                            )
                          : const Icon(Icons.navigate_next_rounded),
                      onTap: state.isClearingCache
                          ? null
                          : () =>
                                context.read<SettingsCubit>().clearLocalCache(),
                    ),
                  ],
                ),
              ),
              SizedBox(height: spacing.lg),

              // ===============================================================
              // 5. About Section
              // ===============================================================
              _SectionHeader(title: l10n.settingsAboutSection),
              SizedBox(height: spacing.xs),
              Card(
                margin: EdgeInsetsDirectional.zero,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadiusDirectional.circular(12)
                      .resolve(Directionality.of(context)),
                  side: BorderSide(
                    color: colors.outlineVariant.withValues(alpha: 0.5),
                  ),
                ),
                child: Padding(
                  padding: EdgeInsetsDirectional.all(spacing.md),
                  child: Row(
                    children: [
                      ExcludeSemantics(
                        child: Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: colors.primaryContainer,
                            borderRadius: BorderRadiusDirectional.circular(8)
                                .resolve(Directionality.of(context)),
                          ),
                          child: Icon(
                            Icons.movie_filter_rounded,
                            color: colors.onPrimaryContainer,
                            size: 26,
                          ),
                        ),
                      ),
                      SizedBox(width: spacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              FrameBrand.appName,
                              style: context.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: spacing.xxs),
                            Text(
                              l10n.settingsAppVersion('0.1.0'),
                              style: context.textTheme.bodySmall?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const new({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;
    return Semantics(
      header: true,
      child: Text(
        title,
        style: context.textTheme.titleSmall?.copyWith(
          color: colors.primary,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

/// Dialog for creating or editing household profiles.
@visibleForTesting
class ProfileEditorDialog extends StatefulWidget {
  /// Creates a [ProfileEditorDialog].
  const new({
    required this.title,
    required this.confirmLabel,
    required this.onSave,
    this.initialName = '',
    this.initialColor = '#B45309',
    this.initialIcon = 'movie',
    this.initialIsKids = false,
    this.canDelete = false,
    this.onDelete,
    super.key,
  });

  /// The dialog title text.
  final String title;

  /// Label for the confirmation button.
  final String confirmLabel;

  /// Initial profile name prefilled in the text field.
  final String initialName;

  /// Initial avatar hex color.
  final String initialColor;

  /// Initial avatar icon key.
  final String initialIcon;

  /// Whether the profile starts in kids mode.
  final bool initialIsKids;

  /// Whether profile deletion is permitted.
  final bool canDelete;

  /// Optional callback when profile deletion is confirmed.
  final VoidCallback? onDelete;

  /// Callback when profile changes are saved.
  final void Function(
    String name,
    String color,
    String icon, {
    required bool isKids,
  })
  onSave;

  @override
  State<ProfileEditorDialog> createState() => _ProfileEditorDialogState();
}

class _ProfileEditorDialogState extends State<ProfileEditorDialog> {
  late final TextEditingController _nameController;
  late String _selectedColor;
  late String _selectedIcon;
  late bool _isKids;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialName);
    _selectedColor = widget.initialColor;
    _selectedIcon = widget.initialIcon;
    _isKids = widget.initialIsKids;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Color _hexToColor(String hex) {
    final cleaned = hex.replaceAll('#', '').trim();
    final val = int.tryParse('0xFF$cleaned') ?? 0xFFB45309;
    return Color(val);
  }

  void _submit() {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() {
        _errorText = context.l10n.profileNameRequired;
      });
      return;
    }
    widget.onSave(name, _selectedColor, _selectedIcon, isKids: _isKids);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colorScheme;
    final spacing = context.frameSpacing;

    return AlertDialog(
      scrollable: true,
      title: Text(widget.title),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _nameController,
            decoration: InputDecoration(
              labelText: l10n.profileNameLabel,
              errorText: _errorText,
            ),
            onChanged: (val) {
              if (_errorText != null && val.trim().isNotEmpty) {
                setState(() => _errorText = null);
              }
            },
          ),
          SizedBox(height: spacing.md),
          Text(
            l10n.avatarColorLabel,
            style: context.textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: spacing.xs),
          Wrap(
            spacing: spacing.xs,
            runSpacing: spacing.xs,
            children: kFrameAvatarColorPalette.map((colorHex) {
              final color = _hexToColor(colorHex);
              final isSelected =
                  _selectedColor.toUpperCase() == colorHex.toUpperCase();
              final colorName = kFrameAvatarColorNames[colorHex] ?? colorHex;
              return Semantics(
                button: true,
                selected: isSelected,
                label: '$colorName color',
                child: InkWell(
                  borderRadius: BorderRadius.circular(24),
                  onTap: () => setState(() => _selectedColor = colorHex),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      minWidth: kFrameMinTouchTarget,
                      minHeight: kFrameMinTouchTarget,
                    ),
                    child: Center(
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isSelected
                                ? colors.primary
                                : Colors.transparent,
                            width: 3,
                          ),
                        ),
                        child: isSelected
                            ? Icon(
                                Icons.check_rounded,
                                size: 18,
                                color:
                                    ThemeData.estimateBrightnessForColor(
                                          color,
                                        ) ==
                                        Brightness.light
                                    ? const Color(0xFF10131A)
                                    : Colors.white,
                              )
                            : null,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          SizedBox(height: spacing.md),
          Text(
            l10n.avatarIconLabel,
            style: context.textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: spacing.xs),
          Wrap(
            spacing: spacing.xs,
            runSpacing: spacing.xs,
            children: kFrameAvatarIconKeys.map((iconKey) {
              final isSelected =
                  _selectedIcon.toLowerCase() == iconKey.toLowerCase();
              final iconLabel = kFrameAvatarIconNames[iconKey] ?? iconKey;
              return ConstrainedBox(
                constraints: const BoxConstraints(
                  minWidth: kFrameMinTouchTarget,
                  minHeight: kFrameMinTouchTarget,
                ),
                child: IconButton.filledTonal(
                  isSelected: isSelected,
                  tooltip: '$iconLabel icon',
                  icon: Icon(FrameProfileAvatar.resolveIcon(iconKey)),
                  onPressed: () => setState(() => _selectedIcon = iconKey),
                ),
              );
            }).toList(),
          ),
          SizedBox(height: spacing.md),
          SwitchListTile(
            contentPadding: EdgeInsetsDirectional.zero,
            title: Text(l10n.kidsProfileToggle),
            subtitle: Text(l10n.kidsProfileDescription),
            value: _isKids,
            onChanged: (val) => setState(() => _isKids = val),
          ),
        ],
      ),
      actions: [
        if (widget.canDelete && widget.onDelete != null)
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              widget.onDelete!();
            },
            style: TextButton.styleFrom(foregroundColor: colors.error),
            child: Text(l10n.deleteProfileButton),
          ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.closeAction),
        ),
        FilledButton(onPressed: _submit, child: Text(widget.confirmLabel)),
      ],
    );
  }
}
