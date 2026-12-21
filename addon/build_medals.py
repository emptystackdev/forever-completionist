"""Draw the soft glint used by the achievement banner. Uses only the standard library."""

from math import exp, hypot
from pathlib import Path
from struct import pack


def build():
    width, height = 128, 64
    pixels = bytearray()
    for y in range(height):
        for x in range(width):
            dx = abs((x + .5) / width - .5) * 156
            dy = abs((y + .5) / height - .5) * 94
            r = hypot(dx, dy)
            light = .55 * exp(-r * .1) + exp(-r * .045 - min(dx, dy) * .55)
            light += .38 * exp(-abs(dx - dy) - r * .12)
            edge = min(1, (78 - dx) / 12, (47 - dy) / 12)
            alpha = min(255, round(255 * light * edge))
            pixels.extend((max(44, 241 - int(16*r)), max(160, 255 - int(6*r)), 255, alpha))
    # Top-left origin, uncompressed BGRA with eight alpha bits.
    header = pack("<BBBHHBHHHHBB", 0, 0, 2, 0, 0, 0, 0, 0, width, height, 32, 0x28)
    return header + pixels


if __name__ == "__main__":
    path = Path(__file__).with_name("ForeverCompletionist") / "Media" / "Medals.tga"
    path.write_bytes(build())
