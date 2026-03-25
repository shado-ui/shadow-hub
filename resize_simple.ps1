# Simple PowerShell script to resize app icon
Add-Type -AssemblyName System.Drawing

$imagePath = "C:\Users\Shadow\AppData\Local\Temp\cascade\image_1.jpg"

# Load source image
try {
    $img = [System.Drawing.Image]::FromFile($imagePath)
    Write-Host "Loaded image: $($img.Width)x$($img.Height)"
} catch {
    Write-Host "Error loading image: $_"
    exit 1
}

# Function to resize and save
function Resize-AndSave {
    param($sourceImage, $size, $path)
    
    try {
        # Create new bitmap
        $newImg = New-Object System.Drawing.Bitmap($size, $size)
        $graphics = [System.Drawing.Graphics]::FromImage($newImg)
        $graphics.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
        $graphics.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::HighQuality
        $graphics.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
        
        # Draw resized image
        $graphics.DrawImage($sourceImage, 0, 0, $size, $size)
        $graphics.Dispose()
        
        # Ensure directory exists
        $dir = Split-Path $path
        if (-not (Test-Path $dir)) {
            New-Item -ItemType Directory -Path $dir -Force | Out-Null
        }
        
        # Save as PNG
        $newImg.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
        $newImg.Dispose()
        
        $fileSize = (Get-Item $path).Length
        Write-Host "Created: $path ($fileSize bytes)"
        return $true
    } catch {
        Write-Host "Error creating $path : $_"
        return $false
    }
}

# Android sizes
$basePath = "c:\Users\Shadow\Downloads\ai_hub\ai_hub\android\app\src\main\res"
$androidIcons = @(
    @{Size=48; Folder="mipmap-mdpi"},
    @{Size=72; Folder="mipmap-hdpi"},
    @{Size=96; Folder="mipmap-xhdpi"},
    @{Size=144; Folder="mipmap-xxhdpi"},
    @{Size=192; Folder="mipmap-xxxhdpi"}
)

Write-Host "`nCreating Android icons..."
foreach ($icon in $androidIcons) {
    $path = Join-Path $basePath "$($icon.Folder)\ic_launcher.png"
    Resize-AndSave -sourceImage $img -size $icon.Size -path $path
}

# iOS sizes
$iosPath = "c:\Users\Shadow\Downloads\ai_hub\ai_hub\ios\Runner\Assets.xcassets\AppIcon.appiconset"
$iosSizes = @(20, 29, 40, 58, 60, 76, 80, 87, 120, 152, 167, 180, 1024)

Write-Host "`nCreating iOS icons..."
foreach ($size in $iosSizes) {
    $path = Join-Path $iosPath "Icon-$size.png"
    Resize-AndSave -sourceImage $img -size $size -path $path
}

# Cleanup
$img.Dispose()

Write-Host "`nDone! All icons created."
