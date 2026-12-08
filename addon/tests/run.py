"""Headless Lua 5.1 checks. No WoW or Questie files are modified."""
from pathlib import Path
import sys
import struct

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / ".testdeps"))
from lupa.lua51 import LuaRuntime

# Inspect actual TrueType character maps, not only mocked SetFont calls.
font = (ROOT / 'ForeverCompletionist/Fonts/FacultyGlyphic-Regular.ttf').read_bytes()
def u16(offset): return struct.unpack_from('>H', font, offset)[0]
def u32(offset): return struct.unpack_from('>I', font, offset)[0]
assert font[:4] == b'\x00\x01\x00\x00', 'Expected a static TrueType font'
tables = {font[12+i*16:16+i*16]: u32(20+i*16) for i in range(u16(4))}
cmap = tables[b'cmap']
subtables = []
for i in range(u16(cmap+2)):
    record = cmap+4+i*8
    platform, encoding = u16(record), u16(record+2)
    offset = cmap+u32(record+4)
    if (platform == 0 or (platform == 3 and encoding == 1)) and u16(offset) == 4:
        subtables.append(offset)
assert subtables, 'No Unicode BMP character map'
def glyph(codepoint, offset):
    n = u16(offset+6)//2
    end = offset+14
    start, delta, ranges = end+2*n+2, end+4*n+2, end+6*n+2
    for i in range(n):
        if u16(start+2*i) <= codepoint <= u16(end+2*i):
            distance = u16(ranges+2*i)
            if not distance: return (codepoint+u16(delta+2*i)) & 0xffff
            value = u16(ranges+2*i+distance+2*(codepoint-u16(start+2*i)))
            return (value+u16(delta+2*i)) & 0xffff if value else 0
    return 0
required = set('ąćęłńóśźżĄĆĘŁŃÓŚŹŻ')
for source in (ROOT / 'ForeverCompletionist').glob('*.lua'):
    content = source.read_text(encoding='utf-8')
    assert '\ufffd' not in content, f'Invalid replacement character in {source.name}'
    required.update(c for c in content if ord(c) > 127)
missing = [c for c in sorted(required) if not any(glyph(ord(c), sub) for sub in subtables)]
assert not missing, f'Missing font glyphs: {missing}'
print(f'OK font contains all {len(required)} required non-ASCII characters; source files are UTF-8')

lua = LuaRuntime(unpack_returned_tuples=True)
lua.globals().ADDON_PATH = (ROOT / "ForeverCompletionist").as_posix() + "/"
lua.globals().READ_TEST_SOURCE = lambda filename: Path(filename).read_text(encoding="utf-8")
# Lua 5.1's C fopen on Windows does not accept this workspace's Unicode dash.
lua.execute('loadfile = function(filename) return loadstring(READ_TEST_SOURCE(filename), "@" .. filename) end')
lua.execute((ROOT / "tests" / "test.lua").read_text(encoding="utf-8"))
