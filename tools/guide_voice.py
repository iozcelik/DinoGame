"""Optional offline build of the Turkish Diopedia read-aloud and clue clips.

Supply an unpacked vits-piper-tr_TR-fahrettin-medium-int8 directory.
The CC0 dataset and the voice software are not loaded by the game.
Requires sherpa-onnx 1.13.8, numpy, Godot 4 and ffmpeg. See docs/diopedia.md.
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
    "ABD": "Amerika Birleşik Devletlerinde", "İngiltere": "İngilterede",
    "Hollanda": "Hollandada", "Kanada": "Kanadada", "Arjantin": "Arjantinde",
    "Fas": "Fasta", "Çin": "Çinde", "Moğolistan": "Moğolistanda", "Almanya": "Almanyada",
    "Tanzanya": "Tanzanyada", "Belçika": "Belçikada", "Nijer": "Nijerde",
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


def scripts(cards, row):
    def speak(text):
        for card in cards:
            text = text.replace(card["genus"], card["spoken"])
        return text.replace("T. rex", "Tireks").replace("“", "").replace("”", "").replace("’", "")

    name = row["spoken"] + "."
    clue = speak(row["clue"])
    facts = speak(row["note"])
    when = f'{row["period"]} döneminde, yaklaşık {number(row["mya"])} milyon yıl önce yaşadı.'
    label = "Kanat açıklığı" if row["genus"] == "Pteranodon" else "Uzunluğu"
    size = f'{label} yaklaşık {distance(row["meters"])}.'
    place = f'Fosilleri {PLACE[row["place"]]} bulundu.'
    return (name, clue), (facts, when, size, DIET[row["food"]], place)


def render(tts, text):
    voice = tts.generate(text, sid=0, speed=.863)
    if voice.sample_rate != 22050 or len(voice.samples) < 3000:
        raise ValueError(f"Could not speak {text}")
    samples = np.asarray(voice.samples, dtype=np.float32)
    if not np.isfinite(samples).all() or np.abs(samples).max() < .025:
        raise ValueError(f"Invalid signal for {text}")
    return samples


def encode(parts, target):
    # Keep a short gap between the name, the observation and the numbers.
    gap = np.zeros(round(.165 * 22050), dtype=np.float32)
    audio = np.concatenate([p for part in parts for p in (part, gap)])
    gain = min(.161 / np.sqrt(np.mean(audio**2)), 2.1)
    output = np.tanh(audio * gain) * .97
    subprocess.run([
        "ffmpeg", "-loglevel", "error", "-y", "-f", "f32le", "-ar", "22050", "-ac", "1",
        "-i", "pipe:0", "-c:a", "libvorbis", "-q:a", "2", str(target)
    ], input=output.astype("<f4").tobytes(), check=True)
    return len(output) / 22050


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("model", type=Path)
    parser.add_argument("--output", type=Path, default=ROOT / "art/voice")
    parser.add_argument("--ids", nargs="+", type=int, help="Only regenerate specific cards")
    args = parser.parse_args()
    args.output.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory() as folder:
        data = Path(folder) / "guide.json"
        subprocess.run([os.environ.get("GODOT_BIN", "godot"), "--headless", "--script",
                        "tools/book_clips.gd", "--", str(data)], check=True, cwd=ROOT)
        cards = json.loads(data.read_text("utf-8"))
    model = args.model
    if "License: CC0" not in (model / "MODEL_CARD").read_text("utf-8"):
        raise ValueError("Use the Fahrettin voice with a CC0 source dataset")
    vits = sh.OfflineTtsVitsModelConfig(
        model=str(model / "tr_TR-fahrettin-medium.onnx"), tokens=str(model / "tokens.txt"),
        data_dir=str(model / "espeak-ng-data"), noise_scale=.495, noise_scale_w=.61,
    )
    config = sh.OfflineTtsConfig(
        model=sh.OfflineTtsModelConfig(vits=vits, num_threads=1, provider="cpu"),
        max_num_sentences=1,
    )
    if not config.validate():
        raise ValueError("Check the model directory")
    tts = sh.OfflineTts(config)
    if not args.ids:
        welcome = ["Diyopedia.", "Merak ettiğin canlıya dokun.",
                   "Parmağınla çevirebilir, öyküsünü dinleyebilirsin."]
        encode([render(tts, line) for line in welcome], args.output / "diopedia.ogg")
    saved = {}
    for i in args.ids or range(len(cards)):
        short, more = scripts(cards, cards[i])
        for line in short + more:
            if line not in saved:
                saved[line] = render(tts, line)
        for prefix, lines in (("animal", short), ("bilgi", short + more)):
            seconds = encode([saved[t] for t in lines], args.output / f"{prefix}{i}.ogg")
            print(f"{prefix}{i} {cards[i]['genus']} {seconds:.2f} s", flush=True)


if __name__ == "__main__":
    main()
