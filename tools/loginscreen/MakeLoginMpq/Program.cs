// MakeLoginMpq <glue dir> <out.mpq>: packs AccountLogin.lua + AccountLogin.xml as Interface\GlueXML\* in a small patch MPQ.
// MPQ writer copied from pfUI\tools\MakeMarkMpq (wowport's MpqWriter), which the 1.12 client reads.
using System;
using System.Collections.Generic;
using System.IO;
using System.IO.Compression;
using System.Linq;
using System.Text;

static class Program {
    static int Main(string[] args) {
        if (args.Length != 2) { Console.Error.WriteLine("usage: MakeLoginMpq <glue dir> <out.mpq>"); return 2; }
        var files = new SortedDictionary<string, byte[]>(StringComparer.OrdinalIgnoreCase);
        foreach (var n in new[] { "AccountLogin.lua", "AccountLogin.xml" })
            files["Interface\\GlueXML\\" + n] = File.ReadAllBytes(Path.Combine(args[0], n));
        files["OctoAccounts.txt"] = Encoding.ASCII.GetBytes("OctoAccounts login screen. Delete Data\\patch-l.mpq to get the old account list back.\r\n");
        MpqWriter.Write(args[1], files);
        Console.WriteLine(args[1] + " " + new FileInfo(args[1]).Length + " bytes");
        return 0;
    }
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