#!/usr/bin/env python3
"""Original traditional-style music + SFX, synthesized in-repo.

No recordings, no samples: every sound is generated here (Karplus-Strong
plucks for tar/santur colour, breathy sine for ney colour, filtered
noise for daf). Melodies are original seeded random walks inside
Persian modes (Shur / Homayun / Mahur colour). Licence: original work
created for this game; free to ship with it.

Outputs OGG (via ffmpeg) under assets/audio/{music,sfx}/.
"""
import pathlib
import subprocess
import wave

import numpy as np

ROOT = pathlib.Path(__file__).resolve().parent.parent
OUT = ROOT / "assets" / "audio"
SR = 22050
rng = np.random.default_rng(1405)


def save_ogg(samples: np.ndarray, rel: str, quality: int = 4) -> None:
    path = OUT / rel
    path.parent.mkdir(parents=True, exist_ok=True)
    peak = np.max(np.abs(samples)) or 1.0
    data = np.clip(samples / peak * 0.89, -1, 1)
    wav = path.with_suffix(".wav")
    with wave.open(str(wav), "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes((data * 32767).astype(np.int16).tobytes())
    subprocess.run(
        ["ffmpeg", "-y", "-v", "error", "-i", str(wav),
         "-c:a", "libvorbis", "-q:a", str(quality), str(path)],
        check=True)
    wav.unlink()
    print(rel, f"{path.stat().st_size // 1024}KB",
          f"{len(samples) / SR:.1f}s")


def freq(semitones: float, base: float = 293.66) -> float:  # D4
    return base * 2 ** (semitones / 12)


def pluck(f: float, dur: float, bright: float = 0.5,
          decay: float = 0.996) -> np.ndarray:
    """Karplus-Strong plucked string (tar/santur colour)."""
    n = int(SR * dur)
    period = max(2, int(SR / f))
    buf = rng.uniform(-1, 1, period)
    # Brightness: blend noise with its smoothed self.
    smooth = np.convolve(buf, np.ones(3) / 3, mode="same")
    buf = bright * buf + (1 - bright) * smooth
    out = np.empty(n)
    idx = 0
    for i in range(n):
        out[i] = buf[idx]
        nxt = buf[(idx + 1) % period]
        buf[idx] = decay * 0.5 * (buf[idx] + nxt)
        idx = (idx + 1) % period
    env = np.exp(-np.arange(n) / (SR * dur * 0.55))
    return out * env


def ney(f: float, dur: float) -> np.ndarray:
    """Breathy flute tone: sine + soft harmonic + filtered breath."""
    t = np.arange(int(SR * dur)) / SR
    vib = 1 + 0.004 * np.sin(2 * np.pi * 5.2 * t)
    tone = np.sin(2 * np.pi * f * vib * t) \
        + 0.25 * np.sin(4 * np.pi * f * vib * t) \
        + 0.08 * np.sin(6 * np.pi * f * vib * t)
    breath = rng.uniform(-1, 1, len(t))
    breath = np.convolve(breath, np.ones(24) / 24, mode="same") * 0.35
    env = np.minimum(1, t / 0.09) * np.minimum(1, (dur - t) / 0.12)
    return (tone * 0.8 + breath) * np.clip(env, 0, 1)


def daf(kind: str, dur: float = 0.22) -> np.ndarray:
    """Frame-drum hit: low 'dum', rim 'tak', jingle shake."""
    n = int(SR * dur)
    t = np.arange(n) / SR
    noise = rng.uniform(-1, 1, n)
    if kind == "dum":
        body = np.sin(2 * np.pi * (95 - 40 * t / dur) * t) \
            * np.exp(-t * 22)
        skin = np.convolve(noise, np.ones(18) / 18, mode="same") \
            * np.exp(-t * 30)
        return body * 0.9 + skin * 0.5
    if kind == "tak":
        skin = np.convolve(noise, np.ones(4) / 4, mode="same") \
            * np.exp(-t * 55)
        ring = np.sin(2 * np.pi * 620 * t) * np.exp(-t * 40) * 0.25
        return skin * 0.7 + ring
    # jingle
    hp = noise - np.convolve(noise, np.ones(8) / 8, mode="same")
    return hp * np.exp(-t * 18) * 0.5


def mix(track: np.ndarray, sound: np.ndarray, at: float,
        gain: float = 1.0) -> None:
    start = int(at * SR)
    end = min(len(track), start + len(sound))
    if end > start:
        track[start:end] += sound[:end - start] * gain


# Persian-mode colours (semitones from tonic, koron approximated).
SHUR = [0, 1.5, 3, 5, 7, 8, 10, 12]
HOMAYUN = [0, 2, 4, 5, 7, 8, 11, 12]
MAHUR = [0, 2, 4, 5, 7, 9, 11, 12]


def melody_walk(mode, steps, seed, lo=0, hi=7):
    r = np.random.default_rng(seed)
    idx = 3
    notes = []
    for _ in range(steps):
        move = r.choice([-2, -1, -1, 0, 1, 1, 2, 3])
        idx = int(np.clip(idx + move, lo, hi))
        notes.append(idx)
    return [mode[i] for i in notes]


def make_track(name, mode, bpm, bars, lead, seed, daf_pattern,
               bass_every=2, lead_gain=0.8, pluck_bright=0.45):
    beat = 60 / bpm
    total = bars * 4 * beat
    track = np.zeros(int(SR * (total + 1.5)))
    steps = bars * 8  # eighth notes
    notes = melody_walk(mode, steps, seed)
    r = np.random.default_rng(seed + 7)
    for i, semi in enumerate(notes):
        at = i * beat / 2
        if r.random() < 0.16:
            continue  # breathing rest
        dur = beat * (1.6 if lead == "ney" else 0.95)
        f = freq(semi + 12) if lead == "ney" else freq(semi + 12)
        sound = ney(f, dur) if lead == "ney" else pluck(
            f, dur, bright=pluck_bright)
        mix(track, sound, at, lead_gain)
        # Ornament: quick grace pluck a step below, sometimes.
        if lead != "ney" and r.random() < 0.22:
            mix(track, pluck(freq(semi + 11), beat * 0.4,
                             bright=pluck_bright), at + beat * 0.32, 0.35)
    # Drone / bass pluck on tonic and fifth.
    for bar in range(bars):
        for b in range(0, 4, bass_every):
            semi = 0 if (bar + b) % 4 else 7
            mix(track, pluck(freq(semi), beat * 1.8, bright=0.25,
                             decay=0.998), (bar * 4 + b) * beat, 0.55)
    # Daf groove.
    for bar in range(bars):
        for pos, kind, gain in daf_pattern:
            mix(track, daf(kind), (bar * 4 + pos) * beat, gain)
    # Gentle loop fade at the seam.
    fade = int(SR * 0.25)
    track[:fade] *= np.linspace(0.6, 1, fade)
    tail = track[int(SR * total):]
    track[:len(tail)] += tail * np.linspace(1, 0, len(tail))
    return track[:int(SR * total)]


def sfx() -> None:
    # Tile select: short bright pluck.
    save_ogg(pluck(freq(19), 0.18, bright=0.7), "sfx/tile.ogg", 3)
    # Swipe whoosh.
    n = int(SR * 0.28)
    noise = rng.uniform(-1, 1, n)
    whoosh = np.convolve(noise, np.ones(10) / 10, mode="same")
    whoosh *= np.sin(np.pi * np.arange(n) / n) ** 2
    save_ogg(whoosh, "sfx/swipe.ogg", 3)
    # Correct word: happy three-note pluck arpeggio.
    t = np.zeros(int(SR * 0.7))
    for i, s in enumerate([12, 16, 19, 24]):
        mix(t, pluck(freq(s), 0.45, bright=0.6), i * 0.09, 0.8)
    save_ogg(t, "sfx/correct.ogg", 3)
    # Wrong: soft low descending buzz (comic, not harsh).
    tt = np.arange(int(SR * 0.35)) / SR
    f = 220 - 90 * tt / 0.35
    buzz = np.sin(2 * np.pi * np.cumsum(f) / SR) \
        + 0.4 * np.sin(4 * np.pi * np.cumsum(f) / SR)
    save_ogg(buzz * np.exp(-tt * 6), "sfx/wrong.ogg", 3)
    # Coin: two metallic pings.
    t = np.zeros(int(SR * 0.5))
    for at, f in [(0, 2093), (0.09, 2637)]:
        tt = np.arange(int(SR * 0.35)) / SR
        mix(t, np.sin(2 * np.pi * f * tt) * np.exp(-tt * 18), at, 0.7)
    save_ogg(t, "sfx/coin.ogg", 3)
    # Chest: creak + sparkle arpeggio + coins.
    t = np.zeros(int(SR * 1.4))
    creak_t = np.arange(int(SR * 0.4)) / SR
    creak = np.sin(2 * np.pi * (140 + 260 * creak_t) * creak_t) \
        * np.sin(np.pi * creak_t / 0.4) * 0.25
    mix(t, creak, 0, 1)
    for i, s in enumerate([12, 15, 19, 22, 24, 27]):
        mix(t, pluck(freq(s), 0.6, bright=0.75), 0.35 + i * 0.1, 0.75)
    for i in range(5):
        tt = np.arange(int(SR * 0.3)) / SR
        mix(t, np.sin(2 * np.pi * (1900 + 300 * i) * tt)
            * np.exp(-tt * 20), 0.8 + i * 0.07, 0.35)
    save_ogg(t, "sfx/chest.ogg", 3)
    # Star sparkle.
    t = np.zeros(int(SR * 0.6))
    for i, f in enumerate([1568, 2093, 2637]):
        tt = np.arange(int(SR * 0.4)) / SR
        mix(t, np.sin(2 * np.pi * f * tt) * np.exp(-tt * 12),
            i * 0.08, 0.6)
    save_ogg(t, "sfx/star.ogg", 3)
    # Unlock: key clicks + chime.
    t = np.zeros(int(SR * 0.8))
    for at in [0, 0.12]:
        mix(t, daf("tak", 0.12), at, 0.8)
    mix(t, pluck(freq(24), 0.55, bright=0.7), 0.28, 0.8)
    mix(t, pluck(freq(28), 0.55, bright=0.7), 0.4, 0.7)
    save_ogg(t, "sfx/unlock.ogg", 3)
    # Button pop + bubble pop.
    tt = np.arange(int(SR * 0.12)) / SR
    pop = np.sin(2 * np.pi * (500 + 900 * tt / 0.12) * tt) \
        * np.exp(-tt * 30)
    save_ogg(pop, "sfx/button.ogg", 3)
    tt = np.arange(int(SR * 0.16)) / SR
    bubble = np.sin(2 * np.pi * (700 + 1400 * tt / 0.16) * tt) \
        * np.exp(-tt * 22)
    save_ogg(bubble, "sfx/bubble.ogg", 3)
    # Daily / duel win fanfare.
    t = np.zeros(int(SR * 1.6))
    for i, s in enumerate([12, 12, 16, 19, 24, 19, 24]):
        mix(t, pluck(freq(s), 0.7, bright=0.65), i * 0.16, 0.85)
    for at in [0, 0.32, 0.64, 0.96]:
        mix(t, daf("dum"), at, 0.8)
        mix(t, daf("jingle"), at + 0.16, 0.5)
    save_ogg(t, "sfx/win.ogg", 3)
    # Cat meow (formant-ish sweep) + camel grunt, for the comedy duo.
    tt = np.arange(int(SR * 0.55)) / SR
    f = 620 + 380 * np.sin(np.pi * tt / 0.55)
    phase = 2 * np.pi * np.cumsum(f) / SR
    meow = np.sin(phase) + 0.5 * np.sin(2 * phase) + 0.25 * np.sin(3 * phase)
    meow *= np.sin(np.pi * tt / 0.55) ** 1.5
    save_ogg(meow, "sfx/meow.ogg", 3)
    tt = np.arange(int(SR * 0.5)) / SR
    f = 130 - 35 * tt / 0.5
    phase = 2 * np.pi * np.cumsum(f) / SR
    grunt = np.sin(phase) + 0.6 * np.sin(2 * phase) + 0.3 * np.sin(3 * phase)
    grunt *= (0.6 + 0.4 * np.sin(2 * np.pi * 11 * tt)) \
        * np.sin(np.pi * tt / 0.5)
    save_ogg(grunt, "sfx/camel.ogg", 3)


def main() -> None:
    groove_home = [(0, "dum", 0.7), (1.5, "tak", 0.45), (2, "dum", 0.6),
                   (3, "tak", 0.5), (3.5, "jingle", 0.35)]
    groove_story = [(0, "dum", 0.45), (2, "dum", 0.4),
                    (3.5, "jingle", 0.25)]
    groove_game = [(0, "dum", 0.85), (0.75, "tak", 0.5),
                   (1.5, "dum", 0.7), (2, "tak", 0.55),
                   (2.75, "jingle", 0.4), (3, "dum", 0.75),
                   (3.5, "tak", 0.5)]
    save_ogg(make_track("caravan", MAHUR, 96, 12, "pluck", 11,
                        groove_home, pluck_bright=0.55),
             "music/caravan_morning.ogg")
    save_ogg(make_track("story", SHUR, 72, 10, "ney", 23,
                        groove_story, lead_gain=0.65),
             "music/night_story.ogg")
    save_ogg(make_track("bazaar", HOMAYUN, 120, 16, "pluck", 37,
                        groove_game, pluck_bright=0.65, lead_gain=0.75),
             "music/bazaar_day.ogg")
    sfx()


if __name__ == "__main__":
    main()
