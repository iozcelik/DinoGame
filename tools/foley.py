"""Generate original short effects & seamless habitat ambience for Dino Keşif.

Optional regeneration only. Godot imports the resulting local Ogg files.
Requires Python 3, NumPy, SciPy and FFmpeg.
"""
from pathlib import Path
import subprocess
import numpy as np
from scipy.signal import butter, sosfilt

RATE = 22050
RNG = np.random.default_rng(403719)
ROOT = Path(__file__).resolve().parents[1] / "art" / "field"
ROOT.mkdir(exist_ok=True)


def seconds(time):
    return np.arange(round(RATE * time)) / RATE


def band(t, low, high):
    signal = RNG.standard_normal(len(t))
    filt = butter(3, [low, high], btype="bandpass", fs=RATE, output="sos")
    filtered = sosfilt(filt, signal)
    return filtered / filtered.std()


def sweep(t, start, rate):
    return np.sin(2 * np.pi * (start * t + rate * t**2 / 2))


def export(name, signal):
    signal = np.tanh(signal / (4.5 * signal.std())) * 0.86
    subprocess.run([
        "ffmpeg", "-v", "error", "-y", "-f", "f32le", "-ar", str(RATE),
        "-ac", "1", "-i", "-", "-c:a", "libvorbis", "-q:a", "3",
        str(ROOT / (name + ".ogg")),
    ], input=signal.astype("<f4").tobytes(), check=True)


def short_effects():
    time = seconds(0.41)
    attack = np.clip(time / 0.014, 0, 1)
    body = sweep(time, 123, -152) * np.exp(-time * 23)
    soil = band(time, 97, 342) * np.exp(-time * 19)
    grit = band(time, 2050, 4500) * np.exp(-time * 36)
    export("foot", (body + 0.35 * soil + 0.39 * grit) * attack)
    time = seconds(0.78)
    feathers = band(time, 150, 1010) + 0.26 * band(time, 1150, 3460)
    export("wing", feathers * np.sin(np.pi * time / 0.78)**3)
    time = seconds(0.42)
    current = band(time, 169, 589) * np.sin(np.pi * time / 0.42)**2
    for start in [0.092, 0.173, 0.282]:
        dt = np.maximum(0, time - start)
        current += 1.6 * sweep(dt, 388 + 1550 * start, 2930) * np.exp(-dt * 37)
    export("fin", current)


def sniff():
    # Two gentle intakes of air and a quiet low exhalation.
    time = seconds(1.44)
    air = band(time, 320, 1350) + 0.23 * band(time, 1650, 3600)
    breath = np.exp(-((time - .192) / .094)**2)
    breath += .94 * np.exp(-((time - .516) / .117)**2)
    exhale = band(time, 72, 235) + .25 * band(time, 270, 512)
    export("sniff", air * breath + exhale * np.exp(-((time - .928) / .238)**2))


def habitats():
    time = seconds(13.0)
    water = band(time, 390, 3800) * 0.27
    wind = band(time, 125, 585) * (1 + 0.29 * np.sin(time) + 0.13 * np.sin(3.8 * time))
    forest = 0.35 * wind + water
    coast = 0.65 * wind + water * (2 + 1.42 * np.sin(1.45 * time))
    deep = band(time, 75, 289) * (0.89 + 0.11 * np.sin(2.8 * time))
    for i in range(43):
        t = seconds(0.228)
        t0 = int(RNG.uniform(0.27, 12.65) * RATE)
        if i < 10:
            bird = sweep(t, RNG.uniform(1520, 2190), RNG.uniform(2800, 5700))
            forest[t0:t0+len(t)] += 0.8 * bird * np.sin(t * np.pi / 0.228)**3
        drop = sweep(t, RNG.uniform(288, 940), RNG.uniform(1750, 3100))
        deep[t0:t0+len(t)] += 1.83 * drop * np.exp(-t*41)
    for name, signal in [("forest", forest), ("high", wind), ("coast", coast), ("deep", deep)]:
        fade = np.linspace(0, np.pi / 2, RATE)
        signal[:RATE] = signal[-RATE:]*np.cos(fade) + signal[:RATE]*np.sin(fade)
        export(name, signal[:-RATE])


def play_effects():
    """One-shot field sounds. Isolated seed keeps past ambience stable."""
    global RNG
    RNG = np.random.default_rng(460017)
    time = seconds(.61)
    # A low, airy call with a soft onset and a short descending tail.
    air = np.sin(np.pi*time/.61)**1.65
    call = band(time, 100, 415)*.29
    for overtone, gain in [(1, .61), (2, .49), (3, .28), (5, .17)]:
        call += gain*sweep(time, 207*overtone, -157*overtone)
    export("call", air*call)
    export("swoosh", air*(band(time, 164, 703) + .34*band(time, 975, 2440)))
    export("crunch", np.exp(-14*time)*band(time, 130, 927)
           + .29*np.exp(-7*time)*band(time, 1407, 3658)
           + .22*sweep(time, 1790, -660)*np.exp(-8*time))
    for key in ("munch", "sip"):
        sound = np.zeros(len(seconds(1.76)))
        for i in range(3):
            part = seconds(.302)
            offset = int(RATE*(.277 + .426*i))
            if key == "sip":
                signal = sweep(part, 324+64*i, 981) + .54*band(part, 339, 1321)
            else:
                signal = band(part, 242, 667)+.5*band(part, 1275, 2781)
            sound[offset:offset+len(part)] = signal*np.exp(-13*part)*np.minimum(1., part*63)
        export(key, sound)


def expedition_effects():
    """Original creature replies, short interaction sounds and looping weather."""
    global RNG
    RNG = np.random.default_rng(601108)
    # Air, throat resonance and a falling pitch. These are imaginative calls,
    # not reconstructions of the sounds prehistoric animals actually made.
    for i, (pitch, span, wobble) in enumerate([
            (129., .8, 3.), (512., .5, 9.), (362., .54, 5.),
            (154., .7, 4.), (194., .69, 8.), (237., .64, 3.),
            (177., .72, 5.), (273., .7, 6.), (319., .45, 4.)]):
        t = seconds(span)
        u = t / span
        note = (1.15 - .39*u + .085*np.sin(u*8.5) + .031*np.sin(t*2*np.pi*wobble))
        phase = np.cumsum(note)*pitch*2*np.pi/RATE
        breath = band(t, pitch*.64, pitch*2.78)
        throat = np.sin(phase) + .42*np.sin(phase*2.) + .16*np.sin(phase*3.)
        if i in (1, 4, 8):
            throat *= .68 + .32*np.cos(4*np.pi*u)
        export(f"reply{i}", (throat + .22*breath) * np.sin(np.pi*u)**1.3)
    t = seconds(.27)
    export("camera", band(t, 301, 3136) * (
        np.exp(-t*58) + .56*np.exp(-np.abs(t-.101)*63)))
    export("sweep", (band(t, 700, 4020) + .7*band(t, 118, 672)) * np.sin(t*np.pi/.27)**2)
    t = seconds(9.)
    rain = .42*band(t, 322, 1420) + .63*band(t, 1233, 6114)
    stream = band(t, 78, 524) * (.87+.178*np.sin(t*2.14)) + .28*band(t, 544, 1928)
    for i in range(284):
        p = int(RNG.uniform(.09, 8.89)*RATE)
        x = seconds(.063)
        rain[p:p+len(x)] += sweep(x, RNG.uniform(600., 3033.), 1281.)*np.exp(-x*138)*2.
        if i % 5 == 0:
            stream[p:p+len(x)] += sweep(x, RNG.uniform(490., 1345.), 2533.)*np.exp(-x*55)*1.21
    for name, samples in [("rain", rain), ("stream", stream)]:
        fade = np.linspace(0, np.pi / 2, RATE)
        samples[:RATE] = samples[-RATE:]*np.cos(fade) + samples[:RATE]*np.sin(fade)
        export(name, samples[:-RATE])


def new_calls():
    """Fictional contact calls. Keep the first nine recordings unchanged."""
    global RNG
    # Adult size and body plan guide pitch and air noise. The three entries
    # in each tuple are fundamental frequency, length and number of pulses.
    sounds = [
        (160, .73, 1), (184, .70, 2), (130, .86, 2), (187, .71, 1),
        (136, .93, 1), (303, .62, 2), (201, .67, 1), (153, .81, 2), (204, .90, 3),
        (425, .58, 3), (364, .69, 2), (642, .46, 2), (517, .46, 3), (371, .63, 2),
        (279, .62, 3), (214, .75, 1), (573, .47, 2), (406, .58, 2),
        (124, .89, 2), (133, .92, 1), (176, .83, 2), (111, .96, 1),
        (152, .85, 1), (128, .92, 3), (161, .67, 1),
        (227, .68, 2), (243, .61, 1), (153, .62, 3), (169, .83, 1),
        (192, .77, 2), (185, .79, 1), (224, .64, 2),
        (169, .89, 2), (195, .77, 2), (318, .65, 3), (175, .63, 2),
        (181, .92, 1), (346, .57, 2), (234, .79, 2), (215, .88, 2),
        (276, .84, 1), (219, .68, 2), (286, .91, 2), (257, .65, 3), (308, .59, 2)
    ]
    for i, (hz, span, beats) in enumerate(sounds, 9):
        RNG = np.random.default_rng(705432 + i)
        t = seconds(span)
        u = t / span
        drift = np.sin(2 * np.pi * (beats * u + .23 * u**2))
        sound = (1.12 - .27*u + .09*drift + .03*np.sin(t*(24 + i)))
        phase = sound.cumsum() * hz * 2 * np.pi / RATE
        noise = band(t, hz*.77, hz*3.64)
        voice = np.sin(phase) + .39*np.sin(2*phase + u) + .12*np.sin(3*phase)
        env = np.sin(np.pi*u)**1.21 * (.27 + .73 * np.sin(np.pi*beats*u)**2)
        export(f"reply{i}", (voice + noise * (.21 if hz < 300 else .1)) * env)


if __name__ == "__main__":
    short_effects()
    habitats()
    sniff()
    play_effects()
    expedition_effects()
    new_calls()
