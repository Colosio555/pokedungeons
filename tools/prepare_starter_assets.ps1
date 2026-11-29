Add-Type -AssemblyName System.Drawing

$processorSource = @'
using System;
using System.Collections.Generic;
using System.Drawing;
using System.Drawing.Imaging;
using System.Runtime.InteropServices;

public static class StarterAssetProcessor
{
    private static int Offset(BitmapData data, int x, int y) => y * data.Stride + x * 4;

    private static bool IsBackground(byte[] pixels, int offset, string mode)
    {
        int blue = pixels[offset];
        int green = pixels[offset + 1];
        int red = pixels[offset + 2];
        if (mode == "mint")
            return Math.Abs(red - 199) <= 28 && Math.Abs(green - 225) <= 28 && Math.Abs(blue - 209) <= 28;
        if (mode == "white")
            return red >= 242 && green >= 242 && blue >= 242;
        return red <= 31 && green <= 20 && blue <= 14;
    }

    public static void RemoveBackground(string inputPath, string outputPath, string mode)
    {
        using (Bitmap source = new Bitmap(inputPath))
        using (Bitmap image = new Bitmap(source.Width, source.Height, PixelFormat.Format32bppArgb))
        {
            using (Graphics graphics = Graphics.FromImage(image))
                graphics.DrawImageUnscaled(source, 0, 0);

            Rectangle rectangle = new Rectangle(0, 0, image.Width, image.Height);
            BitmapData data = image.LockBits(rectangle, ImageLockMode.ReadWrite, PixelFormat.Format32bppArgb);
            int length = Math.Abs(data.Stride) * image.Height;
            byte[] pixels = new byte[length];
            Marshal.Copy(data.Scan0, pixels, 0, length);
            bool[] visited = new bool[image.Width * image.Height];
            int[] stack = new int[image.Width * image.Height];
            int stackCount = 0;

            Action<int, int> push = (x, y) =>
            {
                int index = y * image.Width + x;
                if (visited[index]) return;
                int offset = Offset(data, x, y);
                if (!IsBackground(pixels, offset, mode)) return;
                visited[index] = true;
                stack[stackCount++] = index;
            };

            for (int x = 0; x < image.Width; x++)
            {
                push(x, 0);
                push(x, image.Height - 1);
            }
            for (int y = 0; y < image.Height; y++)
            {
                push(0, y);
                push(image.Width - 1, y);
            }

            while (stackCount > 0)
            {
                int index = stack[--stackCount];
                int x = index % image.Width;
                int y = index / image.Width;
                pixels[Offset(data, x, y) + 3] = 0;
                if (x > 0) push(x - 1, y);
                if (x + 1 < image.Width) push(x + 1, y);
                if (y > 0) push(x, y - 1);
                if (y + 1 < image.Height) push(x, y + 1);
            }

            Marshal.Copy(pixels, 0, data.Scan0, length);
            image.UnlockBits(data);
            image.Save(outputPath, ImageFormat.Png);
        }
    }

    public static void PrintComponents(string imagePath, int minimumPixels)
    {
        using (Bitmap image = new Bitmap(imagePath))
        {
            Rectangle rectangle = new Rectangle(0, 0, image.Width, image.Height);
            BitmapData data = image.LockBits(rectangle, ImageLockMode.ReadOnly, PixelFormat.Format32bppArgb);
            int total = image.Width * image.Height;
            bool[] visited = new bool[total];
            int[] queue = new int[total];
            for (int start = 0; start < total; start++)
            {
                int startX = start % image.Width;
                int startY = start / image.Width;
                if (visited[start] || Marshal.ReadByte(data.Scan0, Offset(data, startX, startY) + 3) == 0)
                    continue;
                int head = 0, tail = 0, minX = startX, maxX = startX, minY = startY, maxY = startY, count = 0;
                queue[tail++] = start;
                visited[start] = true;
                while (head < tail)
                {
                    int index = queue[head++];
                    int x = index % image.Width;
                    int y = index / image.Width;
                    count++;
                    minX = Math.Min(minX, x); maxX = Math.Max(maxX, x);
                    minY = Math.Min(minY, y); maxY = Math.Max(maxY, y);
                    for (int dy = -1; dy <= 1; dy++)
                    for (int dx = -1; dx <= 1; dx++)
                    {
                        int nx = x + dx, ny = y + dy;
                        if (nx < 0 || ny < 0 || nx >= image.Width || ny >= image.Height) continue;
                        int neighbor = ny * image.Width + nx;
                        if (visited[neighbor] || Marshal.ReadByte(data.Scan0, Offset(data, nx, ny) + 3) == 0) continue;
                        visited[neighbor] = true;
                        queue[tail++] = neighbor;
                    }
                }
                if (count >= minimumPixels)
                    Console.WriteLine("{0},{1},{2},{3}  pixels={4}", minX, minY, maxX - minX + 1, maxY - minY + 1, count);
            }
            image.UnlockBits(data);
        }
    }
}
'@

$processorReferences = [System.Collections.Generic.List[string]]::new()
$processorReferences.Add([System.Drawing.Bitmap].Assembly.Location)
foreach ($dependency in [System.Drawing.Bitmap].Assembly.GetReferencedAssemblies()) {
    try {
        $loadedAssembly = [System.Reflection.Assembly]::Load($dependency.FullName)
        if ($loadedAssembly.Location) {
            $processorReferences.Add($loadedAssembly.Location)
        }
    } catch {
    }
}
$processorReferences.Add([System.Console].Assembly.Location)
$processorReferences.Add([System.Object].Assembly.Location)
$processorReferences = $processorReferences | Select-Object -Unique
Add-Type -TypeDefinition $processorSource -ReferencedAssemblies $processorReferences

$assetJobs = @(
    @{ Source = 'assets/starters/charmander_sheet_source.png'; Output = 'assets/starters/charmander_sheet.png'; Mode = 'mint' },
    @{ Source = 'assets/starters/squirtle_sheet_source.png'; Output = 'assets/starters/squirtle_sheet.png'; Mode = 'mint' },
    @{ Source = 'assets/starters/bulbasaur_sheet_source.png'; Output = 'assets/starters/bulbasaur_sheet.png'; Mode = 'mint' },
    @{ Source = 'assets/starters/fire_attack_source.png'; Output = 'assets/starters/fire_attack.png'; Mode = 'white' },
    @{ Source = 'assets/starters/water_attack_source.png'; Output = 'assets/starters/water_attack.png'; Mode = 'white' },
    @{ Source = 'assets/starters/bulbasaur_bomb_source.png'; Output = 'assets/starters/bulbasaur_bomb.png'; Mode = 'dark' }
)

foreach ($job in $assetJobs) {
    [StarterAssetProcessor]::RemoveBackground((Join-Path $PSScriptRoot "../$($job.Source)"), (Join-Path $PSScriptRoot "../$($job.Output)"), $job.Mode)
}

foreach ($sheet in @('charmander_sheet', 'squirtle_sheet', 'bulbasaur_sheet')) {
    Write-Output "Components in $sheet (x,y,width,height):"
    [StarterAssetProcessor]::PrintComponents((Join-Path $PSScriptRoot "../assets/starters/$sheet.png"), 180)
}

foreach ($effect in @('fire_attack', 'water_attack', 'bulbasaur_bomb')) {
    Write-Output "Components in $effect (x,y,width,height):"
    [StarterAssetProcessor]::PrintComponents((Join-Path $PSScriptRoot "../assets/starters/$effect.png"), 1200)
}
