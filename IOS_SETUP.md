# Shadow Hub — iOS & iPad Setup Guide

Build and install Shadow Hub on your iPhone/iPad **for free**, no Apple Developer account needed.

---

## Option 1: Codemagic (Easiest — Recommended)

Codemagic builds your iOS app in the cloud on a real Mac. **Free tier: 500 min/month.**

### Steps:

1. **Push your code to GitHub/GitLab/Bitbucket**
   ```bash
   git init
   git add .
   git commit -m "Initial commit"
   git remote add origin https://github.com/YOUR_USERNAME/ai_hub.git
   git push -u origin main
   ```

2. **Sign up at [codemagic.io](https://codemagic.io)** (free, no credit card)

3. **Connect your repository**
   - Click "Add application"
   - Select your GitHub repo
   - Codemagic auto-detects the `codemagic.yaml` config

4. **Start a build**
   - Click "Start new build"
   - Select the `ios-build` workflow
   - Wait ~10-15 minutes

5. **Download the .ipa**
   - Once done, download `ShadowHub.ipa` from the build artifacts

6. **Install on your device** → See "Installing the IPA" below

---

## Option 2: GitHub Actions (Also Free)

If your repo is on GitHub, Actions provides free macOS runners.

### Steps:

1. **Push code to GitHub** (same as above)

2. **Add secrets** (optional but recommended):
   - Go to repo → Settings → Secrets and variables → Actions
   - Add these secrets:
     - `GEMINI_API_KEY`
     - `OPENROUTER_API_KEY`
     - `HF_API_KEY`
   - If you skip this, the app still works with built-in free keys

3. **Trigger the build**:
   - Push to `main` branch triggers it automatically
   - Or go to Actions tab → "Build iOS IPA" → "Run workflow"

4. **Download artifact**:
   - Go to the completed workflow run
   - Download `ShadowHub-iOS` artifact (contains the .ipa)

5. **Install on your device** → See "Installing the IPA" below

---

## Installing the IPA on iPhone/iPad (Free)

Since the .ipa is **unsigned**, you need to sideload it. Here are the free methods:

### Method A: AltStore (Best for iPhone/iPad)

1. **Download AltStore**: [altstore.io](https://altstore.io)
   - Install AltServer on your Windows PC
   - Connect your iPhone/iPad via USB

2. **Install AltStore on your device**:
   - Open AltServer on PC (system tray)
   - Click "Install AltStore" → select your device
   - Enter your Apple ID (free, not a developer account)

3. **Sideload the IPA**:
   - Open AltStore on your iPhone/iPad
   - Go to "My Apps" tab → tap the `+` button
   - Select `ShadowHub.ipa`
   - Wait for installation

4. **Important**: Apps last 7 days before needing refresh. Keep AltServer running on your PC and connect your phone to the same Wi-Fi to auto-refresh.

### Method B: Sideloadly (Windows)

1. **Download Sideloadly**: [sideloadly.io](https://sideloadly.io)

2. **Connect your iPhone/iPad** via USB to your PC

3. **Drag and drop** `ShadowHub.ipa` into Sideloadly

4. **Enter your Apple ID** (free personal account works)

5. **Click "Start"** — the app installs on your device

6. **Trust the app**: On your device go to:
   Settings → General → VPN & Device Management → tap your Apple ID → Trust

7. **Same 7-day refresh** applies — re-sideload when expired

### Method C: TrollStore (Permanent, No Refresh — if eligible)

If your device runs iOS 14.0–16.6.1 or iOS 17.0:

1. Check eligibility at [ios.cfw.guide/installing-trollstore](https://ios.cfw.guide/installing-trollstore/)
2. Install TrollStore following the guide for your iOS version
3. Transfer `ShadowHub.ipa` to your device (AirDrop, iCloud, email)
4. Open with TrollStore → **permanently installed**, no 7-day limit, no Apple ID needed

---

## Troubleshooting

### "Untrusted Developer" error
→ Settings → General → VPN & Device Management → Trust the profile

### "Unable to install" or "Integrity could not be verified"
→ Make sure you're using a free Apple ID that hasn't been used to sideload 3+ apps already (free accounts have a 3-app limit)

### App crashes on launch
→ Make sure the .ipa was built for the correct architecture (arm64). Codemagic/GitHub Actions handle this automatically.

### CocoaPods issues during build
→ The `pod install --repo-update` step should handle this. If not, try clearing the Pods cache in the CI config.

---

## iPad-Specific Notes

- Shadow Hub supports **all iPad orientations** including landscape
- Works with **Split View** and **Slide Over** multitasking
- Supports **external keyboard** input
- The responsive UI adapts to larger iPad screens automatically

---

## Quick Reference

| Method | Cost | Refresh Needed | Ease |
|--------|------|---------------|------|
| Codemagic + AltStore | Free | Every 7 days | ⭐⭐⭐⭐ |
| GitHub Actions + Sideloadly | Free | Every 7 days | ⭐⭐⭐⭐ |
| TrollStore (if eligible) | Free | Never | ⭐⭐⭐⭐⭐ |
