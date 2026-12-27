extends RefCounted
## Storage v1. The decoded bytes are still the signed canonical JSON envelope.
## All lengths are little endian. Limit output independently of file size.
const MAGIC := "EODZ"
const VERSION := 1
const ZSTD := 1
const HEADER := 80
const MAX_DECODED := 16 * 1024 * 1024

static func digest(bytes: PackedByteArray) -> PackedByteArray:
	var hash := HashingContext.new()
	hash.start(HashingContext.HASH_SHA256)
	hash.update(bytes)
	return hash.finish()

static func pack(raw: PackedByteArray) -> PackedByteArray:
	if raw.is_empty() or raw.size()>MAX_DECODED: return PackedByteArray()
	var payload := raw.compress(FileAccess.COMPRESSION_ZSTD)
	if payload.is_empty(): return PackedByteArray()
	var result := MAGIC.to_ascii_buffer()
	result.resize(16)
	result.encode_u16(4,VERSION)
	result.encode_u16(6,ZSTD)
	result.encode_u32(8,raw.size())
	result.encode_u32(12,payload.size())
	result.append_array(digest(raw))
	result.append_array(digest(payload))
	result.append_array(payload)
	return result

# Accept exactly one sized, dictionary-free frame from the pinned encoder.
# Check frame size and block boundaries before decoding. A decoder alone may
# accept concatenation or ignore garbage following a valid frame.
static func _single_frame(b: PackedByteArray, size: int) -> bool:
	if b.size()<9 or b.decode_u32(0)!=0xfd2fb528: return false
	var flags := b[4]
	if flags not in [0x20,0x60,0xa0,0x80]: return false
	var pos := 5
	if flags==0x80:
		if b[pos]>0x70: return false # window <= 16 MiB
		pos+=1
	var width := 1 << (flags >> 6)
	if pos+width>b.size(): return false
	var declared := b[pos] if width==1 else b.decode_u16(pos)+256 if width==2 else b.decode_u32(pos)
	if declared!=size: return false
	pos+=width
	while pos+3<=b.size():
		var block := b.decode_u16(pos) | (b[pos+2]<<16)
		var kind := (block>>1)&3
		var length := block>>3
		if kind==3 or length>131072: return false
		pos+=3+(1 if kind==1 else length)
		if block&1: return pos==b.size()
	return false

static func unpack(bytes: PackedByteArray) -> PackedByteArray:
	var invalid := PackedByteArray()
	if bytes.size()<HEADER or bytes.slice(0,4)!=MAGIC.to_ascii_buffer(): return invalid
	if bytes.decode_u16(4)!=VERSION or bytes.decode_u16(6)!=ZSTD: return invalid
	var size := bytes.decode_u32(8)
	if size<=0 or size>MAX_DECODED or bytes.decode_u32(12)!=bytes.size()-HEADER: return invalid
	var payload := bytes.slice(HEADER)
	if not _single_frame(payload,size) or digest(payload)!=bytes.slice(48,80): return invalid
	var raw := payload.decompress(size,FileAccess.COMPRESSION_ZSTD)
	if raw.size()!=size or digest(raw)!=bytes.slice(16,48): return invalid
	return raw
