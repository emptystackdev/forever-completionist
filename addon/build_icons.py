"""Draw the addon's small line icons and save a WoW-compatible texture atlas."""

from math import cos, radians, sin
from pathlib import Path
from struct import pack


def circle(x, y, radius):
    return [(x + radius * cos(radians(degrees)), y + radius * sin(radians(degrees)))
            for degrees in range(0, 361, 15)]


outline = circle(12, 12, 9.5)
cells = [
    # Read left to right, matching Skin.lua. Coordinates use a 24×24 grid.
    [  # Map
        [(2, 5), (8, 2.5), (16, 5), (22, 2.5), (22, 19), (16, 21.5),
         (8, 19), (2, 21.5), (2, 5)],
        [(8, 2.5), (8, 19)], [(16, 5), (16, 21.5)],
    ],
    [[(5, 21), (5, 15)], [(12, 21), (12, 9)], [(19, 21), (19, 3)]],  # Progress
    [  # Scroll
        [(7, 3), (17, 3), (19, 5), (19, 17), (22, 17), (22, 19),
         (20, 21), (8, 21), (6, 19), (6, 5), (4, 3), (2, 5), (2, 8), (6, 8)],
        [(19, 17), (10, 17), (10, 19), (8, 21)], [(10, 8), (15, 8)], [(10, 12), (15, 12)],
    ],
    [  # Open book
        [(2, 4), (7, 4), (10, 5), (12, 7), (14, 5), (17, 4), (22, 4),
         (22, 18), (17, 18), (14, 19), (12, 21), (10, 19), (7, 18), (2, 18), (2, 4)],
        [(12, 7), (12, 21)],
    ],
    [  # Map pin
        [(12, 22), (6, 15), (4.5, 11), (4.5, 8), (6, 5), (9, 3),
         (12, 2.5), (15, 3), (18, 5), (19.5, 8), (19.5, 11), (18, 15), (12, 22)],
        circle(12, 9.5, 2.6),
    ],
    [  # Report
        [(2.5, 4), (21.5, 4), (21.5, 17), (9, 17), (3, 21), (3, 17), (2.5, 17), (2.5, 4)],
        [(12, 7.5), (12, 11)], [(12, 14), (12, 14)],
    ],
    [outline, [(8.6, 8.5), (9.6, 7), (11.8, 6.5), (14.2, 7), (15.4, 8.5),  # Ready
               (15, 10.5), (12, 12.5), (12, 13.2)], [(12, 17.5), (12, 17.5)]],
    [outline, [(12, 6.5), (12, 12.5)], [(12, 17), (12, 17)]],  # Available
    [outline, [(12, 12), (12, 12)]],  # Active
    [outline, [(7.5, 12), (10.5, 15), (16.5, 9)]],  # Done
    [  # Locked
        [(4.5, 10), (19.5, 10), (19.5, 21), (4.5, 21), (4.5, 10)],
        [(8, 10), (8, 6.5), (9, 4), (12, 3), (15, 4), (16, 6.5), (16, 10)],
        [(12, 14), (12, 17)],
    ],
    [  # Dungeon door
        [(3, 21), (21, 21)], [(6, 21), (6, 3), (18, 3), (18, 6)],
        [(9, 5), (18, 7), (18, 21), (9, 21), (9, 5)], [(15, 13), (15, 13)],
    ],
    [  # Backpack
        [(4, 21), (4, 9), (6, 6), (18, 6), (20, 9), (20, 21), (4, 21)],
        [(9, 6), (9, 3), (15, 3), (15, 6)], [(4, 12), (20, 12)],
        [(9, 12), (9, 16), (15, 16), (15, 12)],
    ],
    [  # Paw print
        circle(4.5, 9.5, 2.4), circle(9.5, 5.5, 2.4),
        circle(14.5, 5.5, 2.4), circle(19.5, 9.5, 2.4),
        [(6, 18), (6.5, 15.5), (9, 12.5), (12, 11.5), (15, 12.5),
         (17.5, 15.5), (18, 18), (16.5, 20.5), (12, 19.5), (7.5, 20.5), (6, 18)],
    ],
    [  # Horseshoe
        [(5, 3), (3, 8), (3, 13), (5, 18), (8, 21), (12, 22), (16, 21),
         (19, 18), (21, 13), (21, 8), (19, 3), (16, 4), (18, 9), (18, 13),
         (16, 17), (12, 19), (8, 17), (6, 13), (6, 9), (8, 4), (5, 3)],
    ],
    [circle(10, 10, 6), [(14.3, 14.3), (21, 21)]],  # Search
]

# A faction standard, separate from the full atlas to preserve existing UVs.
banner = [
    [(2, 4), (22, 4)],
    [(5, 4), (5, 17), (12, 22), (19, 17), (19, 4)],
    [(12, 8), (15, 11.5), (12, 15), (9, 11.5), (12, 8)],
]

# Chronicle destinations. Keep these out of the existing compact icon atlas.
chronicle = [
    [  # Medal
        [(6, 14), (3, 22), (8, 20), (10, 22), (12, 16),
         (14, 22), (16, 20), (21, 22), (18, 14)],
        circle(12, 9, 7), [(12, 6), (15, 9), (12, 12), (9, 9), (12, 6)],
    ],
    [  # Character
        circle(12, 7, 4.5),
        [(3, 21), (4, 17), (7, 15), (10, 14), (14, 14), (17, 15),
         (20, 17), (21, 21), (3, 21)],
    ],
    [  # Roster
        circle(9, 8, 4),
        [(2, 20), (3, 16), (6, 14), (12, 14), (15, 16), (16, 20), (2, 20)],
        [(16, 4), (18, 5), (19, 8), (18, 11), (16, 12)],
        [(18, 14), (21, 16), (22, 20), (20, 20)],
    ],
    [  # Daily activity
        [(2, 21), (22, 21)], [(5, 17), (5, 12)], [(12, 17), (12, 4)], [(19, 17), (19, 8)],
    ],
    [  # Trophy
        [(6, 3), (18, 3), (17, 11), (15, 14), (12, 15), (9, 14), (7, 11), (6, 3)],
        [(6, 5), (2, 5), (3, 10), (7, 12)], [(18, 5), (22, 5), (21, 10), (17, 12)],
        [(12, 15), (12, 19)], [(9, 19), (15, 19), (17, 22), (7, 22), (9, 19)],
    ],
    [  # Smith's hammer
        [(6, 6), (10, 2), (21, 13), (17, 17), (6, 6)],
        [(10, 10), (2, 18), (5, 21), (13, 13)],
        [(15, 15), (19, 11)],
    ],
]

CELL = 32
SAMPLES = 4
RADIUS = 1.08


def rasterize(icons=cells, columns=4):
    # Paint round-ended strokes with supersampling, at a uniform visual weight.
    side = CELL * SAMPLES
    width = columns * CELL
    height = ((len(icons) + columns - 1) // columns) * CELL
    atlas = bytearray(b"\xff\xff\xff\x00" * (width * height))
    for cell, paths in enumerate(icons):
        mask = bytearray(side**2)
        for index, path in enumerate(paths):
            # Keep the outline fine and make the mark inside each status circle bolder.
            radius = 1.55 if cell in (6, 7, 8, 9) and index > 0 else RADIUS
            for (x1, y1), (x2, y2) in zip(path, path[1:]):
                ax, ay, bx, by = (value + 4 for value in (x1, y1, x2, y2))
                dx, dy = bx - ax, by - ay
                length_squared = dx * dx + dy * dy
                for y in range(int((min(ay, by) - radius) * SAMPLES), int((max(ay, by) + radius) * SAMPLES) + 1):
                    for x in range(int((min(ax, bx) - radius) * SAMPLES), int((max(ax, bx) + radius) * SAMPLES) + 1):
                        px, py = (x + .5) / SAMPLES - ax, (y + .5) / SAMPLES - ay
                        projection = (px * dx + py * dy) / length_squared if length_squared else 0
                        t = max(0, min(1, projection))
                        if (px - t * dx)**2 + (py - t * dy)**2 <= radius**2:
                            mask[y * side + x] = 1
        left, top = cell % columns * CELL, cell // columns * CELL
        for y in range(CELL):
            for x in range(CELL):
                coverage = sum(mask[(y * SAMPLES + sy) * side + x * SAMPLES + sx]
                               for sy in range(SAMPLES) for sx in range(SAMPLES))
                atlas[((top + y) * width + (left + x)) * 4 + 3] = round(255 * coverage / SAMPLES**2)
    # 32-bit BGRA, top-left origin, uncompressed true-color TGA.
    return pack("<BBBHHBHHHHBB", 0, 0, 2, 0, 0, 0, 0, 0, width, height, 32, 0x28) + atlas


if __name__ == "__main__":
    target = Path(__file__).with_name("ForeverCompletionist") / "Media" / "Icons.tga"
    target.parent.mkdir(exist_ok=True)
    target.write_bytes(rasterize())
    target.with_name("Reputations.tga").write_bytes(rasterize([banner], 1))
    target.with_name("Chronicle.tga").write_bytes(rasterize(chronicle, 4))
