---
name: mixin-android-device-regression
description: Verify Mixin Android changes from a past date/time range, commit range, branch, or recent local work on a physical Android device. Use when Codex is asked to test historical Mixin Android modifications, compare behavior after a time window, run a real-device regression, or validate flows starting from logout and new-account registration with the Android CLI.
---

# Mixin Android Device Regression

## Purpose

Use this skill to turn a time window of Mixin Android changes into a focused real-device regression pass. Operate the physical device with the `android` CLI and `adb`, collect evidence with layout dumps and screenshots, and report exactly what passed, failed, or could not be verified.

## Project Defaults

- Project root: `/Users/senior/Documents/Mixin/android`
- Preferred build for device regression: `./gradlew :app:assembleGooglePlayDebug`
- Preferred compile-only check: `./gradlew :app:compileGooglePlayDebugKotlin`
- Package to verify: `one.mixin.messenger`
- Launcher activity: `one.mixin.android.ui.home.MainActivity`
- Product flavors: `googlePlay`, `otherChannel`; do not use plain `assembleDebug` or `compileDebugKotlin`.
- Fixed test PIN: `147258` for setting PIN, confirming PIN, and later PIN prompts in the regression flow.

## Fast Path: Logout And Register

Use this path to avoid rediscovering the fixed logout/register flow on every device pass. Prefer resource ids from `uiautomator dump`; use coordinates only as a fallback on 1080x2340 devices.

### Logout From An Existing Account

1. From the logged-in chat home screen, tap bottom tab `更多`.
   - Resource id: `one.mixin.messenger:id/nav_more`
   - Observed bounds on 1080x2340 Huawei device: `[810,2092][1080,2119]`; tap near `945 2105`.
2. On the `更多` screen, tap the top-right settings button.
   - Resource id: `one.mixin.messenger:id/setting_ib`
   - Observed bounds: `[948,126][1049,227]`; tap near `998 176`.
3. On `设置`, tap `账号`.
   - Resource id: `one.mixin.messenger:id/account_rl`
   - Observed bounds: `[0,248][1080,401]`; tap near `540 326`.
4. On `账号`, tap `退出登录`.
   - Resource id: `one.mixin.messenger:id/log_out_rl`
   - Observed bounds: `[0,707][1080,860]`; tap near `540 783`.
5. Handle the next screen:
   - If `账号恢复` appears with `现在设置` and `取消`, this is expected when the account has not exported/backed up the mnemonic phrase. Treat it as `MANUAL_MNEMONIC_BACKUP_REQUIRED`, not as a product failure.
   - Tap `现在设置` to open Recovery Kit. Observed bounds: `[77,1882][1003,2004]`; tap near `540 1943`.
   - On `账号恢复` / Recovery Kit, tap `助记词` when its status is `备份`.
     - Observed bounds: `[51,1309][1029,1491]`; tap near `540 1400`.
   - On `助记词`, tap `备份助记词`, then proceed through the instruction screen until the PIN page.
     - `备份助记词` observed bounds: `[51,1004][1029,1184]`; tap near `540 1094`.
     - `查看助记词` on the warning page observed bounds: `[51,2025][1029,2119]`; tap near `540 2072`.
   - Stop at the PIN page before entering PIN. Ask the user to manually complete the mnemonic backup on the device. Do not screenshot, dump layout, copy, store, summarize, or reveal any mnemonic words or QR code.
   - After the user confirms the mnemonic backup is complete, return to `账号 -> 退出登录`.
   - If the PIN sheet appears with `输入你的 PIN 以退出`, enter `147258` and verify the app returns to the logged-out landing screen.

### Register A New Account

After logout reaches the landing screen:

1. Start account creation from the landing screen (`创建账号` / `No account` flow).
2. Accept the create-account confirmation and privacy/terms prompts when shown.
3. Enter the test phone number only after the user provides it. Do not invent or expose phone numbers.
4. If captcha appears, verify it is centered and complete the challenge manually or ask the user for help when external challenge input is required.
5. Enter the SMS/verification code only after the user provides it.
6. Set the new account PIN to `147258`; confirm with `147258`.
7. Verify the app reaches the logged-in home screen, then continue the scoped regression.

## Workflow

1. Resolve the requested period.
   - Convert relative dates into concrete dates before testing.
   - Use `git log --since <date> --until <date> --oneline --decorate`, `git diff --stat`, and `git diff --name-only` to identify touched features.
   - Include uncommitted changes only if the user asked for the current working tree; otherwise report them as out of scope and leave them untouched.

2. Derive the verification checklist.
   - Read changed files and commit messages before deciding what to test.
   - Cover the modified screens, navigation paths, persistence, network/error states, and any lifecycle-sensitive behavior implied by the changes.
   - Keep the checklist focused on the requested period; do not expand into broad exploratory QA unless the user asks.
   - Prefer the required new-account flow for verifiable checks. If a check needs a high-data existing account, such as substantial wallet history, active positions, membership state, trade history, or mature Web3 assets, mark it `BLOCKED_NEEDS_EXISTING_DATA_ACCOUNT` and ask the user instead of pretending a new or test account can cover it.

3. Prepare the physical device.
   - Use the `android-cli` skill for device interaction rules when available.
   - Run `command -v android`, `android info`, `adb devices -l`, `android layout --help`, and `android screen --help`.
   - If multiple devices are connected, choose the user-specified serial or ask before proceeding.
   - Do not run Gradle build/test commands concurrently with other active sessions.

4. Build and deploy.
   - Prefer `./gradlew :app:assembleGooglePlayDebug` so the installed package is `one.mixin.messenger`.
   - Locate the APK with `android describe --project_dir=.` or the Gradle output path.
   - Deploy with `android run --device <serial> --apks <apk-path>` when possible; otherwise use `adb install -r`.
   - If install fails because another `one.mixin.messenger` build has a different signature, report the blocker and ask before uninstalling or clearing data.
   - Do not clear app data or uninstall by default, because the regression must begin from logout when an account is already present.

5. Start from logout, then register a new account.
   - Launch the app and inspect the current screen with `android layout --device <serial> --pretty`.
   - If the app is logged in, navigate to logout and complete logout first. Capture evidence before and after logout.
   - If logout requires mnemonic backup, let the user complete that sensitive step manually. Do not use screenshots, UI dumps, logs, clipboard, or OCR on screens that show mnemonic words or mnemonic QR codes.
   - If the app is already logged out or freshly installed, record that state and continue to registration.
   - Register a new account. If phone number, SMS, captcha, or other external verification is needed, ask the user for the required input at the moment it is needed.
   - Set and confirm the PIN as `147258`. Use `147258` for later PIN prompts.
   - Do not expose real phone numbers, verification codes, auth tokens, private URLs, or account identifiers in the final report.

6. Execute the scoped regression.
   - Prefer `android layout --device <serial> --pretty` for state checks.
   - Use `android layout --device <serial> --diff --pretty` after interactions to keep evidence small.
   - Use `android screen capture -o <path>` for visual checks, WebViews, animations, or ambiguous layout dumps. The current CLI captures from the active/default device and does not accept `--device` for `screen capture`. Visually inspect screenshots before acting on them.
   - Interact with UI using `adb -s <serial> shell input tap`, `adb -s <serial> shell input swipe`, and `adb -s <serial> shell input text`, based on layout `center` coordinates.
   - Wait and re-check layout when network content or asynchronous UI is loading.
   - Stop immediately and report if the app crashes, freezes, exits unexpectedly, or registration cannot proceed.

7. Report results.
   - Summarize the requested period, commits/files covered, device serial/model, build variant, APK path, and package name.
   - List each verified item as `PASSED`, `FAILED`, `BLOCKED`, `MANUAL_MNEMONIC_BACKUP_REQUIRED`, `BLOCKED_NEEDS_EXISTING_DATA_ACCOUNT`, or `NOT VERIFIED`.
   - Include concise evidence: commands run, key layout text/resource ids, screenshot paths, and crash/log snippets when relevant.
   - Clearly separate product failures from environment blockers such as missing device, missing SMS code, unavailable network, or build failure.

## Useful Commands

```bash
git status --short
git log --since "2026-06-01 00:00" --until "2026-06-02 23:59" --oneline --decorate
git diff --stat <base>..<head>
git diff --name-only <base>..<head>

adb devices -l
./gradlew :app:assembleGooglePlayDebug
android describe --project_dir=.
android run --device <serial> --apks <apk-path>
android layout --device <serial> --pretty
android layout --device <serial> --diff --pretty
android screen capture -o /tmp/mixin-regression.png
adb -s <serial> shell input tap <x> <y>
adb -s <serial> shell input text 147258
```
