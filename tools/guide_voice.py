"""Render the offline Turkish game and Diopedia narration.

Use the Supertonic 3 sherpa-onnx archive specified in docs/diopedia.md.
Only the finished Vorbis clips are needed by the game. Neither inference
nor recording takes place on the child's device.
"""

import argparse
import json
import os
from pathlib import Path
import subprocess
import tempfile

import numpy as np
import sherpa_onnx as sh

ROOT = Path(__file__).resolve().parents[1]
PLACE = {
    "ABD": "Amerika Birleşik Devletleri'nde", "İngiltere": "İngiltere'de",
    "Hollanda": "Hollanda'da", "Kanada": "Kanada'da", "Arjantin": "Arjantin'de",
    "Fas": "Fas'ta", "Çin": "Çin'de", "Moğolistan": "Moğolistan'da", "Almanya": "Almanya'da",
    "Tanzanya": "Tanzanya'da", "Belçika": "Belçika'da", "Nijer": "Nijer'de",
}
DIET = {
    "Yapraklar": "Yapraklarla beslenirdi.", "Balıklar": "Balık yerdi.",
    "Et": "Etle beslenirdi.", "Bitkiler": "Bitkilerle beslenirdi.",
    "Deniz canlıları": "Deniz canlılarıyla beslenirdi.",
    "Balık ve et": "Balık ve et yerdi.", "Küçük hayvanlar": "Küçük hayvanlarla beslenirdi.",
    "Karışık olabilir": "Hem bitkilerle hem de küçük hayvanlarla beslenmiş olabilir.",
    "Belki bitkiler": "Bitkilerle beslenmiş olabilir.",
}
ONES = ["", "bir", "iki", "üç", "dört", "beş", "altı", "yedi", "sekiz", "dokuz"]
TENS = ["", "on", "yirmi", "otuz", "kırk", "elli", "altmış", "yetmiş", "seksen", "doksan"]


def number(n):
    """Use words to avoid reading digits, decimal separators or country initials in English."""
    n = int(n)
    hundreds = ("", "yüz", "iki yüz")[n // 100]
    return " ".join(w for w in [hundreds, TENS[n // 10 % 10], ONES[n % 10]] if w)


def distance(meters):
    if meters == .8:
        return "seksen santimetre"
    if meters == 1.8:
        return "bir metre seksen santimetre"
    assert meters % 1 in (0., .5)
    return number(meters) + (" buçuk metre" if meters % 1 else " metre")


RATE = 44100
GUIDE, COACH = 7, 1
QUICK = {"attack", "defense", "relax", "one", "two", "three", "four", "five", "six", "seven"}
# The first take repeated the first syllable of "yuvalar". The short clue
# and the first sentence on the page must use the same corrected take.
TAKES = {("animal52", 0): 1, ("bilgi52", 0): 1}


def scripts(cards, i):
    row = cards[i]

    def speak(text):
        for card in cards:
            text = text.replace(card["genus"], card["spoken"])
        return (text.replace("T. rex", "Tireks").replace("“", "").replace("”", "")
                .replace("’", "'"))

    name = row["spoken"]
    lead = [f"İşte {name}!", f"{name}.", f"Bu, {name}.", f"{name}!"][i % 4]
    clue = f'{lead} {speak(row["clue"])}'
    about = speak(row["note"])
    date = number(row["mya"])
    era = row["period"][0].lower() + row["period"][1:]
    when = f'Bundan yaklaşık {date} milyon yıl önce, {era} döneminde yaşadı.'
    if i % 3 == 2:
        when = f'{date.capitalize()} milyon yıl kadar önce, {era} döneminde yaşadı.'
    meters = distance(row["meters"])
    if row["genus"] == "Pteranodon":
        size = f'Kanat açıklığı {meters} kadardı. Balıkla beslenirdi.'
    elif row["food"] in ("Karışık olabilir", "Belki bitkiler"):
        size = f'Yaklaşık {meters} uzunluğundaydı. {DIET[row["food"]]}'
    else:
        food = DIET[row["food"]]
        size = f'{meters.capitalize()} kadar uzundu ve {food[0].lower()}{food[1:]}'
    place = f'Fosilleri {PLACE[row["place"]]} bulundu.'
    # Keep units, names and sentences intact. A short breath between ideas
    # helps a child follow the numbers without stretching individual words.
    notes = [[when, size, place], [size, when, place], [size, place, when]]
    return clue, [clue, about, *notes[i % 3]]


def load_model(folder, threads):
    paths = ("duration_predictor.int8.onnx", "text_encoder.int8.onnx", "vector_estimator.int8.onnx",
             "vocoder.int8.onnx", "tts.json", "unicode_indexer.bin", "voice.bin")
    model = sh.OfflineTtsSupertonicModelConfig(*(str(folder / part) for part in paths))
    config = sh.OfflineTtsConfig(
        model=sh.OfflineTtsModelConfig(supertonic=model, num_threads=threads, provider="cpu"))
    if not config.validate():
        raise ValueError("Check the Supertonic 3 model directory")
    tts = sh.OfflineTts(config)
    if tts.num_speakers != 10 or tts.sample_rate != RATE:
        raise ValueError("Expected the 10 stock Supertonic 3 voices at 44.1 kHz")
    return tts


def render(tts, text, sid, quick, segment=0):
    config = sh.GenerationConfig()
    config.sid = sid
    config.num_steps = 12 if sid == GUIDE else 14
    config.speed = .95 if sid == GUIDE else 1.055
    config.extra = {"lang": "tr", "seed": str(70 + segment)}
    voice = tts.generate(text, config)
    data = np.asarray(voice.samples, dtype=np.float32)
    if not np.isfinite(data).all() or data.size < 6000 or abs(data).max() < .02:
        raise ValueError(f"Invalid signal for {text}")

    # Keep quiet consonants. The long leading silence in a stock utterance
    # would otherwise use up the first half of a short duel turn.
    active = np.flatnonzero(abs(data) > .004 * abs(data).max())
    start = max(0, active[0] - round(RATE * (.022 if quick else .060)))
    end = active[-1] + round(RATE * .104)
    data = data[start:end].copy()
    fade = np.linspace(0., 1., round(RATE * .006))
    data[:len(fade)] *= fade
    data[-len(fade):] *= fade[::-1]
    return data


def encode(parts, target):
    joined = [parts[0]]
    for part in parts[1:]:
        joined.extend([np.zeros(round(.211 * RATE), dtype=np.float32), part])
    speech = np.concatenate(joined)
    rms = np.sqrt(np.mean(speech ** 2))
    # A clean gain stage keeps natural variation within a phrase.
    speech *= min(.114 / rms, .876 / np.abs(speech).max())
    subprocess.run([
        "ffmpeg", "-loglevel", "error", "-y", "-f", "f32le", "-ar", str(RATE), "-ac", "1",
        "-i", "pipe:0", "-ar", "32000", "-c:a", "libvorbis", "-q:a", "3", str(target)
    ], input=speech.astype("<f4").tobytes(), check=True)
    return len(speech) / RATE


def plan(section, ids):
    recordings = {}
    if section in ("all", "game"):
        lines = json.loads((ROOT / "tools/narration.tr.json").read_text("utf-8"))
        for key, line in lines.items():
            guide = key.startswith(("dig", "fact", "site_", "species", "diopedia", "fossil"))
            recordings[key] = (GUIDE if guide else COACH, [line])
    if section == "game":
        return recordings
    with tempfile.TemporaryDirectory() as folder:
        data = Path(folder) / "guide.json"
        subprocess.run([os.environ.get("GODOT_BIN", "godot"), "--headless", "--script",
                        "tools/book_clips.gd", "--", str(data)], check=True, cwd=ROOT)
        cards = json.loads(data.read_text("utf-8"))
    for i in ids or range(len(cards)):
        if section in ("all", "book"):
            clue, story = scripts(cards, i)
            recordings[f"animal{i}"] = (GUIDE, [clue])
            recordings[f"bilgi{i}"] = (GUIDE, story)
        if section in ("all", "moves"):
            c = cards[i]
            recordings[f"skill{i}"] = (COACH, [c["use"]])
            recordings[f"hamle{i}"] = (GUIDE, [
                f'Özel gücün, {c["skill"]}!', c["use"],
                f'Saldırı hareketin, {c["attack"]}!', c["how"]
            ])
    return recordings


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("model", type=Path)
    parser.add_argument("--output", type=Path, default=ROOT / "art/voice")
    parser.add_argument("--ids", nargs="+", type=int, help="Only regenerate specific species")
    parser.add_argument("--section", choices=("all", "game", "book", "moves"), default="all")
    parser.add_argument("--only", nargs="+", help="Generate individual clips by filename stem")
    parser.add_argument("--threads", type=int, default=2)
    parser.add_argument("--manifest", type=Path, help="Write a proof-listening script")
    parser.add_argument("--resume", action="store_true", help="Skip clips already in the output folder")
    args = parser.parse_args()
    args.output.mkdir(parents=True, exist_ok=True)
    recordings = plan(args.section, args.ids)
    if args.ids and args.section == "all":
        recordings = {k: v for k, v in recordings.items() if k.startswith(("animal", "bilgi", "skill", "hamle"))}
    if args.only:
        recordings = {k: recordings[k] for k in args.only}
    if args.manifest:
        args.manifest.write_text(json.dumps(recordings, ensure_ascii=False, indent=2) + "\n", "utf-8")
    tts = load_model(args.model, args.threads)
    previous = None
    for key, (speaker, lines) in recordings.items():
        target = args.output / f"{key}.ogg"
        if args.resume and target.is_file():
            continue
        parts = []
        for n, text in enumerate(lines):
            # The quiz clue is the first sentence of the full card.
            take = TAKES.get((key, n), n)
            if previous is not None and previous[:3] == (speaker, take, text):
                part = previous[3]
            else:
                part = render(tts, text, speaker, key in QUICK, take)
                previous = (speaker, take, text, part)
            parts.append(part)
        seconds = encode(parts, target)
        print(f"{key} {seconds:.2f} s", flush=True)


if __name__ == "__main__":
    main()
