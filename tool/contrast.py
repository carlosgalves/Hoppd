#!/usr/bin/env python3
"""Checks the contrast of the colours in tokens.css against WCAG 2.2 AA."""
import pathlib, re, sys
css = (pathlib.Path(__file__).parent / "tokens.css").read_text()
def block(start):
    return dict(re.findall(r"--([\w-]+):(#[0-9A-F]{6})", css.split(start, 1)[1].split("}", 1)[0]))
def lum(h):
    c = [int(h[i:i+2], 16) / 255 for i in (1, 3, 5)]
    c = [x / 12.92 if x <= .04045 else ((x + .055) / 1.055) ** 2.4 for x in c]
    return .2126 * c[0] + .7152 * c[1] + .0722 * c[2]
def ratio(a, b):
    a, b = sorted((lum(a), lum(b)), reverse=True)
    return (a + .05) / (b + .05)
PAIRS = [(f, b, 4.5) for f in ("text", "text-muted", "link", "error", "success") for b in ("background", "surface")]
PAIRS += [("on-primary", "primary", 4.5), ("error", "error-surface", 4.5), ("on-beer", "beer", 4.5), ("text", "glass", 4.5), ("google-text", "google", 4.5),
          ("on-primary", "primary-pressed", 4.5), ("on-picture", "picture", 4.5), ("outline", "background", 3), ("outline", "surface", 3), ("google-line", "background", 3)]
light, dark = block(":root{"), block("[data-theme=dark]{")
bad = 0
for f, b, need in PAIRS:
    l, d = ratio(light[f], light[b]), ratio(dark[f], dark[b])
    ok = min(l, d) >= need; bad += not ok
    print(f"{f} on {b}: light {l:.2f}, dark {d:.2f}, needs {need}{'' if ok else '  FAILS'}")
print(f"primary on background: light {ratio(light['primary'], light['background']):.2f}, dark {ratio(dark['primary'], dark['background']):.2f} (information only)")
sys.exit(bad > 0)
