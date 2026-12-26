import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/design_system/garden_components.dart';
import '../../core/google_account/google_account.dart';
import '../../core/theme/garden_tokens.dart';
import '../coach/garden_presentation.dart';
import 'profile_identity.dart';
import 'profile_repository.dart';

/// Profile identity header + Google account rows — big-app
/// pattern (owner orders 2026-12-15: «قسمت پروفایل مثل
/// اپ‌های خیلی بزرگ», then the circled duplicate removed).
///
/// Research (sources read 2026-12-15): Spotify profile =
/// avatar + display name + plan, account actions below
/// (newsroom.spotify.com, support.spotify.com); Instagram/
/// YouTube/Google = ONE identity header (avatar, name,
/// email/handle, bio), then quiet grouped rows — the email
/// is never repeated in a second «account» row, and
/// sign-out is a plain row inside the account/edit area,
/// never a big button (help.instagram.com,
/// support.google.com).
///
/// So [ProfileIdentityHeader] shows identity exactly once:
/// avatar (own photo → Google photo → character), name
/// (the name the user set wins over the Google name),
/// email, bio when written, plan chip. Signed out it keeps
/// the one «ورود با گوگل» button so sign-in stays
/// discoverable. The account management itself — which
/// Google account is connected + quiet sign-out — lives in
/// [GoogleAccountRows] on the edit-profile page.
///
/// Backup/sync runs silently in the background (see
/// google_account.dart); there are no backup buttons,
/// toggles, passwords or status lines. Only login failures
/// are shown. The session persists across app close/reboot
/// until explicit sign-out. Deliberately does NOT call
/// refresh() on open: the app shell triggers the one silent
/// restore at start and the controller single-flights +
/// backs off — opening this page must never re-attempt
/// Google login.
class ProfileIdentityHeader extends ConsumerWidget {
  const ProfileIdentityHeader({
    super.key,
    required this.onRestored,
    this.planLabel,
  });

  /// Called after a silent background restore replaced local
  /// data, so the profile page can refresh its providers.
  final Future<void> Function() onRestored;

  /// Current plan («رایگان» / «هفتهٔ آزمایشی» / «پریمیوم» …),
  /// shown as a quiet chip in the profile header.
  final String? planLabel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(googleAccountControllerProvider);
    final controller = ref.read(googleAccountControllerProvider.notifier);
    final tokens = context.garden;
    final textTheme = Theme.of(context).textTheme;
    final account = state.account;
    final identity = ref.watch(profileIdentityProvider);
    final localName = ref
        .watch(localProfileProvider)
        .valueOrNull
        ?.displayName
        .trim();
    // The name the user set in edit-profile wins; the Google
    // name is only the starting point (Spotify/YouTube rule).
    final displayName = (localName != null && localName.isNotEmpty)
        ? localName
        : account?.label;

    ref.listen(
      googleAccountControllerProvider.select((s) => s.restoreGeneration),
      (previous, next) {
        if (previous != null && next > previous) {
          onRestored();
        }
      },
    );

    return GardenGlassSection(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Identity, once: avatar + name + email + bio +
          // plan chip. No second account row repeating it.
          Padding(
            padding: EdgeInsets.fromLTRB(
              tokens.spacingLg,
              tokens.spacingLg,
              tokens.spacingLg,
              tokens.spacingLg,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const ProfileAvatar(size: 64),
                SizedBox(width: tokens.spacingMd),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        displayName ?? 'حساب تو',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: tokens.titleStyle().copyWith(
                          fontSize: 19,
                          fontWeight: FontWeight.w700,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 2),
                      if (account != null)
                        Text(
                          account.email,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textDirection: TextDirection.ltr,
                          textAlign: TextAlign.right,
                          style: textTheme.bodySmall?.copyWith(
                            color: tokens.mutedText,
                          ),
                        )
                      else
                        Text(
                          'حساب گوگل',
                          style: textTheme.bodySmall?.copyWith(
                            color: tokens.mutedText,
                          ),
                        ),
                      if (identity.bio.isNotEmpty) ...[
                        SizedBox(height: tokens.spacingXs),
                        Text(
                          identity.bio,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.bodySmall?.copyWith(
                            color: tokens.onSurface,
                            height: 1.7,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (planLabel != null) ...[
                  SizedBox(width: tokens.spacingSm),
                  Semantics(
                    label: 'وضعیت اشتراک: $planLabel',
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: tokens.spacingMd,
                        vertical: tokens.spacingXs,
                      ),
                      decoration: BoxDecoration(
                        color: tokens.secondaryContainer,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        planLabel!,
                        style: textTheme.labelLarge?.copyWith(
                          color: tokens.onSurface,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (!state.configured) ...[
            Padding(
              padding: EdgeInsets.fromLTRB(
                tokens.spacingLg,
                0,
                tokens.spacingLg,
                tokens.spacingLg,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'ورود با گوگل برای این نسخه هنوز تنظیم نشده؛ '
                    'به‌زودی فعال می‌شه.',
                    style: textTheme.bodySmall?.copyWith(
                      color: tokens.mutedText,
                      height: 1.8,
                    ),
                  ),
                  SizedBox(height: tokens.spacingMd),
                  const GardenButton(
                    label: 'ورود با گوگل',
                    expand: true,
                    onPressed: null,
                  ),
                ],
              ),
            ),
          ] else if (account == null) ...[
            Padding(
              padding: EdgeInsets.fromLTRB(
                tokens.spacingLg,
                0,
                tokens.spacingLg,
                tokens.spacingLg,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'با حساب گوگل وارد شو تا اطلاعاتت خودکار و بی‌صدا '
                    'در فضای خصوصی همون حساب نگه داشته بشه؛ گوشی رو عوض '
                    'کردی، با همون حساب وارد می‌شی و همه‌چیز سر جاشه.',
                    style: textTheme.bodySmall?.copyWith(
                      color: tokens.mutedText,
                      height: 1.8,
                    ),
                  ),
                  SizedBox(height: tokens.spacingMd),
                  GardenButton(
                    label: 'ورود با گوگل',
                    expand: true,
                    loading: state.busy,
                    onPressed: state.busy ? null : controller.signIn,
                  ),
                ],
              ),
            ),
          ],
          if (state.message != null) ...[
            Padding(
              padding: EdgeInsets.fromLTRB(
                tokens.spacingLg,
                0,
                tokens.spacingLg,
                tokens.spacingLg,
              ),
              child: Semantics(
                liveRegion: true,
                child: Text(
                  state.message!,
                  style: textTheme.bodySmall?.copyWith(
                    color: tokens.warningText,
                    height: 1.8,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// The account group for the edit-profile page: which
/// Google account is connected, and the quiet sign-out row
/// (big-app placement — inside account/edit, last, plain).
/// Signed out, it offers the same one «ورود با گوگل» action.
class GoogleAccountRows extends ConsumerWidget {
  const GoogleAccountRows({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(googleAccountControllerProvider);
    final controller = ref.read(googleAccountControllerProvider.notifier);
    final tokens = context.garden;
    final account = state.account;

    return GardenGlassSection(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (account != null) ...[
            ListTile(
              minTileHeight: 56,
              contentPadding: EdgeInsets.symmetric(
                horizontal: tokens.spacingLg,
              ),
              leading: const _GoogleMark(size: 36),
              title: const Text('حساب گوگل'),
              subtitle: Text(
                account.email,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textDirection: TextDirection.ltr,
                textAlign: TextAlign.right,
              ),
            ),
            ListTile(
              minTileHeight: 56,
              contentPadding: EdgeInsets.symmetric(
                horizontal: tokens.spacingLg,
              ),
              leading: GardenRowLeading(
                icon: GardenIcons.logoutOutlined,
                color: tokens.errorText,
              ),
              title: Text(
                'خروج از حساب',
                style: TextStyle(color: tokens.errorText),
              ),
              enabled: !state.busy,
              onTap: state.busy ? null : controller.signOut,
            ),
          ] else
            ListTile(
              minTileHeight: 56,
              contentPadding: EdgeInsets.symmetric(
                horizontal: tokens.spacingLg,
              ),
              leading: const _GoogleMark(size: 36),
              title: const Text('ورود با گوگل'),
              subtitle: Text(
                state.configured
                    ? 'اطلاعاتت بی‌صدا در فضای خصوصی حسابت نگه داشته می‌شه'
                    : 'برای این نسخه هنوز تنظیم نشده؛ به‌زودی فعال می‌شه',
                maxLines: 2,
              ),
              enabled: state.configured && !state.busy,
              onTap: (state.configured && !state.busy)
                  ? controller.signIn
                  : null,
            ),
          if (state.message != null)
            Padding(
              padding: EdgeInsets.fromLTRB(
                tokens.spacingLg,
                0,
                tokens.spacingLg,
                tokens.spacingLg,
              ),
              child: Semantics(
                liveRegion: true,
                child: Text(
                  state.message!,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: tokens.warningText,
                    height: 1.8,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _GoogleMark extends StatelessWidget {
  const _GoogleMark({this.size = 40});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
      ),
      child: Text(
        'G',
        textDirection: TextDirection.ltr,
        style: TextStyle(
          color: const Color(0xFF4285F4),
          fontSize: size * 0.55,
          fontWeight: FontWeight.w800,
          height: 1,
        ),
      ),
    );
  }
}
