class_name BlendFile extends RefCounted

var err: = ""
var f: FileAccess
var path: = ""
var mode: = 0
var mem: = PackedByteArray()
var fpos: = PackedInt64Array(); var fcs: = PackedInt64Array(); var fds: = PackedInt64Array(); var fstart: = PackedInt64Array()
var total: = 0
var cache: = {}; var corder: = []
var psz: = 8; var version: = 0; var bh_new: = false; var hdr: = 12
var bidx: = {}; var bpos: = PackedInt64Array(); var blen: = PackedInt64Array(); var bsd: = PackedInt32Array(); var bnr: = PackedInt64Array(); var bcode: = PackedStringArray(); var bold: = PackedInt64Array()
var bown: = PackedInt32Array(); var bdup: = {}
var structs: = []; var sname: = {}; var tlen: = {}

class Rec:
	var bl; var st: Dictionary; var buf: PackedByteArray; var o: = 0; var own: = -1
	func has(n: String) -> bool: return st.f.has(n)
	func i(n: String, d: = 0) -> int:
		if not st.f.has(n): return d
		var q: Array = st.f[n]; var a: int = o + q[0]
		if q[2]: return bl.gp(buf, a)
		match q[1]:
			"int": return buf.decode_s32(a)
			"short": return buf.decode_s16(a)
			"ushort": return buf.decode_u16(a)
			"char", "uchar": return buf.decode_u8(a)
			"int8_t": return buf.decode_s8(a)
			"float": return int(buf.decode_float(a))
			"int64_t", "uint64_t": return buf.decode_s64(a)
		return buf.decode_s32(a)
	func v(n: String, cnt: int, d: Array = []) -> Array:
		if not st.f.has(n): return d
		var a: int = o + st.f[n][0]; var r: = []
		for k in cnt: r.append(buf.decode_float(a + k * 4))
		return r
	func s(n: String) -> String:
		if not st.f.has(n): return ""
		var q: Array = st.f[n]
		return BlendFile.cstr(buf, o + q[0], q[3])
	func sub(n: String) -> Rec:
		if not st.f.has(n): return null
		var r: = Rec.new();r.bl = bl;r.own = own;r.buf = buf;r.o = o + st.f[n][0];r.st = bl.sname.get(st.f[n][1], {"f": {}, "size": 0});return r

static func cstr(b: PackedByteArray, a: int, mx: int) -> String:
	var e: = b.find(0, a)
	if e < 0 or e > a + mx: e = a + mx
	return b.slice(a, e).get_string_from_utf8()
func gp(b: PackedByteArray, a: int) -> int: return b.decode_s64(a) if psz == 8 else b.decode_u32(a)

func dup() -> BlendFile:
	var q: = BlendFile.new()
	for k in ["path", "mode", "mem", "fpos", "fcs", "fds", "fstart", "total", "psz", "version", "bh_new", "hdr", "bidx", "bpos", "blen", "bsd", "bnr", "bcode", "bold", "bown", "bdup", "structs", "sname", "tlen"]: q.set(k, get(k))
	if mode != 2: q.f = FileAccess.open(path, FileAccess.READ)
	return q
func open(p: String) -> bool:
	path = p;f = FileAccess.open(p, FileAccess.READ)
	if f == null: err = "Не удалось открыть файл";return false
	total = f.get_length(); var h: = f.get_buffer(12)
	if h.size() < 12: err = "Файл пустой или повреждён";return false
	if h[0] == 40 and h[1] == 181 and h[2] == 47 and h[3] == 253:
		mode = 1
		if not _seek_table(): return false
	elif h[0] == 31 and h[1] == 139:
		mode = 2
		if total > 300000000: err = "Сжатый файл слишком большой. Пересохраните его в Blender 3.0 или новее";return false
		f.seek(0);mem = f.get_buffer(total).decompress_dynamic(-1, FileAccess.COMPRESSION_GZIP);total = mem.size();f = null
		if total < 12: err = "Не удалось распаковать файл";return false
	elif h.slice(0, 7).get_string_from_ascii() != "BLENDER": err = "Это не файл Blender. Нужен файл .blend";return false
	return _blocks()
func _seek_table() -> bool:
	f.seek(total - 9); var e: = f.get_buffer(9)
	if e.size() < 9 or e.decode_u32(5) != 2408770225: err = "Файл сжат необычным способом или скачан не полностью. Пересохраните его в Blender";return false
	var n: = e.decode_u32(0); var es: = 12 if e[4] & 128 else 8
	if n < 1 or 9 + n * es > total: err = "Файл повреждён";return false
	f.seek(total - 9 - n * es); var t: = f.get_buffer(n * es); var a: = 0; var b: = 0
	for i in n:
		var c: = t.decode_u32(i * es); var d: = t.decode_u32(i * es + 4)
		fpos.append(a);fcs.append(c);fds.append(d);fstart.append(b);a += c;b += d
	total = b
	return true
func _frame(i: int) -> PackedByteArray:
	if cache.has(i): return cache[i]
	f.seek(fpos[i]); var d: = f.get_buffer(fcs[i]).decompress(fds[i], FileAccess.COMPRESSION_ZSTD)
	if d.size() != fds[i]: err = "Файл повреждён";d.resize(fds[i])
	cache[i] = d;corder.append(i)
	if corder.size() > 3: cache.erase(corder.pop_front())
	return d
func rd(p: int, n: int) -> PackedByteArray:
	if n <= 0 or p < 0 or p + n > total: return PackedByteArray()
	if mode == 0: f.seek(p);return f.get_buffer(n)
	if mode == 2: return mem.slice(p, p + n)
	var i: = fstart.bsearch(p, false) - 1; var o: = p - fstart[i]
	if o + n <= fds[i]: return _frame(i).slice(o, o + n)
	var r: = PackedByteArray()
	while n > 0:
		var fr: = _frame(i); var k: = mini(n, fr.size() - o)
		r.append_array(fr if o == 0 and k == fr.size() else fr.slice(o, o + k));n -= k;o = 0;i += 1
	return r
func _blocks() -> bool:
	var h: = rd(0, 17)
	if h.slice(0, 7).get_string_from_ascii() != "BLENDER": err = "Это не файл Blender. Нужен файл .blend";return false
	if h[7] >= 48 and h[7] <= 57:
		hdr = h.slice(7, 9).get_string_from_ascii().to_int();bh_new = true;psz = 8
		if h[12] == 86: err = "Такой вид файла не поддерживается";return false
		version = h.slice(13, 17).get_string_from_ascii().to_int()
	else:
		psz = 8 if h[7] == 45 else 4
		if h[8] == 86: err = "Такой вид файла не поддерживается";return false
		version = h.slice(9, 12).get_string_from_ascii().to_int()
	var p: = hdr; var hs: = 32 if bh_new else (24 if psz == 8 else 20); var dna: = PackedByteArray()
	var id: = -1
	while p + hs <= total:
		var b: = rd(p, hs); var code: = cstr(b, 0, 4); var ln: = 0; var old: = 0; var sd: = 0; var nr: = 0
		if b.size() < hs: break
		if code == "ENDB": break
		if bh_new: sd = b.decode_s32(4);old = b.decode_s64(8);ln = b.decode_s64(16);nr = b.decode_s64(24)
		else: ln = b.decode_s32(4);old = gp(b, 8);sd = b.decode_s32(8 + psz);nr = b.decode_s32(12 + psz)
		p += hs
		if ln < 0 or p + ln > total: err = "Файл повреждён или скачан не полностью";return false
		if code == "DNA1": dna = rd(p, ln)
		else:
			var ix: = bpos.size()
			if code != "DATA": id = ix
			bown.append(id)
			if bidx.has(old):
				if not bdup.has(old): bdup[old] = [bidx[old]]
				bdup[old].append(ix)
			else: bidx[old] = ix
			bpos.append(p);blen.append(ln);bsd.append(sd);bnr.append(nr);bcode.append(code);bold.append(old)
		p += ln
	if dna.is_empty(): err = "Файл повреждён или скачан не полностью";return false
	_dna(dna);return true
func _dna(d: PackedByteArray) -> void :
	var o: = 8; var n: = d.decode_s32(o);o += 4; var names: = []; var types: = []
	for i in n: var e: = d.find(0, o);names.append(d.slice(o, e).get_string_from_ascii());o = e + 1
	o = ((o + 3) & ~ 3) + 4;n = d.decode_s32(o);o += 4
	for i in n: var e: = d.find(0, o);types.append(d.slice(o, e).get_string_from_ascii());o = e + 1
	o = ((o + 3) & ~ 3) + 4
	for i in n: tlen[types[i]] = d.decode_u16(o + i * 2)
	o += n * 2;o = ((o + 3) & ~ 3) + 4;n = d.decode_s32(o);o += 4
	for i in n:
		var t: String = types[d.decode_u16(o)]; var nf: = d.decode_u16(o + 2);o += 4; var F: = {}; var a: = 0
		for k in nf:
			var ft: String = types[d.decode_u16(o)]; var fnm: String = names[d.decode_u16(o + 2)];o += 4
			var ptr: = fnm.begins_with("*") or fnm.begins_with("(*"); var cnt: = 1; var q: = fnm.find("[")
			if q >= 0:
				for z in fnm.substr(q + 1).trim_suffix("]").split("]["): cnt *= z.to_int()
			var sz: int = (psz if ptr else tlen[ft]) * cnt; var nm: = fnm.get_slice("[", 0).replace("*", "").replace("(", "").replace(")", "")
			F[nm] = [a, ft, ptr, cnt];a += sz
		var st: = {"name": t, "size": tlen[t], "f": F};structs.append(st);sname[t] = st

func has_ptr(p: int) -> bool: return p != 0 and bidx.has(p)
func _find(p: int, own: int) -> int:
	if p == 0 or not bidx.has(p): return -1
	if not bdup.has(p): return bidx[p]
	var c: Array = bdup[p]
	if own >= 0: for i in c: if bown[i] == own: return i
	for i in c: if bcode[i] != "DATA": return i
	return c[0]
func data(p: int, own: = -1) -> PackedByteArray:
	var i: = _find(p, own);return rd(bpos[i], blen[i]) if i >= 0 else PackedByteArray()
func rec(p: int, t: = "", own: = -1) -> Rec:
	var i: = _find(p, own); if i < 0: return null
	var r: = Rec.new();r.bl = self;r.own = bown[i];r.st = sname.get(t, {}) if t != "" else structs[bsd[i]]
	if r.st.is_empty() or blen[i] < r.st.size: return null
	r.buf = rd(bpos[i], blen[i]);return r
func recs(p: int, t: String, n: int, own: = -1) -> Array:
	var r0: = rec(p, t, own); var o: = []
	if r0 == null: return o
	for i in mini(n, r0.buf.size() / r0.st.size):
		var r: = Rec.new();r.bl = self;r.own = r0.own;r.st = r0.st;r.buf = r0.buf;r.o = i * r0.st.size;o.append(r)
	return o
func list(r: Rec, n: String, t: = "") -> Array:
	var o: = []
	if r == null or not r.has(n): return o
	var p: = gp(r.buf, r.o + r.st.f[n][0]); var g: = 0
	while p != 0 and g < 200000:
		var q: = rec(p, t, r.own)
		if q == null: break
		o.append([p, q]);p = q.i("next");g += 1
	return o
func ptrs(p: int, n: int, own: = -1) -> PackedInt64Array:
	var b: = data(p, own); var o: = PackedInt64Array()
	for i in mini(n, b.size() / psz): o.append(gp(b, i * psz))
	return o
func of(code: String) -> PackedInt64Array:
	var o: = PackedInt64Array()
	for i in bcode.size(): if bcode[i] == code: o.append(bold[i])
	return o
