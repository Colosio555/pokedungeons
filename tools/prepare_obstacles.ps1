$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing

$projectRoot = Split-Path -Parent $PSScriptRoot
$sourceDir = Join-Path $projectRoot 'assets/obstacle_sources'
$outputDir = Join-Path $projectRoot 'assets/objects'
New-Item -ItemType Directory -Force -Path $outputDir | Out-Null

function Save-FittedSprite([System.Drawing.Bitmap]$Image, [string]$Path) {
    $canvas = [System.Drawing.Bitmap]::new(24, 24, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $graphics = [System.Drawing.Graphics]::FromImage($canvas)
    $graphics.Clear([System.Drawing.Color]::Transparent)
    $graphics.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::NearestNeighbor
    $graphics.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::Half
    $minX = $Image.Width; $minY = $Image.Height; $maxX = -1; $maxY = -1
    for ($y = 0; $y -lt $Image.Height; $y++) {
        for ($x = 0; $x -lt $Image.Width; $x++) {
            if ($Image.GetPixel($x, $y).A -eq 0) { continue }
            $minX = [Math]::Min($minX, $x); $minY = [Math]::Min($minY, $y)
            $maxX = [Math]::Max($maxX, $x); $maxY = [Math]::Max($maxY, $y)
        }
    }
    $crop = $Image.Clone([System.Drawing.Rectangle]::new($minX, $minY, $maxX - $minX + 1, $maxY - $minY + 1), [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $scale = [Math]::Min(22.0 / $crop.Width, 22.0 / $crop.Height)
    $width = [int][Math]::Round($crop.Width * $scale)
    $height = [int][Math]::Round($crop.Height * $scale)
    $x = [int][Math]::Floor((24 - $width) / 2.0)
    $y = [int][Math]::Floor((24 - $height) / 2.0)
    $graphics.DrawImage($crop, $x, $y, $width, $height)
    $canvas.Save($Path, [System.Drawing.Imaging.ImageFormat]::Png)
    $crop.Dispose()
    $graphics.Dispose()
    $canvas.Dispose()
}

function Remove-RockBackdrop([System.Drawing.Bitmap]$Image) {
    $width = $Image.Width; $height = $Image.Height
    $points = [System.Drawing.Point[]]@(
        [System.Drawing.Point]::new(43, 2), [System.Drawing.Point]::new(55, 3),
        [System.Drawing.Point]::new(64, 7), [System.Drawing.Point]::new(70, 14),
        [System.Drawing.Point]::new(78, 20), [System.Drawing.Point]::new(84, 29),
        [System.Drawing.Point]::new(88, 40), [System.Drawing.Point]::new(90, 49),
        [System.Drawing.Point]::new(87, 58), [System.Drawing.Point]::new(87, 66),
        [System.Drawing.Point]::new(82, 74), [System.Drawing.Point]::new(77, 81),
        [System.Drawing.Point]::new(69, 86), [System.Drawing.Point]::new(61, 89),
        [System.Drawing.Point]::new(53, 91), [System.Drawing.Point]::new(44, 89),
        [System.Drawing.Point]::new(36, 87), [System.Drawing.Point]::new(28, 85),
        [System.Drawing.Point]::new(21, 81), [System.Drawing.Point]::new(15, 75),
        [System.Drawing.Point]::new(10, 68), [System.Drawing.Point]::new(7, 59),
        [System.Drawing.Point]::new(8, 50), [System.Drawing.Point]::new(10, 42),
        [System.Drawing.Point]::new(14, 34), [System.Drawing.Point]::new(18, 27),
        [System.Drawing.Point]::new(22, 19), [System.Drawing.Point]::new(29, 12),
        [System.Drawing.Point]::new(35, 7)
    )
    $path = [System.Drawing.Drawing2D.GraphicsPath]::new()
    $path.AddPolygon($points)
    for ($y = 0; $y -lt $height; $y++) {
        for ($x = 0; $x -lt $width; $x++) {
            if ($path.IsVisible($x + 0.5, $y + 0.5)) { continue }
            $color = $Image.GetPixel($x, $y)
            $Image.SetPixel($x, $y, [System.Drawing.Color]::FromArgb(0, $color.R, $color.G, $color.B))
        }
    }
    $path.Dispose()
}

function Remove-IceBackdrop([System.Drawing.Bitmap]$Image) {
    $width = $Image.Width; $height = $Image.Height
    $points = [System.Drawing.Point[]]@(
        [System.Drawing.Point]::new(18, 2), [System.Drawing.Point]::new(29, 2),
        [System.Drawing.Point]::new(37, 7), [System.Drawing.Point]::new(43, 14),
        [System.Drawing.Point]::new(48, 22), [System.Drawing.Point]::new(51, 31),
        [System.Drawing.Point]::new(47, 39), [System.Drawing.Point]::new(42, 45),
        [System.Drawing.Point]::new(35, 50), [System.Drawing.Point]::new(27, 53),
        [System.Drawing.Point]::new(19, 51), [System.Drawing.Point]::new(12, 47),
        [System.Drawing.Point]::new(7, 41), [System.Drawing.Point]::new(4, 34),
        [System.Drawing.Point]::new(5, 27), [System.Drawing.Point]::new(9, 20),
        [System.Drawing.Point]::new(12, 13), [System.Drawing.Point]::new(16, 7)
    )
    $path = [System.Drawing.Drawing2D.GraphicsPath]::new()
    $path.AddPolygon($points)
    for ($y = 0; $y -lt $height; $y++) {
        for ($x = 0; $x -lt $width; $x++) {
            if ($path.IsVisible($x + 0.5, $y + 0.5)) { continue }
            $color = $Image.GetPixel($x, $y)
            $Image.SetPixel($x, $y, [System.Drawing.Color]::FromArgb(0, $color.R, $color.G, $color.B))
        }
    }
    $path.Dispose()
}

$rock = [System.Drawing.Bitmap]::new((Join-Path $sourceDir 'rock_reference.png'))
Remove-RockBackdrop $rock
Save-FittedSprite $rock (Join-Path $outputDir 'rock.png')
$rock.Dispose()

$ice = [System.Drawing.Bitmap]::new((Join-Path $sourceDir 'ice_reference.png'))
Remove-IceBackdrop $ice
Save-FittedSprite $ice (Join-Path $outputDir 'ice_crystals.png')
$ice.Dispose()

Write-Output "Prepared obstacle sprites in $outputDir"
