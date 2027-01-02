"""Generate the coupe, taxi and classic crossover instrument faces in driver order, with no external fonts."""
from math import cos, radians, sin
from pathlib import Path

# Single-stroke numerals in a 10 by 16 grid.
DIGITS = [
    "M3 0H7L10 3V13L7 16H3L0 13V3Z",
    "M2 4L6 0V16M2 16H10",
    "M0 3L3 0H7L10 3V6L0 16H10",
    "M0 2L3 0H7L10 3V5L7 8H4M7 8L10 11V13L7 16H3L0 14",
    "M8 16V0L0 11H11",
    "M10 0H0V7L3 6H7L10 9V13L7 16H3L0 14",
    "M9 0H6L0 8V13L3 16H7L10 13V10L7 7H1",
    "M0 0H10L3 16",
    "M3 8L0 5V3L3 0H7L10 3V5L7 8H3L0 11V13L3 16H7L10 13V11L7 8",
    "M1 16H4L10 8V3L7 0H3L0 3V6L3 9H9",
]
IVORY = "#eee9d9"
RED = "#fa4821"
svg = ['<svg xmlns="http://www.w3.org/2000/svg" width="1920" height="384">',
       '<rect width="1920" height="384" fill="#131519"/>']


def stroke(path, width=3, colour=IVORY):
    svg.append(f'<path d="{path}" fill="none" stroke="{colour}" stroke-width="{width}"/>')


def number(value, x, y, scale):
    x -= scale * (14 * len(str(value)) - 4) / 2
    for char in str(value):
        svg.append(f'<g transform="translate({x:.2f} {y-8*scale:.2f}) scale({scale})">')
        stroke(DIGITS[int(char)], 2.3)
        svg.append('</g>')
        x += 14 * scale


def tick(angle, start, end, width, colour=IVORY):
    svg.append(f'<g transform="rotate({angle:.3f})">')
    stroke(f'M0 {-start}V{-end}', width, colour)
    svg.append('</g>')


def scale_marks(sweep, steps, major, increment, size):
    for i in range(steps + 1):
        angle = sweep * (i / steps - .5)
        big = i % major == 0
        tick(angle, 144 if big else 157, 177, 5 if big else 2.8)
        if big and not (steps == 34 and i == 32):
            number(i // major * increment, 110*sin(radians(angle)),
                   -110*cos(radians(angle)), size)


for dial in range(5):
    svg.append(f'<g transform="translate({192+384*dial} 192)">')
    if dial == 0:
        scale_marks(150, 8, 4, 50, 1.33)
        tick(-75, 141, 177, 10, RED)
        stroke("M-21 98H15M-16 98V58H10V98M-16 76H10M10 81H18V94H25V69L18 61", 4)
    elif dial == 1:
        scale_marks(200, 20, 4, 1, 1.8)
        stroke("M-26 72L-13 85V97H13L24 75L39 70L10 77H-13ZM-4 77V66M-15 66H7", 4)
        stroke("M36 82V92", 6, RED)
    elif dial == 2:
        scale_marks(240, 35, 5, 1, 1.85)
        tick(110, 142, 177, 12, RED)
        stroke("M-38 49L-28 59M-28 49L-38 59", 2)
        number(1000, 7, 54, .95)
        svg.append('<g transform="translate(0 145)">')
        for i in range(6):
            tick(-60 + i * 24, 42, 55, 4)
        svg.append('<circle r="8" fill="#414244"/></g>')
    elif dial == 3:
        scale_marks(240, 34, 4, 40, 1.10)
        tick(120, 144, 177, 5)
        number(340, 95, 55, 1.10)
        tick(-120 + 240*50/340, 144, 177, 5, RED)
        stroke("M-29 64V47M-29 56L-21 48M-26 53L-20 64M-15 64V48L-9 58L-3 48V64M2 67L12 45M17 47V64M17 55H27M27 47V64", 2.6)
    else:
        for i in range(60):
            tick(i*6, 141 if i % 5 == 0 else 163, 177, 5 if i % 5 == 0 else 2)
        for i in range(1, 13):
            number(i, 113*sin(radians(i*30)), -113*cos(radians(i*30)), 1.48)
    for radius, colour in [(22, "#010101"), (19, "#404145"), (16, "#222327")]:
        svg.append(f'<circle r="{radius}" fill="{colour}"/>')
    svg.append('</g>')
svg.append('</svg>')
(Path(__file__).resolve().parents[1] / "art/turbo_dials.svg").write_text("\n".join(svg)+"\n")

# Taxi dials in driver order. The outer two are printed indicators.
svg = ['<svg xmlns="http://www.w3.org/2000/svg" width="1536" height="384">',
       '<rect width="1536" height="384" fill="#121519"/>']
for dial in range(4):
    svg.append(f'<g transform="translate({192+384*dial} 192)">')
    if dial == 1:
        scale_marks(270, 48, 8, 40, 1.50)
        for angle in range(-1125, 1350, 450):
            tick(angle / 10, 141, 177, 4)
        tick(-135 + 270*50/240, 145, 177, 6, RED)
        stroke("M-29 92V75M-29 84L-21 76M-26 81L-20 92M-15 92V76L-9 86L-3 76V92M2 95L12 73M17 75V92M17 83H27M27 75V92", 3)
    elif dial == 2:
        scale_marks(270, 28, 4, 1, 2)
        for i in range(24, 29):
            tick(-135 + 270*i/28, 144, 177, 7, RED)
        stroke("M-39 77L-29 87M-29 77L-39 87", 3)
        number(1000, 7, 82, 1.05)
    else:
        for i in range(9):
            tick(-100+i*25, 129 if i % 4 == 0 else 150, 176, 8)
        if dial == 0:
            stroke("M-27 110H20M-20 110V55H13V110M-20 80H13M13 85H22V104H32V70L22 59", 6)
            tick(-100, 129, 176, 13, RED)
            tick(50, 0, 150, 10, RED)
        else:
            stroke("M0 40V82M0 46H17M0 61H17M-38 98L-19 92L0 98L19 92L38 98M-38 116L-19 110L0 116L19 110L38 116", 6)
            tick(100, 129, 176, 13, RED)
            tick(0, 0, 150, 10, RED)
    svg.append('<circle r="20" fill="#494c50"/><circle r="15" fill="#25272a"/></g>')
svg.append('</svg>')
(Path(__file__).resolve().parents[1] / "art/taxi_dials.svg").write_text("\n".join(svg)+"\n")

# The compact crossover has a pair of 88 mm faces behind the wheel.
svg = ['<svg xmlns="http://www.w3.org/2000/svg" width="768" height="384">',
       '<rect width="768" height="384" fill="#12171b"/>']
for dial in range(2):
    svg.append(f'<g transform="translate({192+384*dial} 192)">')
    svg.append('<circle r="185" fill="#262b2c" stroke="#9e9a90" stroke-width="6"/>')
    svg.append('<circle r="180" fill="#15191b"/>')
    if dial == 0:
        scale_marks(240, 32, 4, 20, 1.65)
        tick(-45, 136, 177, 6, RED)
        stroke("M-29 64V47M-29 56L-21 48M-26 53L-20 64M-15 64V48L-9 58L-3 48V64M2 67L12 45M17 47V64M17 55H27M27 47V64", 3)
    else:
        scale_marks(240, 32, 4, 1, 1.87)
        for angle in range(75, 121, 3):
            tick(angle, 152, 177, 10, RED)
        number(1000, 9, 60, 1.22)
        stroke("M-40 54L-28 66M-40 66L-28 54", 3)
    svg.append('<circle r="23" fill="#06090a"/><circle r="16" fill="#74736c"/></g>')
svg.append('</svg>')
(Path(__file__).resolve().parents[1] / "art/trail_dials.svg").write_text("\n".join(svg)+"\n")
