#!/usr/bin/env python3
"""Draws the app icon into assets/icon/, as SVG and PNG. Needs rsvg-convert.

The drawing is on Android's adaptive icon canvas: 108 wide, and nothing that matters outside a circle of 66 in the middle.
"""
import pathlib, re, subprocess

root = pathlib.Path(__file__).resolve().parents[1]
out = root / "assets/icon"
light, dark = (root / "tool/tokens.css").read_text().split("[data-theme=dark]")
token = lambda name, theme=light: re.search(rf"--{name}:(#\w+)", theme)[1]
BACK = token("link")
PILSNER, STOUT = (token("beer"), token("foam")), (token("background", dark), token("foam", dark))

BODY = "M-13 -15H13L10.5 17Q10.2 20 7.2 20H-7.2Q-10.2 20 -10.5 17Z"
BUBBLES = [(-10, -19, 5), (-3, -22, 5.5), (5, -21.5, 5.5), (11, -18, 4.5)]
RAYS = [(44.5, 28.7, 42.7, 24.1), (54, 27, 54, 22), (63.5, 28.7, 65.3, 24.1)]


def glass(side, beer, foam, gap=None):
    """A glass that leans to the middle, from the left (-1) or the right (1). A gap in a colour keeps its parts apart."""
    head = ('<rect x="-14" y="-19" width="29" height="7" rx="3.5"/>'
            + "".join(f'<circle cx="{x}" cy="{y}" r="{r}"/>' for x, y, r in BUBBLES))
    edge = lambda shape: f'<g fill="{gap}" stroke="{gap}" stroke-width="4.8" stroke-linejoin="round">{shape}</g>' if gap else ""
    body = f'<path d="{BODY}"/>'
    return (f'<g transform="translate({54 + side * 14.5} 58) rotate({side * -14})">{edge(body)}<g fill="{beer}">{body}</g>'
            f'{edge(head)}<g fill="{foam}">{head}</g></g>')


def mark(left, right, ray, gap=None, scale=0.88, rays=True):
    """The two glasses as they meet. The right one is in front."""
    lines = "".join(f'<path d="M{a} {b}L{c} {d}"/>' for a, b, c, d in RAYS)
    lines = f'<g stroke="{ray}" stroke-width="3" stroke-linecap="round">{lines}</g>' if rays else ""
    middle = 54 if rays else 55.5
    return (f'<g transform="translate(54 54) scale({scale}) translate(-54 -{middle})">'
            f'{glass(-1, *left, gap)}{glass(1, *right, gap)}{lines}</g>')


def svg(content, side=108, title=True):
    start = (108 - side) / 2
    name = "<title>Hoppd</title>" if title else ""
    return f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="{start:g} {start:g} {side:g} {side:g}">{name}{content}</svg>\n'


def background(side, corner=0):
    start = (108 - side) / 2
    return f'<rect x="{start:g}" y="{start:g}" width="{side:g}" height="{side:g}" rx="{corner:g}" fill="{BACK}"/>'


# One colour, with real holes for the gaps, because Android and notifications only keep the shape.
one_colour = ('<mask id="shape" maskUnits="userSpaceOnUse" x="0" y="0" width="108" height="108">' + mark(("#fff", "#fff"), ("#fff", "#fff"), "#fff", gap="#000")
              + '</mask><rect width="108" height="108" fill="#fff" mask="url(#shape)"/>')
drawing = mark(PILSNER, STOUT, PILSNER[0])
# Without the rays, which are lost in a browser tab, the glasses can be larger.
small = mark(PILSNER, STOUT, PILSNER[0], scale=1.02, rays=False)
FILES = {
    "icon": (svg(background(72, 16) + drawing, 72), (1024, 512, 192)),
    "icon-foreground": (svg(drawing), (1024,)),
    "icon-monochrome": (svg(one_colour), (1024,)),
    "icon-maskable": (svg(background(86) + drawing, 86), (512, 192)),
    "favicon": (svg(background(70, 14) + small, 70), (32,)),
}


def main():
    out.mkdir(parents=True, exist_ok=True)
    for name, (content, sizes) in FILES.items():
        source = out / f"{name}.svg"
        source.write_text(content)
        for size in sizes:
            subprocess.run(["rsvg-convert", "-w", str(size), "-h", str(size), source, "-o", out / f"{name}-{size}.png"], check=True)
    # The picture for the design system: every form, and small sizes.
    def place(name, x, y, size, clip=""):
        body = re.sub(r"<title>.*?</title>", "", FILES[name][0]).replace("<svg ", f'<svg x="{x}" y="{y}" width="{size}" height="{size}" ', 1)
        return f'<g clip-path="{clip}">{body}</g>' if clip else body
    # A launcher shows the middle 72 of the 108, in its own shape.
    round_ = lambda x, fill, name: (f'<clipPath id="r{x}"><circle cx="{x + 96}" cy="136" r="96"/></clipPath><circle cx="{x + 96}" cy="136" r="96" fill="{fill}"/>'
                                    + place(name, x - 48, -8, 288, f"url(#r{x})"))
    sheet = (f'<rect width="1120" height="272" fill="{token("picture")}"/>' + place("icon", 40, 40, 192) + round_(272, BACK, "icon-foreground")
             + round_(504, token("text-muted"), "icon-monochrome")
             + place("icon", 744, 88, 96) + place("icon", 872, 112, 48) + place("favicon", 952, 120, 32) + place("favicon", 1016, 128, 16))
    subprocess.run(["rsvg-convert", "-o", out / "preview.png"], check=True,
                   input=f'<svg xmlns="http://www.w3.org/2000/svg" width="1120" height="272">{sheet}</svg>'.encode())


if __name__ == "__main__":
    main()
