# Android APK build

This repository builds an Android APK with GitHub Actions and GameCI using the project's pinned Unity version, **2019.2.6f1**. A successful run is available as the `android-apk` workflow artifact for 14 days.

## One-time setup: Unity credentials

The workflow cannot activate Unity until repository Actions secrets are configured. In GitHub, open **Settings → Secrets and variables → Actions → New repository secret**. Do not commit license files, serials, email addresses, or passwords to the repository.

For a Unity Personal license, configure:

- `UNITY_LICENSE` — the contents of the activated Unity `.ulf` license file
- `UNITY_EMAIL` — the email address for the Unity account
- `UNITY_PASSWORD` — the Unity account password

For a Unity Professional license, configure `UNITY_EMAIL`, `UNITY_PASSWORD`, and `UNITY_SERIAL` instead of `UNITY_LICENSE`.

Only repository maintainers should be able to change workflows that run with these secrets. Do not expose the secrets to untrusted pull-request code.

## Run and download

- Every push to `master` starts the Android APK workflow automatically.
- To run it manually, open **Actions → Android APK → Run workflow**.
- When the run succeeds, open its summary and download the **android-apk** artifact.

The artifact is a debug/test APK; a separate Android signing keystore and signing configuration are required before publishing a release APK to Google Play.

## Legacy Unity note

GameCI documents that Android builds for Unity 2019.2 and earlier need a custom image with the Android toolchain configured. The workflow builds that image on the runner for each run, then uses it to build the project. This setup requires no Docker registry, but the first stage adds build time.
