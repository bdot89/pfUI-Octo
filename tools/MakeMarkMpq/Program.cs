// MakeMarkMpq <sheet.tga> <out.mpq>
//
// pfUI Octo (6 Dec 2026): the game draws the raid mark over a unit's head itself (nameplates off), from
// Interface\TargetingFrame\UI-RaidTargetingIcons.blp - pfUI's Art page can't reach it. This packs a
// 4 x 4 mark sheet (the same layout, e.g. img\marks\relics.tga) as that file in a small patch MPQ that the
// Octo Installer puts in <game>\Data. Only patch.MPQ has the stock file, so any patch-?.mpq wins.
//
// MPQ writer and DXT3 encoder: from the user's wowport tool (~\tools\wowport, MpqWriter.cs / Blp.cs),
// whose archives the 1.12 client reads; mip levels here are alpha-weighted so the edges keep their colour.
using System;
using System.Collections.Generic;
using System.IO;
using System.IO.Compression;
using System.Linq;
using System.Text;

static class Program {
    public const string Inner = "Interface\\TargetingFrame\\UI-RaidTargetingIcons.blp";
    public const string Marker = "OctoRaidMarks.txt";

    static int Main(string[] args) {
        if (args.Length != 2) { Console.Error.WriteLine("usage: MakeMarkMpq <sheet.tga> <out.mpq>"); return 2; }
        var (w, h, bgra) = ReadTga(File.ReadAllBytes(args[0]));
        if (w != h || (w & (w - 1)) != 0 || w > 512) throw new Exception($"sheet must be square, a power of two, at most 512 ({w}x{h})");
        var blp = Blp.FromBgra(w, h, bgra);
        var files = new SortedDictionary<string, byte[]>(StringComparer.OrdinalIgnoreCase) {
            [Inner] = blp,
            [Marker] = Encoding.ASCII.GetBytes("pfUI Octo raid marks over heads (" + Path.GetFileName(args[0]) + "), put here by the Octo Installer. Delete this MPQ to get the game's own marks back.\r\n"),
        };
        MpqWriter.Write(args[1], files);
        Console.WriteLine($"{w}x{h} sheet -> {Inner} ({blp.Length} bytes) in {args[1]} ({new FileInfo(args[1]).Length} bytes)");
        return 0;
    }

    // uncompressed 32-bit TGA -> top-down BGRA
    static (int, int, byte[]) ReadTga(byte[] b) {
        if (b[2] != 2 || b[16] != 32) throw new Exception("need an uncompressed 32-bit TGA");
        int w = BitConverter.ToUInt16(b, 12), h = BitConverter.ToUInt16(b, 14), at = 18 + b[0];
        bool topDown = (b[17] & 0x20) != 0;
        var o = new byte[w * h * 4];
        for (int y = 0; y < h; y++) Array.Copy(b, at + (topDown ? y : h - 1 - y) * w * 4, o, y * w * 4, w * 4);
        return (w, h, o);
    }
}

static class Blp {
    public static byte[] FromBgra(int w, int h, byte[] bgra) {
        var levels = new List<byte[]> { bgra };
        int lw = w, lh = h;
        while ((lw > 1 || lh > 1) && levels.Count < 16) {
            int nw = Math.Max(1, lw / 2), nh = Math.Max(1, lh / 2);
            var prev = levels[levels.Count - 1]; var next = new byte[nw * nh * 4];
            for (int y = 0; y < nh; y++)
                for (int x = 0; x < nw; x++) {
                    int sa = 0, sb = 0, sg = 0, sr = 0;
                    for (int dy = 0; dy < 2; dy++)
                        for (int dx = 0; dx < 2; dx++) {
                            int q = (Math.Min(y * 2 + dy, lh - 1) * lw + Math.Min(x * 2 + dx, lw - 1)) * 4, a = prev[q + 3];
                            sb += prev[q] * a; sg += prev[q + 1] * a; sr += prev[q + 2] * a; sa += a;
                        }
                    int p = (y * nw + x) * 4;
                    if (sa > 0) { next[p] = (byte)(sb / sa); next[p + 1] = (byte)(sg / sa); next[p + 2] = (byte)(sr / sa); }
                    next[p + 3] = (byte)(sa / 4);
                }
            levels.Add(next); lw = nw; lh = nh;
        }
        // BLP2, DXT3 (compression 2, 8-bit alpha, alpha type 1), mips
        var o = new MemoryStream();
        var head = new byte[1172];
        Encoding.ASCII.GetBytes("BLP2").CopyTo(head, 0);
        BitConverter.GetBytes(1).CopyTo(head, 4);
        head[8] = 2; head[9] = 8; head[10] = 1; head[11] = 1;
        BitConverter.GetBytes(w).CopyTo(head, 12); BitConverter.GetBytes(h).CopyTo(head, 16);
        o.Write(head, 0, head.Length);
        var offs = new int[16]; var sizes = new int[16];
        for (int i = 0; i < levels.Count; i++) {
            var enc = EncodeDxt3(levels[i], Math.Max(1, w >> i), Math.Max(1, h >> i));
            offs[i] = (int)o.Length; sizes[i] = enc.Length; o.Write(enc, 0, enc.Length);
        }
        var r = o.ToArray();
        for (int i = 0; i < 16; i++) { BitConverter.GetBytes(offs[i]).CopyTo(r, 20 + i * 4); BitConverter.GetBytes(sizes[i]).CopyTo(r, 84 + i * 4); }
        return r;
    }

    static ushort To565(int r, int g, int b) => (ushort)((r * 31 + 127) / 255 << 11 | (g * 63 + 127) / 255 << 5 | (b * 31 + 127) / 255);

    // DXT3 blocks: explicit 4-bit alpha; colours from each block's lowest and highest values
    static byte[] EncodeDxt3(byte[] px, int w, int h) {
        int bw = (w + 3) / 4, bh = (h + 3) / 4;
        var outp = new byte[bw * bh * 16];
        var r = new int[16]; var g = new int[16]; var b = new int[16]; var a = new int[16];
        var pal = new int[4, 3];
        for (int by = 0; by < bh; by++)
            for (int bx = 0; bx < bw; bx++) {
                int lr = 255, lg = 255, lb = 255, hr = 0, hg = 0, hb = 0;
                for (int i = 0; i < 16; i++) {
                    int x = Math.Min(bx * 4 + (i & 3), w - 1), y = Math.Min(by * 4 + (i >> 2), h - 1);
                    int q = (y * w + x) * 4;
                    b[i] = px[q]; g[i] = px[q + 1]; r[i] = px[q + 2]; a[i] = px[q + 3];
                    if (a[i] == 0) continue;   // clear pixels don't pull the block's colours
                    lr = Math.Min(lr, r[i]); lg = Math.Min(lg, g[i]); lb = Math.Min(lb, b[i]);
                    hr = Math.Max(hr, r[i]); hg = Math.Max(hg, g[i]); hb = Math.Max(hb, b[i]);
                }
                if (hr < lr) { lr = lg = lb = hr = hg = hb = 0; }
                int p = (by * bw + bx) * 16;
                for (int k = 0; k < 8; k++) outp[p + k] = (byte)(Math.Min((a[2 * k] + 8) / 17, 15) | Math.Min((a[2 * k + 1] + 8) / 17, 15) << 4);
                ushort c0 = To565(hr, hg, hb), c1 = To565(lr, lg, lb);
                SetPal(pal, 0, c0); SetPal(pal, 1, c1);
                for (int k = 0; k < 3; k++) { pal[2, k] = (2 * pal[0, k] + pal[1, k]) / 3; pal[3, k] = (pal[0, k] + 2 * pal[1, k]) / 3; }
                uint bits = 0;
                for (int i = 0; i < 16; i++) {
                    int best = 0, bestD = int.MaxValue;
                    for (int c = 0; c < 4; c++) {
                        int dr = r[i] - pal[c, 0], dg = g[i] - pal[c, 1], db = b[i] - pal[c, 2], d = dr * dr + dg * dg + db * db;
                        if (d < bestD) { bestD = d; best = c; }
                    }
                    bits |= (uint)best << (2 * i);
                }
                BitConverter.GetBytes(c0).CopyTo(outp, p + 8);
                BitConverter.GetBytes(c1).CopyTo(outp, p + 10);
                BitConverter.GetBytes(bits).CopyTo(outp, p + 12);
            }
        return outp;
    }
    static void SetPal(int[,] pal, int i, ushort c) { pal[i, 0] = (c >> 11 & 31) * 255 / 31; pal[i, 1] = (c >> 5 & 63) * 255 / 63; pal[i, 2] = (c & 31) * 255 / 31; }
}

// version 0 MPQ, zlib sectors, plus a (listfile) (wowport's MpqWriter.Write)
static class MpqWriter {
    static readonly uint[] CT = Build();
    static uint[] Build() {
        var t = new uint[0x500]; uint seed = 0x00100001;
        for (int i1 = 0; i1 < 0x100; i1++)
            for (int i2 = i1, i = 0; i < 5; i++, i2 += 0x100) {
                seed = (seed * 125 + 3) % 0x2AAAAB; uint a = (seed & 0xFFFF) << 0x10;
                seed = (seed * 125 + 3) % 0x2AAAAB; uint b = seed & 0xFFFF;
                t[i2] = a | b;
            }
        return t;
    }
    static uint Hash(string s, int type) {
        uint s1 = 0x7FED7FED, s2 = 0xEEEEEEEE;
        foreach (char c in s.ToUpperInvariant()) { uint ch = c; s1 = CT[(type << 8) + ch] ^ (s1 + s2); s2 = ch + s1 + s2 + (s2 << 5) + 3; }
        return s1;
    }
    static void Encrypt(uint[] data, uint key) {
        uint seed = 0xEEEEEEEE;
        for (int i = 0; i < data.Length; i++) {
            seed += CT[0x400 + (key & 0xFF)];
            uint plain = data[i];
            data[i] = plain ^ (key + seed);
            key = ((~key << 0x15) + 0x11111111) | (key >> 0x0B);
            seed = plain + seed + (seed << 5) + 3;
        }
    }
    public static void Write(string path, SortedDictionary<string, byte[]> files) {
        var all = new SortedDictionary<string, byte[]>(files, StringComparer.OrdinalIgnoreCase);
        all["(listfile)"] = Encoding.ASCII.GetBytes(string.Join("\r\n", files.Keys) + "\r\n");
        int hashSize = 16; while (hashSize < all.Count * 2) hashSize *= 2;
        var hash = Enumerable.Repeat(0xFFFFFFFFu, hashSize * 4).ToArray();
        var block = new uint[all.Count * 4];
        using var f = File.Create(path);
        f.Write(new byte[32]);
        int bi = 0;
        foreach (var kv in all) {
            uint pos = (uint)f.Position;
            var data = kv.Value;
            int n = (data.Length + 4095) / 4096;
            var offsets = new uint[n + 1];
            var body = new MemoryStream();
            uint at = (uint)((n + 1) * 4);
            for (int s = 0; s < n; s++) {
                int len = Math.Min(4096, data.Length - s * 4096);
                var z = new MemoryStream();
                z.WriteByte(0x02);
                using (var zs = new ZLibStream(z, CompressionLevel.Optimal, true)) zs.Write(data, s * 4096, len);
                offsets[s] = at;
                if (z.Length < len) { body.Write(z.GetBuffer(), 0, (int)z.Length); at += (uint)z.Length; }
                else { body.Write(data, s * 4096, len); at += (uint)len; }
            }
            offsets[n] = at;
            foreach (var o in offsets) f.Write(BitConverter.GetBytes(o));
            body.WriteTo(f);
            block[bi * 4] = pos; block[bi * 4 + 1] = at; block[bi * 4 + 2] = (uint)data.Length; block[bi * 4 + 3] = 0x80000200;
            uint h = Hash(kv.Key, 0) & (uint)(hashSize - 1);
            while (hash[h * 4 + 3] != 0xFFFFFFFF) h = (h + 1) & (uint)(hashSize - 1);
            hash[h * 4] = Hash(kv.Key, 1); hash[h * 4 + 1] = Hash(kv.Key, 2); hash[h * 4 + 2] = 0; hash[h * 4 + 3] = (uint)bi;
            bi++;
        }
        uint hashPos = (uint)f.Position;
        Encrypt(hash, Hash("(hash table)", 3));
        foreach (var v in hash) f.Write(BitConverter.GetBytes(v));
        uint blockPos = (uint)f.Position;
        Encrypt(block, Hash("(block table)", 3));
        foreach (var v in block) f.Write(BitConverter.GetBytes(v));
        uint size = (uint)f.Length;
        f.Position = 0;
        var h0 = new MemoryStream();
        h0.Write(Encoding.ASCII.GetBytes("MPQ\x1A"));
        foreach (var v in new uint[] { 32, size }) h0.Write(BitConverter.GetBytes(v));
        h0.Write(BitConverter.GetBytes((ushort)0)); h0.Write(BitConverter.GetBytes((ushort)3));
        foreach (var v in new uint[] { hashPos, blockPos, (uint)hashSize, (uint)all.Count }) h0.Write(BitConverter.GetBytes(v));
        f.Write(h0.ToArray());
    }
}
