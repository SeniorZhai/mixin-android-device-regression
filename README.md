# Mixin Android Device Regression Skill

Codex skill for verifying Mixin Android changes from a past date range on a physical Android device.

The skill is tailored for `/Users/senior/Documents/Mixin/android` and uses the `android-cli` / `adb` workflow to build, install, operate `one.mixin.messenger`, start from logout, register a fresh account, set PIN `147258`, and summarize what was tested.

## Install

Install with Codex's skill installer:

```bash
python /Users/senior/.codex/skills/.system/skill-installer/scripts/install-skill-from-github.py \
  --repo seniorzhai/mixin-android-device-regression \
  --path mixin-android-device-regression
```

Or clone and install locally:

```bash
git clone https://github.com/seniorzhai/mixin-android-device-regression.git
cd mixin-android-device-regression
./install.sh
```

Restart Codex after installing so the new skill is picked up.

## Usage

Ask Codex to use the skill, for example:

```text
使用 $mixin-android-device-regression 验证 Mixin Android 上周的真机回归
```

The default workflow:

- Resolve the requested date range into concrete dates.
- Inspect commits and changed files for that period.
- Build `:app:assembleGooglePlayDebug`.
- Install and run package `one.mixin.messenger` on the selected physical device.
- Start from logout, then register a new account.
- Use PIN `147258` for PIN setup, confirmation, and later PIN prompts.
- Execute focused checks for the changed areas.
- Report `PASSED`, `FAILED`, `BLOCKED`, `MANUAL_MNEMONIC_BACKUP_REQUIRED`, `BLOCKED_NEEDS_EXISTING_DATA_ACCOUNT`, or `NOT VERIFIED`.

## Fixed Logout And Registration Flow

The skill records the fast path so repeated regressions do not need to rediscover the same UI:

- Logged-in home -> bottom tab `更多`.
- `更多` -> top-right settings.
- `设置` -> `账号`.
- `账号` -> `退出登录`.
- If account recovery requires mnemonic backup before logout, treat that as expected. The user completes the mnemonic backup manually on the device.
- After logout reaches the landing screen, tap create account.
- Complete captcha manually when shown.
- Enter nickname, set PIN `147258`, confirm PIN `147258`, and complete the PIN risk confirmation.

## Privacy

The skill does not record, screenshot, OCR, store, or summarize mnemonic words, QR recovery data, SMS codes, auth tokens, private account identifiers, or private/internal URLs.

If a regression needs a high-data account, such as existing wallet history, active perps positions, membership expiration state, trade history, or mature Web3 assets, the skill reports `BLOCKED_NEEDS_EXISTING_DATA_ACCOUNT` instead of pretending a new account covers it.

