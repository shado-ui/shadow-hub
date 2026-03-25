from PIL import Image
import os

# Load the uploaded image
img_path = r'C:\Users\Shadow\AppData\Local\Temp\cascade\image_1.jpg'
img = Image.open(img_path)
img = img.convert('RGB')

# Create square image (centered)
size = max(img.size)
img_square = Image.new('RGB', (size, size), (255, 255, 255))
offset = ((img_square.size[0] - img.size[0]) // 2, (img_square.size[1] - img.size[1]) // 2)
img_square.paste(img, offset)

# Android icon sizes
android_sizes = [
    (48, 'mdpi'),
    (72, 'hdpi'),
    (96, 'xhdpi'),
    (144, 'xxhdpi'),
    (192, 'xxxhdpi')
]

base_path = r'c:\Users\Shadow\Downloads\ai_hub\ai_hub\android\app\src\main\res'

# Generate Android icons
for size_px, density in android_sizes:
    folder = os.path.join(base_path, f'mipmap-{density}')
    os.makedirs(folder, exist_ok=True)
    resized = img_square.resize((size_px, size_px), Image.Resampling.LANCZOS)
    resized.save(os.path.join(folder, 'ic_launcher.png'))
    print(f'Created {density}: {size_px}x{size_px}')

# iOS icon sizes (for Assets.xcassets/AppIcon.appiconset)
ios_sizes = [
    20, 29, 40, 58, 60, 76, 80, 87, 120, 152, 167, 180, 1024
]

ios_path = r'c:\Users\Shadow\Downloads\ai_hub\ai_hub\ios\Runner\Assets.xcassets\AppIcon.appiconset'
os.makedirs(ios_path, exist_ok=True)

# Generate iOS icons
for size_px in ios_sizes:
    resized = img_square.resize((size_px, size_px), Image.Resampling.LANCZOS)
    resized.save(os.path.join(ios_path, f'Icon-{size_px}.png'))
    print(f'Created iOS icon: {size_px}x{size_px}')

print('\n✓ All app icons created successfully!')
