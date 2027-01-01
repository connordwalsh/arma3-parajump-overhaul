"""Generate original mono equipment and airflow effects from noise and impacts.

Python 3.12+, FFmpeg with libvorbis. No samples, media downloads or game data.
Write a new output directory, then audition the clips before using them.
"""
import argparse
import hashlib
import math
from pathlib import Path
import random
import struct
import subprocess

RATE = 44100
TAU = 2 * math.pi


def impact(samples, start, gain, modes, decay, rng):
    """A short contact transient excites several damped inharmonic modes."""
    begin = round(RATE * start)
    phases = [rng.uniform(-0.35, 0.35) for _ in modes]
    for i in range(min(len(samples) - begin, round(8 * decay * RATE))):
        t = i / RATE
        noise = rng.uniform(-1, 1) * math.exp(-t / (decay * 0.14))
        response = sum(math.sin(t * TAU * hz + phase) * weight *
                       math.exp(-t / (decay * hold))
                       for (hz, weight, hold), phase in zip(modes, phases))
        samples[begin + i] += gain * (1 - math.exp(-t * 7200)) * (response + 0.74 * noise)


def rub(samples, start, duration, gain, lo, hi, rng, air=False):
    # Difference between a low and high cutoff. Smoothing a second time
    # keeps the continuous layer clear of sibilants and radio clicks.
    fast = slow = filtered = 0.0
    a, b = [1 - math.exp(-TAU * f / RATE) for f in (lo, hi)]
    n = round(duration * RATE)
    begin = round(start * RATE)
    for i in range(min(n, len(samples) - begin)):
        x = rng.uniform(-1, 1)
        slow += a * (x - slow)
        fast += b * (x - fast)
        filtered += b * (fast - slow - filtered)
        t = i / RATE
        if air:
            env = min(1, min(t, duration - t) / 0.28)
            env = math.sin(env * TAU / 4)
            env *= 0.85 + 0.10 * math.sin(t * 3.2) + 0.055 * math.sin(t * 9.53)
        else:
            env = math.sin(math.pi * i / n) ** 1.3
            env *= 0.8 + 0.14 * math.sin(t * 133) + 0.08 * math.sin(t * 75)
        samples[begin + i] += gain * env * filtered


def synthesize(key):
    rng = random.Random("SLPO:gear:" + key)
    size, peak = {"clip": (0.51, 0.55), "release": (0.49, 0.48),
                  "tread": (0.37, 0.35), "air": (2.84, 0.27)}[key]
    x = [0.0] * round(RATE * size)
    spring = [(718, 0.25, 0.6), (1981, 0.53, 1), (3766, 0.28, 0.65), (5511, 0.1, 0.37)]
    casing = [(393, 0.4, 0.52), (1078, 0.6, 1), (2488, 0.4, 0.83), (3193, 0.2, 0.52)]
    if key == "clip":
        rub(x, 0, 0.22, 0.69, 550, 4340, rng)
        impact(x, 0.083, 0.56, spring, 0.016, rng)
        impact(x, 0.181, 0.85, casing, 0.028, rng)
        impact(x, 0.192, 1.0, spring, 0.042, rng)
        impact(x, 0.281, 0.16, casing, 0.018, rng)
    elif key == "release":
        impact(x, 0.020, 0.8, casing, 0.022, rng)
        rub(x, 0.025, 0.35, 0.80, 270, 3500, rng)
        impact(x, 0.096, 0.68, spring, 0.018, rng)
        impact(x, 0.248, 0.24, casing, 0.014, rng)
    elif key == "tread":
        ribs = [(78, 0.65, 1.0), (127, 0.36, 0.86), (192, 0.4, 0.7), (442, 0.28, 0.49)]
        rub(x, 0, 0.147, 1.22, 90, 1290, rng)
        impact(x, 0.045, 0.82, ribs, 0.046, rng)
        impact(x, 0.103, 0.36, ribs, 0.033, rng)
        rub(x, 0.095, 0.231, 0.43, 450, 3300, rng)
        impact(x, 0.152, 0.068, casing, 0.02, rng)
    else:
        rub(x, 0, size, 3.7, 68, 355, rng, air=True)
        rub(x, 0, size, 0.68, 367, 1350, rng, air=True)
    scale = peak * 32767 / max(map(abs, x))
    y = [round(v * scale * min(1, (len(x) - i - 1) / 500)) for i, v in enumerate(x)]
    return struct.pack("<%dh" % len(y), *y)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("ffmpeg", type=Path)
    parser.add_argument("destination", type=Path)
    args = parser.parse_args()
    tool = args.ffmpeg.resolve(strict=True)
    out = args.destination
    out.mkdir(parents=True, exist_ok=False)
    for key in ("clip", "release", "tread", "air"):
        pcm = synthesize(key)
        path = out / (key + ".ogg")
        subprocess.run([tool, "-v", "error", "-nostdin", "-n", "-fflags", "+bitexact",
                        "-f", "s16le", "-ar", str(RATE), "-ac", "1", "-i", "pipe:0",
                        "-map_metadata", "-1", "-c:a", "libvorbis", "-q:a", "5",
                        "-flags:a", "+bitexact", "-fflags", "+bitexact", path], input=pcm, check=True)
        print(path.name, round(len(pcm) / (RATE * 2), 3), hashlib.sha256(pcm).hexdigest())


if __name__ == "__main__":
    main()
