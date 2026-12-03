param(
    [Parameter(Mandatory=$true)][string]$InputPath,
    [Parameter(Mandatory=$true)][string]$OutputPath
)
Add-Type -AssemblyName System.Drawing
$cs = @"
using System;
using System.Collections.Generic;
using System.Drawing;
using System.Drawing.Imaging;
using System.Runtime.InteropServices;

public class LogoBgRemover {
    public static void Process(string srcPath, string dstPath) {
        using (Bitmap srcOrig = new Bitmap(srcPath))
        using (Bitmap bmp = new Bitmap(srcOrig.Width, srcOrig.Height, PixelFormat.Format32bppArgb)) {
            using (Graphics g = Graphics.FromImage(bmp)) {
                g.DrawImage(srcOrig, 0, 0, srcOrig.Width, srcOrig.Height);
            }
            int w = bmp.Width, h = bmp.Height;
            BitmapData data = bmp.LockBits(new Rectangle(0, 0, w, h), ImageLockMode.ReadWrite, PixelFormat.Format32bppArgb);
            byte[] px = new byte[w * h * 4];
            Marshal.Copy(data.Scan0, px, 0, px.Length);

            bool[] visited = new bool[w * h];
            bool[] isBg = new bool[w * h];
            Queue<int> q = new Queue<int>();

            Func<int, bool> isNearWhite = idx => {
                int o = idx * 4;
                int b = px[o], g = px[o+1], r = px[o+2];
                return r >= 235 && g >= 235 && b >= 235 && Math.Max(r, Math.Max(g, b)) - Math.Min(r, Math.Min(g, b)) <= 22;
            };

            for (int x = 0; x < w; x++) {
                int i1 = x, i2 = (h - 1) * w + x;
                if (isNearWhite(i1)) { visited[i1] = true; q.Enqueue(i1); }
                if (isNearWhite(i2)) { visited[i2] = true; q.Enqueue(i2); }
            }
            for (int y = 0; y < h; y++) {
                int i1 = y * w, i2 = y * w + (w - 1);
                if (!visited[i1] && isNearWhite(i1)) { visited[i1] = true; q.Enqueue(i1); }
                if (!visited[i2] && isNearWhite(i2)) { visited[i2] = true; q.Enqueue(i2); }
            }

            while (q.Count > 0) {
                int cur = q.Dequeue();
                isBg[cur] = true;
                int cx = cur % w, cy = cur / w;
                if (cx > 0) { int n = cur - 1; if (!visited[n] && isNearWhite(n)) { visited[n] = true; q.Enqueue(n); } }
                if (cx < w - 1) { int n = cur + 1; if (!visited[n] && isNearWhite(n)) { visited[n] = true; q.Enqueue(n); } }
                if (cy > 0) { int n = cur - w; if (!visited[n] && isNearWhite(n)) { visited[n] = true; q.Enqueue(n); } }
                if (cy < h - 1) { int n = cur + w; if (!visited[n] && isNearWhite(n)) { visited[n] = true; q.Enqueue(n); } }
            }

            for (int y = 0; y < h; y++) {
                for (int x = 0; x < w; x++) {
                    int idx = y * w + x;
                    int o = idx * 4;
                    if (isBg[idx]) {
                        px[o+3] = 0;
                    } else {
                        int bgN = 0;
                        if (x > 0 && isBg[idx - 1]) bgN++;
                        if (x < w - 1 && isBg[idx + 1]) bgN++;
                        if (y > 0 && isBg[idx - w]) bgN++;
                        if (y < h - 1 && isBg[idx + w]) bgN++;
                        if (bgN > 0) {
                            int b = px[o], g = px[o+1], r = px[o+2];
                            int lum = (r + g + b) / 3;
                            if (lum > 205) px[o+3] = (byte)Math.Max(0, Math.Min(255, (255 - lum) * 5));
                        }
                    }
                }
            }
            Marshal.Copy(px, 0, data.Scan0, px.Length);
            bmp.UnlockBits(data);
            bmp.Save(dstPath, ImageFormat.Png);
        }
    }
}
"@
Add-Type -TypeDefinition $cs -ReferencedAssemblies System.Drawing
[LogoBgRemover]::Process($InputPath, $OutputPath)
Write-Output "Saved transparent PNG: $OutputPath"
