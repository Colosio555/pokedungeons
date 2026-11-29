$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing

$projectRoot = Split-Path -Parent $PSScriptRoot
$sourcePath = Join-Path $projectRoot 'assets/enemies/geodude_sheet.png'
$outputPath = Join-Path $projectRoot 'assets/enemies/geodude_clean.png'
$source = [System.Drawing.Bitmap]::new($sourcePath)
$image = [System.Drawing.Bitmap]::new($source.Width, $source.Height, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
$graphics = [System.Drawing.Graphics]::FromImage($image)
$graphics.DrawImage($source, 0, 0, $source.Width, $source.Height)
$graphics.Dispose()
$source.Dispose()
$background = $image.GetPixel(0, 0)
for ($y = 0; $y -lt $image.Height; $y++) {
    for ($x = 0; $x -lt $image.Width; $x++) {
        $color = $image.GetPixel($x, $y)
        if ([Math]::Abs($color.R - $background.R) -le 5 -and [Math]::Abs($color.G - $background.G) -le 5 -and [Math]::Abs($color.B - $background.B) -le 5) {
            $image.SetPixel($x, $y, [System.Drawing.Color]::FromArgb(0, $color.R, $color.G, $color.B))
        }
    }
}
$image.Save($outputPath, [System.Drawing.Imaging.ImageFormat]::Png)
$image.Dispose()
Write-Output "Prepared transparent Geodude sheet at $outputPath"
