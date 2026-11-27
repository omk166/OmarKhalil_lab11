"""Render genuine captured verification output as clearly labeled transcript images."""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont
import textwrap
for path in Path("evidence").glob("*-verification.txt"):
    lines = [f"Actual GitHub Actions verification transcript: {path.name}", ""]
    for line in path.read_text(errors="replace").splitlines():
        lines.extend(textwrap.wrap(line, width=110, replace_whitespace=False) or [""])
    font = ImageFont.load_default(size=16)
    for page, start in enumerate(range(0, len(lines), 65), 1):
        chunk = lines[start:start + 65]
        image = Image.new("RGB", (1150, 40 + 23 * len(chunk)), "#111827")
        draw = ImageDraw.Draw(image)
        for index, line in enumerate(chunk):
            draw.text((20, 20 + index * 23), line, font=font, fill="#e5e7eb")
        image.save(path.with_name(f"{path.stem}-{page}.png"))
