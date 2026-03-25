# PowerShell script to resize app icon - Fixed version
Add-Type -AssemblyName System.Drawing

# Load the image
$imagePath = "C:\Users\Shadow\AppData\Local\Temp\cascade\image_1.jpg"
$sourceImage = [System.Drawing.Image]::FromFile($imagePath)

# Function to create resized icon
function Create-Icon {
    param($sourceImg, $targetSize, $outputPath)
    
    # Create square canvas
    $maxSize = [Math]::Max($sourceImg.Width, $sourceImg.Height)
    $squareImage = New-Object System.Drawing.Bitmap($maxSize, $maxSize)
    $graphics = [System.Drawing.Graphics]::FromImage($squareImage)
    $graphics.Clear([System.Drawing.Color]::White)
    $graphics.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
    
    # Center the image
    $x = ($maxSize - $sourceImg.Width) / 2
    $y = ($maxSize - $sourceImg.Height) / 2
    $graphics.DrawImage($sourceImg, $x, $y, $sourceImg.Width, $sourceImg.Height)
    $graphics.Dispose()
    
    # Resize to target
    $resized = New-Object System.Drawing.Bitmap($targetSize, $targetSize)
    $g = [System.Drawing.Graphics]::FromImage($resized)
    $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
    $g.DrawImage($squareImage, 0, 0, $targetSize, $targetSize)
    $g.Dispose()
    
    # Save
    $resized.Save($outputPath, [System.Drawing.Imaging.ImageFormat]::Png)
    
    # Cleanup
    $resized.Dispose()
    $squareImage.Dispose()
}

# Android icon sizes
$androidSizes = @(
    @{Size=48; Density="mdpi"},
    @{Size=72; Density="hdpi"},
    @{Size=96; Density="xhdpi"},
    @{Size=144; Density="xxhdpi"},
    @{Size=192; Density="xxxhdpi"}
)

$basePath = "c:\Users\Shadow\Downloads\ai_hub\ai_hub\android\app\src\main\res"

# Generate Android icons
foreach ($item in $androidSizes) {
    $folder = Join-Path $basePath "mipmap-$($item.Density)"
    if (-not (Test-Path $folder)) {
        New-Item -ItemType Directory -Path $folder -Force | Out-Null
    }
    
    $outputPath = Join-Path $folder "ic_launcher.png"
    Create-Icon -sourceImg $sourceImage -targetSize $item.Size -outputPath $outputPath
    Write-Host "Created $($item.Density): $($item.Size)x$($item.Size)"
}

# iOS icon sizes
$iosSizes = @(20, 29, 40, 58, 60, 76, 80, 87, 120, 152, 167, 180, 1024)
$iosPath = "c:\Users\Shadow\Downloads\ai_hub\ai_hub\ios\Runner\Assets.xcassets\AppIcon.appiconset"

if (-not (Test-Path $iosPath)) {
    New-Item -ItemType Directory -Path $iosPath -Force | Out-Null
}

# Generate iOS icons
foreach ($size in $iosSizes) {
    $outputPath = Join-Path $iosPath "Icon-$size.png"
    Create-Icon -sourceImg $sourceImage -targetSize $size -outputPath $outputPath
    Write-Host "Created iOS icon: ${size}x${size}"
}

# Cleanup source
$sourceImage.Dispose()

Write-Host ""
Write-Host "All app icons created successfully!"
