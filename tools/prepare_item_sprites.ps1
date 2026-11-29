$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing

$projectRoot = Split-Path -Parent $PSScriptRoot
$sourceDir = Join-Path $projectRoot 'assets/item_sources'
$outputDir = Join-Path $projectRoot 'assets/items'
New-Item -ItemType Directory -Force -Path $outputDir | Out-Null

function Remove-ConnectedWhiteBackground([System.Drawing.Bitmap]$Image) {
	$width = $Image.Width
	$height = $Image.Height
	$visited = [bool[]]::new($width * $height)
	$queue = [System.Collections.Generic.Queue[int]]::new()
	for ($x = 0; $x -lt $width; $x++) {
		$queue.Enqueue($x)
		$queue.Enqueue(($height - 1) * $width + $x)
	}
	for ($y = 1; $y -lt ($height - 1); $y++) {
		$queue.Enqueue($y * $width)
		$queue.Enqueue($y * $width + $width - 1)
	}
	while ($queue.Count -gt 0) {
		$index = $queue.Dequeue()
		if ($visited[$index]) { continue }
		$visited[$index] = $true
		$x = $index % $width
		$y = [int][Math]::Floor($index / $width)
		$color = $Image.GetPixel($x, $y)
		if ($color.R -lt 242 -or $color.G -lt 242 -or $color.B -lt 242) { continue }
		$Image.SetPixel($x, $y, [System.Drawing.Color]::Transparent)
		if ($x -gt 0) { $queue.Enqueue($index - 1) }
		if ($x -lt ($width - 1)) { $queue.Enqueue($index + 1) }
		if ($y -gt 0) { $queue.Enqueue($index - $width) }
		if ($y -lt ($height - 1)) { $queue.Enqueue($index + $width) }
	}
}

function Remove-ConnectedDarkBackground([System.Drawing.Bitmap]$Image) {
	$width = $Image.Width
	$height = $Image.Height
	$visited = [bool[]]::new($width * $height)
	$queue = [System.Collections.Generic.Queue[int]]::new()
	for ($x = 0; $x -lt $width; $x++) {
		$queue.Enqueue($x)
		$queue.Enqueue(($height - 1) * $width + $x)
	}
	for ($y = 1; $y -lt ($height - 1); $y++) {
		$queue.Enqueue($y * $width)
		$queue.Enqueue($y * $width + $width - 1)
	}
	while ($queue.Count -gt 0) {
		$index = $queue.Dequeue()
		if ($visited[$index]) { continue }
		$visited[$index] = $true
		$x = $index % $width
		$y = [int][Math]::Floor($index / $width)
		$color = $Image.GetPixel($x, $y)
		if ($color.R -gt 48 -or $color.G -gt 48 -or $color.B -gt 48) { continue }
		$Image.SetPixel($x, $y, [System.Drawing.Color]::Transparent)
		if ($x -gt 0) { $queue.Enqueue($index - 1) }
		if ($x -lt ($width - 1)) { $queue.Enqueue($index + 1) }
		if ($y -gt 0) { $queue.Enqueue($index - $width) }
		if ($y -lt ($height - 1)) { $queue.Enqueue($index + $width) }
	}
}

function Save-ItemIcon([string]$SourceName, [string]$OutputName, [string]$BackgroundMode) {
	$sourceBitmap = [System.Drawing.Bitmap]::new((Join-Path $sourceDir $SourceName))
	$bitmap = [System.Drawing.Bitmap]::new($sourceBitmap.Width, $sourceBitmap.Height, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
	$copyGraphics = [System.Drawing.Graphics]::FromImage($bitmap)
	$copyGraphics.DrawImage($sourceBitmap, 0, 0, $sourceBitmap.Width, $sourceBitmap.Height)
	$copyGraphics.Dispose()
	$sourceBitmap.Dispose()
	if ($BackgroundMode -eq 'white') { Remove-ConnectedWhiteBackground $bitmap }
	if ($BackgroundMode -eq 'dark') { Remove-ConnectedDarkBackground $bitmap }
	$minX = $bitmap.Width; $minY = $bitmap.Height; $maxX = -1; $maxY = -1
	for ($y = 0; $y -lt $bitmap.Height; $y++) {
		for ($x = 0; $x -lt $bitmap.Width; $x++) {
			if ($bitmap.GetPixel($x, $y).A -eq 0) { continue }
			$minX = [Math]::Min($minX, $x); $minY = [Math]::Min($minY, $y)
			$maxX = [Math]::Max($maxX, $x); $maxY = [Math]::Max($maxY, $y)
		}
	}
	$crop = $bitmap.Clone([System.Drawing.Rectangle]::new($minX, $minY, $maxX - $minX + 1, $maxY - $minY + 1), [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
	$canvas = [System.Drawing.Bitmap]::new(32, 32, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
	$graphics = [System.Drawing.Graphics]::FromImage($canvas)
	$graphics.Clear([System.Drawing.Color]::Transparent)
	$graphics.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::NearestNeighbor
	$graphics.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::Half
	$scale = [Math]::Min(28.0 / $crop.Width, 28.0 / $crop.Height)
	$outWidth = [int][Math]::Round($crop.Width * $scale)
	$outHeight = [int][Math]::Round($crop.Height * $scale)
	$graphics.DrawImage($crop, [int][Math]::Floor((32 - $outWidth) / 2.0), [int][Math]::Floor((32 - $outHeight) / 2.0), $outWidth, $outHeight)
	$canvas.Save((Join-Path $outputDir $OutputName), [System.Drawing.Imaging.ImageFormat]::Png)
	$graphics.Dispose(); $canvas.Dispose(); $crop.Dispose(); $bitmap.Dispose()
}

Save-ItemIcon 'potion_reference.png' 'potion.png' 'white'
Save-ItemIcon 'restore_all_reference.png' 'restore_all.png' 'white'
Save-ItemIcon 'max_revive_reference.png' 'max_revive.png' 'none'
Save-ItemIcon 'revive_reference.png' 'revive.png' 'dark'
Save-ItemIcon 'xp_reference.png' 'xp_shard.png' 'none'
Write-Output "Prepared inventory icons in $outputDir"
