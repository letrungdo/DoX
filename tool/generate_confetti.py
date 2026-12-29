"""Writes assets/animation/confetti.json, the holiday confetti of the Lunar tab.

Two cannons in the bottom corners throw peach and apricot blossoms, paper and
streamers; gravity and drag then let them flutter down. Seeded, so running it
again gives the same file:

    python3 tool/generate_confetti.py
"""

import json
import math
import random
from pathlib import Path

W, H, FPS, FRAMES = 1080, 2340, 60, 250
GRAVITY, DRAG = 0.42, 0.035
PIECES_PER_SIDE = 60
PAPER = ["#E5383B", "#FFB703", "#2DD4BF", "#FF6FA3", "#3A86FF", "#8AC926"]

rng = random.Random(2027)


def rgba(hex_color):
    return [round(int(hex_color[i : i + 2], 16) / 255, 3) for i in (1, 3, 5)] + [1]


def static(value):
    return {"a": 0, "k": value}


def animated(keys, smooth=False):
    """`keys` is [(frame, [values])]; eased between keys when `smooth`."""
    out = []
    for i, (t, v) in enumerate(keys):
        key = {"t": t, "s": v}
        if i < len(keys) - 1:
            n = 1 if len(v) != 3 or not smooth else 3
            a, b = (0.4, 0.6) if smooth else (0, 1)
            key["o"] = {"x": [a] * n, "y": [0 if smooth else a] * n}
            key["i"] = {"x": [b] * n, "y": [1 if smooth else b] * n}
        out.append(key)
    return {"a": 1, "k": out}


def group(*items, rotation=0):
    transform = {
        "ty": "tr",
        "p": static([0, 0]),
        "a": static([0, 0]),
        "s": static([100, 100]),
        "r": static(rotation),
        "o": static(100),
    }
    return {"ty": "gr", "it": [*items, transform]}


def fill(color):
    return {"ty": "fl", "c": static(rgba(color)), "o": static(100), "r": 1}


def ellipse(w, h, x=0, y=0):
    return {"ty": "el", "p": static([x, y]), "s": static([w, h])}


def blossom(petal, heart, size):
    petals = [
        group(ellipse(size * 0.46, size * 0.54, 0, -size * 0.27), rotation=72 * i)
        for i in range(5)
    ]
    # Listed front to back.
    return [
        group(ellipse(size * 0.24, size * 0.24), fill(heart)),
        group(*petals, fill(petal)),
    ]


def paper(color, w, h):
    rect = {"ty": "rc", "p": static([0, 0]), "s": static([w, h]), "r": static(4)}
    return [group(rect, fill(color))]


def streamer(color, length):
    step, bend = length / 4, 16
    points = [[bend * (-1) ** i, -length / 2 + step * i] for i in range(5)]
    path = {
        "c": False,
        "v": points,
        "i": [[0, -step / 2]] * 5,
        "o": [[0, step / 2]] * 5,
    }
    stroke = {
        "ty": "st",
        "c": static(rgba(color)),
        "o": static(100),
        "w": static(9),
        "lc": 2,
        "lj": 2,
    }
    return [group({"ty": "sh", "ks": static(path)}, stroke)]


def shape_of(kind):
    if kind < 0.24:
        return blossom("#FF8FB3", "#FFD166", rng.uniform(52, 80))
    if kind < 0.46:
        return blossom("#FFC928", "#E8590C", rng.uniform(52, 80))
    color = rng.choice(PAPER)
    if kind < 0.84:
        return paper(color, rng.uniform(18, 28), rng.uniform(30, 46))
    if kind < 0.92:
        return [group(ellipse(24, 24), fill(color))]
    return streamer(color, rng.uniform(80, 120))


def flight(side):
    """Frames and positions of one piece, until it leaves the bottom."""
    start = rng.randint(0, 16)
    angle = math.radians(rng.uniform(52, 86))
    speed = rng.uniform(38, 112)
    x, y = (-30, H + 10) if side == 0 else (W + 30, H + 10)
    vx = math.cos(angle) * speed * (1 if side == 0 else -1)
    vy = -math.sin(angle) * speed
    sway, phase = rng.uniform(1, 3.4), rng.uniform(0, math.tau)
    weight = rng.uniform(0.85, 1.2)
    keys = [(start, [round(x), round(y), 0])]
    for t in range(start + 1, FRAMES + 1):
        vx -= DRAG * vx
        vy += GRAVITY * weight - DRAG * vy
        # The flutter only shows once the shot has spent itself.
        settled = min(1, (t - start) / 60)
        x += vx + math.sin(phase + t / 13) * sway * settled
        y += vy
        gone = vy > 0 and y > H + 80
        # Dense while it is fast, sparse once it only drifts.
        if gone or t == FRAMES or (t - start) % (4 if t - start < 32 else 9) == 0:
            keys.append((t, [round(x), round(y), 0]))
        if gone:
            break
    return keys


def layer(index, side):
    keys = flight(side)
    start, end = keys[0][0], keys[-1][0]
    kind = rng.random()
    turn = rng.uniform(180, 620) * rng.choice([-1, 1])
    base = rng.uniform(0, 360)

    # A tumbling sheet narrows to its edge and opens again.
    tumble, t, wide = [], start, True
    half = rng.randint(14, 24)
    thin = 55 if kind < 0.46 else 12
    while t < end:
        tumble.append((t, [100 if wide else thin, 100, 100]))
        t, wide = t + half, not wide
    tumble.append((end, [100 if wide else thin, 100, 100]))

    fade = max(start + 1, FRAMES - 35)
    opacity = (
        animated([(fade, [100]), (FRAMES, [0])]) if end > fade else static(100)
    )
    return {
        "ddd": 0,
        "ind": index,
        "ty": 4,
        "nm": f"piece {index}",
        "sr": 1,
        "ks": {
            "o": opacity,
            "r": animated([(start, [round(base)]), (end, [round(base + turn)])]),
            "p": animated(keys),
            "a": static([0, 0, 0]),
            "s": animated(tumble, smooth=True),
        },
        "ao": 0,
        "shapes": shape_of(kind),
        "ip": start,
        "op": end,
        "st": 0,
        "bm": 0,
    }


def rounded(value):
    if isinstance(value, float):
        return round(value, 3)
    if isinstance(value, dict):
        return {k: rounded(v) for k, v in value.items()}
    if isinstance(value, list):
        return [rounded(v) for v in value]
    return value


layers = [layer(i + 1, i % 2) for i in range(PIECES_PER_SIDE * 2)]
animation = {
    "v": "5.7.4",
    "fr": FPS,
    "ip": 0,
    "op": FRAMES,
    "w": W,
    "h": H,
    "nm": "confetti",
    "ddd": 0,
    "assets": [],
    "layers": layers,
}
target = Path(__file__).parent.parent / "assets/animation/confetti.json"
target.write_text(json.dumps(rounded(animation), separators=(",", ":")) + "\n")
print(f"{target.name}: {target.stat().st_size // 1024} KB")
