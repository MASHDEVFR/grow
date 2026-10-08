"""Remplace le texte (Source) de quelques scripts dans un fichier .rbxl binaire, sans toucher au reste.

Pourquoi : réécrire toute la place avec Lune change le format de certaines propriétés
(ex. Animation.AnimationId devient AnimationContent) et risque de casser des animations.
Ici, seuls les blocs PROP « Source » des classes de scripts sont reconstruits ; tous les autres
blocs du fichier sont recopiés octet pour octet.

Usage : python patch_sources.py entree.rbxl sortie.rbxl src/manifest.json src  fichier1 [fichier2 ...]
(fichierN = chemins relatifs à src/, tels que listés dans manifest.json)
Dépendances : lz4, zstandard.
"""
import json
import struct
import sys

import lz4.block
import zstandard

SCRIPT_CLASSES = {"Script", "LocalScript", "ModuleScript"}


def read_chunks(data):
    assert data[:8] == b"<roblox!", "pas un fichier .rbxl binaire"
    header, pos, chunks = data[:32], 32, []
    while pos < len(data):
        name = data[pos:pos + 4]
        clen, ulen, reserved = struct.unpack_from("<III", data, pos + 4)
        size = clen or ulen
        raw = data[pos:pos + 16 + size]
        body = data[pos + 16:pos + 16 + size]
        if clen:
            if body[:4] == b"\x28\xb5\x2f\xfd":
                body = zstandard.ZstdDecompressor().decompress(body, max_output_size=ulen)
            else:
                body = lz4.block.decompress(body, uncompressed_size=ulen)
        chunks.append({"name": name, "raw": raw, "body": body})
        pos += 16 + size
        if name == b"END\x00":
            break
    return header, chunks, data[pos:]


def rstr(b, p):
    n = struct.unpack_from("<I", b, p)[0]
    return b[p + 4:p + 4 + n], p + 4 + n


def wstr(s):
    return struct.pack("<I", len(s)) + s


def read_refs(b, p, count):
    """Tableau de référents : int32 entrelacés, big-endian, zigzag, puis cumulés."""
    raw = b[p:p + 4 * count]
    vals, acc = [], 0
    for i in range(count):
        u = (raw[i] << 24) | (raw[count + i] << 16) | (raw[2 * count + i] << 8) | raw[3 * count + i]
        v = (u >> 1) ^ -(u & 1)
        acc += v
        vals.append(acc)
    return vals, p + 4 * count


def main():
    src_in, src_out, manifest_path, src_dir = sys.argv[1:5]
    wanted_files = set(sys.argv[5:])
    manifest = json.load(open(manifest_path, encoding="utf-8"))
    by_file = {e["fichier"]: e for e in manifest}
    targets = {}
    for f in wanted_files:
        entry = by_file[f]  # KeyError = fichier inconnu du manifeste
        targets[entry["instance"]] = open(f"{src_dir}/{f}", "rb").read()

    data = open(src_in, "rb").read()
    header, chunks, trailer = read_chunks(data)

    classes, refs_of_class, names, parent = {}, {}, {}, {}
    for c in chunks:
        b = c["body"]
        if c["name"] == b"INST":
            cid = struct.unpack_from("<I", b, 0)[0]
            cname, p = rstr(b, 4)
            count = struct.unpack_from("<I", b, p + 1)[0]
            refs, _ = read_refs(b, p + 5, count)
            classes[cid] = cname.decode()
            refs_of_class[cid] = refs
        elif c["name"] == b"PROP":
            cid = struct.unpack_from("<I", b, 0)[0]
            pname, p = rstr(b, 4)
            if pname == b"Name":
                assert b[p] == 0x01
                q = p + 1
                for ref in refs_of_class[cid]:
                    v, q = rstr(b, q)
                    names[ref] = v.decode("utf-8")
        elif c["name"] == b"PRNT":
            count = struct.unpack_from("<I", b, 1)[0]
            children, p = read_refs(b, 5, count)
            parents, _ = read_refs(b, p, count)
            parent.update(zip(children, parents))

    def full_name(ref):
        parts = []
        while ref != -1 and ref is not None:
            parts.append(names[ref])
            ref = parent.get(ref, -1)
        return ".".join(reversed(parts))

    done = set()
    out_chunks = []
    for c in chunks:
        b = c["body"]
        if c["name"] == b"PROP":
            cid = struct.unpack_from("<I", b, 0)[0]
            pname, p = rstr(b, 4)
            if pname == b"Source" and classes[cid] in SCRIPT_CLASSES:
                assert b[p] == 0x01, "Source devrait être une chaîne"
                q, values = p + 1, []
                for _ in refs_of_class[cid]:
                    v, q = rstr(b, q)
                    values.append(v)
                assert q == len(b), "fin de bloc inattendue"
                changed = False
                for i, ref in enumerate(refs_of_class[cid]):
                    fn = full_name(ref)
                    if fn in targets:
                        assert fn not in done, f"nom en double : {fn}"
                        values[i] = targets[fn]
                        done.add(fn)
                        changed = True
                if changed:
                    body = b[:p + 1] + b"".join(wstr(v) for v in values)
                    comp = lz4.block.compress(body, store_size=False)
                    c = {"raw": c["name"] + struct.pack("<III", len(comp), len(body), 0) + comp}
        out_chunks.append(c["raw"])

    missing = set(targets) - done
    assert not missing, f"scripts introuvables dans la place : {missing}"
    open(src_out, "wb").write(header + b"".join(out_chunks) + trailer)
    print(f"{len(done)} script(s) remplacé(s) : " + ", ".join(sorted(done)))


if __name__ == "__main__":
    main()
