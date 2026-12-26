# Release keystore — handling rules

The release signing key is the identity of «سیستم زندگی شخصی» in every
store. If it is lost, the app can never be updated under the same
listing again — a new listing, with zero installs and reviews, is the
only way back. Treat it accordingly.

## Where things live

- Keystore file: `app/android/app/lifeos-release.keystore` on the
  owner's machine. It is **gitignored** and must never be committed,
  emailed, or uploaded anywhere except the CI secret below.
- Passwords/alias: `app/android/key.properties` locally (also
  gitignored); in CI they come from GitHub Actions secrets
  `ANDROID_KEYSTORE_BASE64`, `KEYSTORE_PASSWORD`, `KEY_ALIAS`,
  `KEY_PASSWORD` in the private repo `webmasster/personal-life-os`.
- Certificate SHA-256 starts `FE:DA:75:1A` — CI verifies this on every
  release build (`android-release.yml`), so a wrong keystore fails the
  build instead of shipping.

## Rules

1. Never commit the keystore or `key.properties`. `.gitignore` covers
   both; check `git status` before every push anyway.
2. Keep at least two offline backups of the keystore file **and** its
   passwords (e.g. encrypted USB + password manager). A backup of only
   one half is useless.
3. The GitHub secrets are a build convenience, not a backup. If the
   repo or account is lost, the secrets go with it.
4. Release builds refuse debug signing without `key.properties`
   (T-02 in `build.gradle.kts`). The only opt-in is
   `-PallowDebugSignedRelease=true` /
   `LIFE_OS_ALLOW_DEBUG_SIGNED_RELEASE=true` for local/CI compile
   checks — a debug-signed APK must never be shipped or uploaded to a
   store.
5. Signing schemes: v1 + v2 + v3 are all enabled (Phase 1.5), so the
   APK installs from minSdk 24 upward with modern verification where
   available.
6. If a password or the keystore is ever exposed, assume the key is
   compromised: stores do not allow rotating an upload key for an
   existing listing outside Play App Signing, so prevention is the
   only real control.
