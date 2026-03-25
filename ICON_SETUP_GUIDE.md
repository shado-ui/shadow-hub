# App Icon Setup Guide

## Your Image
I can see your uploaded photo. To use it as the app icon, follow these steps:

## Quick Setup (Recommended)

### Option 1: Use Online Tool (Easiest)
1. Go to **https://appicon.co/** or **https://easyappicon.com/**
2. Upload your photo
3. Download the generated icon pack
4. Extract and copy files to the appropriate folders below

### Option 2: Manual Resize

Use any image editor (Photoshop, GIMP, Paint.NET, or online tools like Pixlr) to create these sizes:

## Android Icons Needed

Place these in: `android/app/src/main/res/`

| Folder | Size | Filename |
|--------|------|----------|
| `mipmap-mdpi/` | 48x48 | ic_launcher.png |
| `mipmap-hdpi/` | 72x72 | ic_launcher.png |
| `mipmap-xhdpi/` | 96x96 | ic_launcher.png |
| `mipmap-xxhdpi/` | 144x144 | ic_launcher.png |
| `mipmap-xxxhdpi/` | 192x192 | ic_launcher.png |

## iOS Icons Needed

Place these in: `ios/Runner/Assets.xcassets/AppIcon.appiconset/`

| Filename | Size |
|----------|------|
| Icon-App-20x20@1x.png | 20x20 |
| Icon-App-20x20@2x.png | 40x40 |
| Icon-App-20x20@3x.png | 60x60 |
| Icon-App-29x29@1x.png | 29x29 |
| Icon-App-29x29@2x.png | 58x58 |
| Icon-App-29x29@3x.png | 87x87 |
| Icon-App-40x40@1x.png | 40x40 |
| Icon-App-40x40@2x.png | 80x80 |
| Icon-App-40x40@3x.png | 120x120 |
| Icon-App-60x60@2x.png | 120x120 |
| Icon-App-60x60@3x.png | 180x180 |
| Icon-App-76x76@1x.png | 76x76 |
| Icon-App-76x76@2x.png | 152x152 |
| Icon-App-83.5x83.5@2x.png | 167x167 |
| Icon-App-1024x1024@1x.png | 1024x1024 |

## After Adding Icons

Run these commands to rebuild:
```bash
flutter clean
flutter pub get
flutter run
```

## Notes
- All icons must be PNG format
- Use square images for best results
- The image will be automatically cropped/scaled to fit
- iOS requires all sizes listed above
- Android only needs the 5 sizes listed
