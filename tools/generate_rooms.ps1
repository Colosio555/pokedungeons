$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing

$projectRoot = Split-Path -Parent $PSScriptRoot
$sourcePath = Join-Path $projectRoot 'assets/cueva_perdida_entrada.png'
$roomsPath = Join-Path $projectRoot 'assets/rooms'
$sideReferencePath = Join-Path $projectRoot 'assets/side_exit_reference.png'
New-Item -ItemType Directory -Force -Path $roomsPath | Out-Null

$base = [System.Drawing.Bitmap]::new(344, 192, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
$baseGraphics = [System.Drawing.Graphics]::FromImage($base)
$baseGraphics.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::NearestNeighbor
$baseGraphics.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::Half
$source = [System.Drawing.Bitmap]::new($sourcePath)
$baseGraphics.DrawImage($source, 0, 0, 344, 192)
$source.Dispose()
$baseGraphics.Dispose()

$sideSource = [System.Drawing.Bitmap]::new($sideReferencePath)
$sideCrop = $sideSource.Clone([System.Drawing.Rectangle]::new(24, 0, 160, 246), [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
$sideTile = [System.Drawing.Bitmap]::new(40, 62, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
$sideGraphics = [System.Drawing.Graphics]::FromImage($sideTile)
$sideGraphics.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::NearestNeighbor
$sideGraphics.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::Half
$sideGraphics.DrawImage($sideCrop, 0, 0, 40, 62)
$sideGraphics.Dispose()
$sideCrop.Dispose()
$sideSource.Dispose()

function Fill-Rect($Graphics, $Color, [int]$X, [int]$Y, [int]$Width, [int]$Height) {
    $brush = [System.Drawing.SolidBrush]::new($Color)
    $Graphics.FillRectangle($brush, $X, $Y, $Width, $Height)
    $brush.Dispose()
}

function Draw-FloorPattern($Graphics, [string]$Kind, [System.Random]$Random) {
    $darkStone = [System.Drawing.Pen]::new([System.Drawing.Color]::FromArgb(92, 86, 75), 1)
    $lightStone = [System.Drawing.Pen]::new([System.Drawing.Color]::FromArgb(178, 174, 139), 1)
    switch ($Kind) {
        'stone' {
            for ($i = 0; $i -lt 94; $i++) {
                $x = $Random.Next(42, 302); $y = $Random.Next(39, 153)
                $length = $Random.Next(3, 8)
                $Graphics.DrawLine($darkStone, $x, $y, $x + $length, $y)
                if (($i % 2) -eq 0) { $Graphics.DrawLine($lightStone, $x + 1, $y + 1, $x + $length - 1, $y + 1) }
            }
        }
        'moss' {
            $moss = [System.Drawing.Pen]::new([System.Drawing.Color]::FromArgb(63, 91, 49), 1)
            $mossLight = [System.Drawing.Pen]::new([System.Drawing.Color]::FromArgb(164, 181, 88), 1)
            for ($i = 0; $i -lt 50; $i++) {
                $x = $Random.Next(42, 302); $y = $Random.Next(39, 153)
                $length = $Random.Next(3, 9)
                $Graphics.DrawLine($moss, $x, $y, $x + $length, $y)
                $Graphics.DrawLine($moss, $x + 1, $y + 1, $x + 2, $y + 1)
                if (($i % 2) -eq 0) { $Graphics.DrawLine($mossLight, $x + 2, $y + 2, $x + 4, $y + 2) }
            }
            $moss.Dispose(); $mossLight.Dispose()
        }
        'ember' {
            $crack = [System.Drawing.Pen]::new([System.Drawing.Color]::FromArgb(110, 52, 43), 1)
            $glow = [System.Drawing.Pen]::new([System.Drawing.Color]::FromArgb(232, 126, 56), 1)
            for ($i = 0; $i -lt 22; $i++) {
                $x = $Random.Next(43, 299); $y = $Random.Next(41, 150)
                $length = $Random.Next(10, 20)
                $Graphics.DrawLine($crack, $x, $y, $x + 2, $y + 2)
                $Graphics.DrawLine($crack, $x + 2, $y + 2, $x + $length, $y + 1)
                $Graphics.DrawLine($glow, $x + 3, $y + 3, $x + $length - 1, $y + 2)
                if (($i % 2) -eq 0) { $Graphics.DrawLine($glow, $x + 5, $y + 3, $x + 3, $y + 6) }
            }
            $crack.Dispose(); $glow.Dispose()
        }
        'ice' {
            $ice = [System.Drawing.SolidBrush]::new([System.Drawing.Color]::FromArgb(126, 197, 215))
            $shine = [System.Drawing.Pen]::new([System.Drawing.Color]::FromArgb(222, 241, 235), 1)
            for ($i = 0; $i -lt 28; $i++) {
                $x = $Random.Next(45, 299); $y = $Random.Next(40, 150)
                $points = [System.Drawing.Point[]]@(
                    [System.Drawing.Point]::new($x + 3, $y),
                    [System.Drawing.Point]::new($x + 6, $y + 4),
                    [System.Drawing.Point]::new($x + 3, $y + 8),
                    [System.Drawing.Point]::new($x, $y + 4)
                )
                $Graphics.FillPolygon($ice, $points)
                $Graphics.DrawLine($shine, $x + 3, $y + 1, $x + 3, $y + 6)
            }
            $ice.Dispose(); $shine.Dispose()
        }
        'crystal' {
            $crystal = [System.Drawing.SolidBrush]::new([System.Drawing.Color]::FromArgb(130, 96, 180))
            $shine = [System.Drawing.Pen]::new([System.Drawing.Color]::FromArgb(215, 183, 231), 1)
            for ($i = 0; $i -lt 26; $i++) {
                $x = $Random.Next(45, 299); $y = $Random.Next(40, 150)
                $points = [System.Drawing.Point[]]@(
                    [System.Drawing.Point]::new($x + 3, $y),
                    [System.Drawing.Point]::new($x + 7, $y + 5),
                    [System.Drawing.Point]::new($x + 3, $y + 10),
                    [System.Drawing.Point]::new($x, $y + 5)
                )
                $Graphics.FillPolygon($crystal, $points)
                $Graphics.DrawLine($shine, $x + 3, $y + 1, $x + 3, $y + 8)
            }
            $crystal.Dispose(); $shine.Dispose()
        }
        'ruins' {
            $slab = [System.Drawing.Pen]::new([System.Drawing.Color]::FromArgb(74, 89, 84), 1)
            $edge = [System.Drawing.Pen]::new([System.Drawing.Color]::FromArgb(156, 158, 128), 1)
            $fill = [System.Drawing.SolidBrush]::new([System.Drawing.Color]::FromArgb(95, 63, 81, 75))
            for ($i = 0; $i -lt 28; $i++) {
                $x = $Random.Next(43, 294); $y = $Random.Next(40, 147)
                $w = $Random.Next(10, 19); $h = $Random.Next(6, 11)
                $Graphics.FillRectangle($fill, $x, $y, $w, $h)
                $Graphics.DrawRectangle($slab, $x, $y, $w, $h)
                $Graphics.DrawLine($edge, $x + 2, $y + 1, $x + $w - 2, $y + 1)
            }
            $fill.Dispose(); $slab.Dispose(); $edge.Dispose()
        }
        'shadow' {
            $shade = [System.Drawing.Pen]::new([System.Drawing.Color]::FromArgb(65, 52, 93), 1)
            $glow = [System.Drawing.Pen]::new([System.Drawing.Color]::FromArgb(137, 104, 171), 1)
            for ($i = 0; $i -lt 70; $i++) {
                $x = $Random.Next(42, 302); $y = $Random.Next(39, 153)
                $Graphics.DrawLine($shade, $x, $y, $x + $Random.Next(2, 5), $y)
                if (($i % 2) -eq 0) { $Graphics.DrawLine($glow, $x + 1, $y + 1, $x + 3, $y + 1) }
            }
            $shade.Dispose(); $glow.Dispose()
        }
        'mushrooms' {
            $cap = [System.Drawing.SolidBrush]::new([System.Drawing.Color]::FromArgb(190, 82, 125))
            $stem = [System.Drawing.Pen]::new([System.Drawing.Color]::FromArgb(191, 169, 118), 1)
            for ($i = 0; $i -lt 24; $i++) {
                $x = $Random.Next(44, 300); $y = $Random.Next(42, 148)
                Fill-Rect $Graphics ([System.Drawing.Color]::FromArgb(227, 148, 127)) $x $y 5 3
                $Graphics.FillEllipse($cap, $x - 1, $y - 3, 7, 5)
                $Graphics.DrawLine($stem, $x + 2, $y + 1, $x + 2, $y + 5)
            }
            $cap.Dispose(); $stem.Dispose()
        }
    }
    $darkStone.Dispose(); $lightStone.Dispose()
}

function Draw-SideExit($Graphics, [string]$Side, [System.Drawing.Bitmap]$Tile) {
    if ($Side -eq 'west') {
        $Graphics.DrawImage($Tile, 0, 65, 40, 62)
    } else {
        $Tile.RotateFlip([System.Drawing.RotateFlipType]::RotateNoneFlipX)
        $Graphics.DrawImage($Tile, 304, 65, 40, 62)
        $Tile.RotateFlip([System.Drawing.RotateFlipType]::RotateNoneFlipX)
    }
}

function Draw-SealedVerticalDoor($Graphics, [string]$Side, [System.Drawing.Color]$StoneColor) {
    $dark = [System.Drawing.Color]::FromArgb(76, 59, 66)
    $highlight = [System.Drawing.Color]::FromArgb(171, 135, 119)
    if ($Side -eq 'north') {
        Fill-Rect $Graphics $StoneColor 162 7 20 23
        Fill-Rect $Graphics $dark 164 13 16 15
        Fill-Rect $Graphics $highlight 162 8 20 2
        Fill-Rect $Graphics $highlight 162 29 20 2
    } else {
        Fill-Rect $Graphics $StoneColor 158 157 28 14
        Fill-Rect $Graphics $dark 160 160 24 8
        Fill-Rect $Graphics $highlight 158 157 28 2
        Fill-Rect $Graphics $highlight 158 168 28 2
    }
}

$rooms = @(
    @{ File='cueva_base.png'; Tint=[System.Drawing.Color]::FromArgb(130,145,104); Blend=0.0; Pattern='stone'; Seed=101; Exits=@('north','south'); Floor=[System.Drawing.Color]::FromArgb(133,139,103); Stone=[System.Drawing.Color]::FromArgb(95,67,71) },
    @{ File='cueva_musgo.png'; Tint=[System.Drawing.Color]::FromArgb(62,154,78); Blend=0.26; Pattern='moss'; Seed=202; Exits=@('north','west'); Floor=[System.Drawing.Color]::FromArgb(108,137,91); Stone=[System.Drawing.Color]::FromArgb(77,90,65) },
    @{ File='cueva_ember.png'; Tint=[System.Drawing.Color]::FromArgb(218,78,36); Blend=0.34; Pattern='ember'; Seed=303; Exits=@('south','east'); Floor=[System.Drawing.Color]::FromArgb(154,105,71); Stone=[System.Drawing.Color]::FromArgb(111,61,57) },
    @{ File='cueva_hielo.png'; Tint=[System.Drawing.Color]::FromArgb(48,139,221); Blend=0.38; Pattern='ice'; Seed=404; Exits=@('west','east'); Floor=[System.Drawing.Color]::FromArgb(112,151,164); Stone=[System.Drawing.Color]::FromArgb(84,108,135) },
    @{ File='cueva_cristal.png'; Tint=[System.Drawing.Color]::FromArgb(139,64,197); Blend=0.34; Pattern='crystal'; Seed=505; Exits=@('north','south','west','east'); Floor=[System.Drawing.Color]::FromArgb(132,119,157); Stone=[System.Drawing.Color]::FromArgb(87,67,115) },
    @{ File='cueva_ruinas.png'; Tint=[System.Drawing.Color]::FromArgb(50,139,128); Blend=0.32; Pattern='ruins'; Seed=606; Exits=@('north','west','east'); Floor=[System.Drawing.Color]::FromArgb(112,135,119); Stone=[System.Drawing.Color]::FromArgb(75,94,89) },
    @{ File='cueva_sombras.png'; Tint=[System.Drawing.Color]::FromArgb(80,57,142); Blend=0.35; Pattern='shadow'; Seed=707; Exits=@('south','west'); Floor=[System.Drawing.Color]::FromArgb(104,97,127); Stone=[System.Drawing.Color]::FromArgb(66,54,91) },
    @{ File='cueva_hongos.png'; Tint=[System.Drawing.Color]::FromArgb(94,130,79); Blend=0.30; Pattern='mushrooms'; Seed=808; Exits=@('north','south','east'); Floor=[System.Drawing.Color]::FromArgb(133,128,99); Stone=[System.Drawing.Color]::FromArgb(88,75,74) },
    @{ File='tunel_angosto.png'; Tint=[System.Drawing.Color]::FromArgb(126,93,67); Blend=0.28; Pattern='stone'; Seed=909; Exits=@('north'); Floor=[System.Drawing.Color]::FromArgb(128,112,94); Stone=[System.Drawing.Color]::FromArgb(94,68,60) }
)

foreach ($room in $rooms) {
    $image = [System.Drawing.Bitmap]::new($base)
    $amount = [double]$room.Blend
    if ($amount -gt 0.0) {
        for ($y = 0; $y -lt $image.Height; $y++) {
            for ($x = 0; $x -lt $image.Width; $x++) {
                $pixel = $image.GetPixel($x, $y)
                if (($pixel.R + $pixel.G + $pixel.B) -gt 45) {
                    $tint = $room.Tint
                    $r = [int](($pixel.R * (1 - $amount)) + ($tint.R * $amount))
                    $g = [int](($pixel.G * (1 - $amount)) + ($tint.G * $amount))
                    $b = [int](($pixel.B * (1 - $amount)) + ($tint.B * $amount))
                    $image.SetPixel($x, $y, [System.Drawing.Color]::FromArgb($pixel.A, $r, $g, $b))
                }
            }
        }
    }

    $graphics = [System.Drawing.Graphics]::FromImage($image)
    $graphics.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::None
    $graphics.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::NearestNeighbor
    $graphics.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::Half
    Draw-FloorPattern $graphics $room.Pattern ([System.Random]::new([int]$room.Seed))

    $roomSideTile = [System.Drawing.Bitmap]::new($sideTile)
    if ($amount -gt 0.0) {
        for ($y = 0; $y -lt $roomSideTile.Height; $y++) {
            for ($x = 0; $x -lt $roomSideTile.Width; $x++) {
                $pixel = $roomSideTile.GetPixel($x, $y)
                if (($pixel.R + $pixel.G + $pixel.B) -gt 45) {
                    $tint = $room.Tint
                    $r = [int](($pixel.R * (1 - $amount)) + ($tint.R * $amount))
                    $g = [int](($pixel.G * (1 - $amount)) + ($tint.G * $amount))
                    $b = [int](($pixel.B * (1 - $amount)) + ($tint.B * $amount))
                    $roomSideTile.SetPixel($x, $y, [System.Drawing.Color]::FromArgb($pixel.A, $r, $g, $b))
                }
            }
        }
    }

    if (-not ($room.Exits -contains 'north')) { Draw-SealedVerticalDoor $graphics 'north' $room.Stone }
    if (-not ($room.Exits -contains 'south')) { Draw-SealedVerticalDoor $graphics 'south' $room.Stone }
    if ($room.Exits -contains 'west') { Draw-SideExit $graphics 'west' $roomSideTile }
    if ($room.Exits -contains 'east') { Draw-SideExit $graphics 'east' $roomSideTile }

    $image.Save((Join-Path $roomsPath $room.File), [System.Drawing.Imaging.ImageFormat]::Png)
    $roomSideTile.Dispose()
    $graphics.Dispose()
    $image.Dispose()
}

$base.Dispose()
$sideTile.Dispose()
Write-Output "Generated $($rooms.Count) rooms in $roomsPath"
