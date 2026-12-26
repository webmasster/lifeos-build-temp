#!/usr/bin/env python3
"""Pre-generate Persian narration audio for every story/dialogue line
(owner order 2026-12-26: device TTS has no fa-IR voice on his phone,
so narrator voice must work regardless).

Uses edge-tts fa-IR neural voices. Output: assets/audio/voice/*.mp3
+ manifest.json {line_text: {file, duration_ms, words:[[char,ms],...]}}
Run with the venv: ~/workspace/.venv-tts/bin/python tools/generate_voice.py
"""
import asyncio
import hashlib
import json
import pathlib
import re
import sys

import edge_tts

ROOT = pathlib.Path(__file__).resolve().parent.parent
OUT = ROOT / "assets" / "audio" / "voice"
OUT.mkdir(parents=True, exist_ok=True)

# Per-speaker voice casting (original lines, neural fa-IR voices).
CAST = {
    # Gentle, human ranges only: extreme pitch shifts sounded robotic
    # (owner verdict 2026-12-26 19:43). Conversational rates.
    "راوی": ("fa-IR-FaridNeural", "-6%", "-4Hz"),
    "رهی": ("fa-IR-FaridNeural", "+2%", "+14Hz"),
    "ننه‌قصه": ("fa-IR-DilaraNeural", "-4%", "-8Hz"),
    "اوستا": ("fa-IR-FaridNeural", "+0%", "-12Hz"),
    "برزو": ("fa-IR-FaridNeural", "+3%", "-5Hz"),
    "کمال": ("fa-IR-FaridNeural", "-2%", "+3Hz"),
    "گل‌محمد": ("fa-IR-FaridNeural", "+1%", "+9Hz"),
    "رضا": ("fa-IR-FaridNeural", "-2%", "-4Hz"),
    "مش‌حسن": ("fa-IR-FaridNeural", "-6%", "-7Hz"),
    "یزدان": ("fa-IR-FaridNeural", "+0%", "+5Hz"),
}
DEFAULT = ("fa-IR-FaridNeural", "+0%", "0Hz")


def dart_strings(path):
    return pathlib.Path(path).read_text(encoding="utf-8")


def collect():
    lines = {}  # text -> speaker
    story = dart_strings(ROOT / "lib/data/story.dart")
    for speaker, line in re.findall(
        r"StoryBeat\(\s*'([^']+)',\s*'([^']+)'", story, re.S
    ):
        lines[line] = speaker
    for field in ("cliffhanger", "secretLore", "hiddenFragment", "nextTeaser"):
        for line in re.findall(rf"{field}:\s*'([^']+)'", story, re.S):
            lines[line] = "رهی" if field == "cliffhanger" else "راوی"
    hosts = dart_strings(ROOT / "lib/data/hosts.dart")
    for block in re.findall(r"ChapterHost\((.*?)\)\s*,", hosts, re.S):
        name = re.search(r"name:\s*'([^']+)'", block).group(1)
        for field in ("introLine", "reactionLine", "farewellLine"):
            m = re.search(rf"{field}:\s*'([^']+)'", block, re.S)
            if m:
                lines[m.group(1)] = name
    lines["و اما پایان این فصل... یا شاید تازه آغازش."] = "راوی"
    return lines


def shape(text):
    """Punctuation shaping so neural voice breathes like speech:
    pauses at clauses, emphasis kept, no flat run-on delivery."""
    s = text.strip()
    s = s.replace("...", "…").replace("..", "…")
    s = re.sub(r"\s+", " ", s)
    # Clause pauses before conjunctions in long lines.
    if len(s) > 55:
        s = re.sub(r"\s+(اما|ولی|چون|پس|و بعد|تا اینکه)\s+", r"، \1 ", s)
    s = s.replace("؛", "،")
    if s and s[-1] not in ".؟!…":
        s += "."
    return s


async def synth(text, speaker):
    voice, rate, pitch = CAST.get(speaker, DEFAULT)
    digest = hashlib.sha1(text.encode("utf-8")).hexdigest()[:16]
    fname = f"v_{digest}.mp3"
    fpath = OUT / fname
    words = []
    duration_ms = 0
    if fpath.exists() and fpath.stat().st_size > 2000:
        meta_path = OUT / f"v_{digest}.json"
        if meta_path.exists():
            meta = json.loads(meta_path.read_text())
            return fname, meta["duration_ms"], meta["words"]
    communicate = edge_tts.Communicate(shape(text), voice, rate=rate, pitch=pitch, boundary='WordBoundary')
    audio = bytearray()
    async for chunk in communicate.stream():
        if chunk["type"] == "audio":
            audio.extend(chunk["data"])
        elif chunk["type"] == "WordBoundary":
            start_ms = chunk["offset"] // 10000
            dur_ms = chunk["duration"] // 10000
            duration_ms = max(duration_ms, start_ms + dur_ms)
            # char index of this word in the line
            word = chunk["text"]
            idx = text.find(word, words[-1][0] + 1 if words else 0)
            words.append([max(idx, 0), start_ms])
    if len(audio) < 2000:
        raise RuntimeError(f"empty audio for: {text[:40]}")
    fpath.write_bytes(audio)
    if duration_ms == 0:
        duration_ms = int(len(text) * 85)
    (OUT / f"v_{digest}.json").write_text(
        json.dumps({"duration_ms": duration_ms, "words": words})
    )
    return fname, duration_ms, words


async def main():
    lines = collect()
    print(f"{len(lines)} lines")
    manifest = {}
    sem = asyncio.Semaphore(4)

    async def one(text, speaker):
        async with sem:
            for attempt in range(3):
                try:
                    fname, dur, words = await synth(text, speaker)
                    manifest[text] = {
                        "file": fname,
                        "duration_ms": dur,
                        "words": words,
                        "speaker": speaker,
                    }
                    print("ok", speaker, text[:34])
                    return
                except Exception as e:  # noqa: BLE001
                    print("retry", attempt, e)
                    await asyncio.sleep(2 * (attempt + 1))
            print("FAILED", text[:60])

    await asyncio.gather(*(one(t, s) for t, s in lines.items()))
    (OUT / "manifest.json").write_text(
        json.dumps(manifest, ensure_ascii=False, indent=1), encoding="utf-8"
    )
    total = sum(f.stat().st_size for f in OUT.glob("*.mp3"))
    print(f"manifest {len(manifest)}/{len(lines)} lines, {total/1024:.0f} KB")
    if len(manifest) < len(lines):
        sys.exit(1)


if __name__ == "__main__":
    asyncio.run(main())
