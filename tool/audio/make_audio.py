"""Synthesizes every sound effect and the music loop for Jewel Pop-In.

Pure Python (no numpy), deterministic, so the audio is reproducible and
license-free. Writes WAV to a temp dir and encodes OGG Vorbis with ffmpeg.

Usage: python3 tool/audio/make_audio.py   (from the repo root)
"""
import math
import os
import random
import struct
import subprocess
import tempfile
import wave

SR = 44100
OUT = os.path.join(os.path.dirname(__file__), '..', '..', 'assets', 'audio')
rng = random.Random(7)


def silence(sec):
    return [0.0] * int(SR * sec)


def mix(dst, src, at=0.0, gain=1.0):
    i0 = int(at * SR)
    need = i0 + len(src)
    if need > len(dst):
        dst.extend([0.0] * (need - len(dst)))
    for i, v in enumerate(src):
        dst[i0 + i] += v * gain
    return dst


def env(n, attack, decay_tau):
    a = max(1, int(attack * SR))
    return [(i / a if i < a else 1.0) * math.exp(-(i / SR) / decay_tau) for i in range(n)]


def tone(freq, sec, partials=((1, 1.0),), attack=0.003, tau=0.15, glide=0.0):
    n = int(sec * SR)
    e = env(n, attack, tau)
    out = []
    phase = [0.0] * len(partials)
    for i in range(n):
        f = freq * (1 + glide * i / n)
        s = 0.0
        for k, (mult, amp) in enumerate(partials):
            phase[k] += 2 * math.pi * f * mult / SR
            s += amp * math.sin(phase[k])
        out.append(s * e[i])
    return out


def noise(sec, tau, lowpass=0.2):
    n = int(sec * SR)
    e = env(n, 0.001, tau)
    out, y = [], 0.0
    for i in range(n):
        y += lowpass * (rng.uniform(-1, 1) - y)  # one-pole low-pass
        out.append(y * e[i])
    return out


def note(name):
    names = {'C': -9, 'D': -7, 'E': -5, 'F': -4, 'G': -2, 'A': 0, 'B': 2}
    semis = names[name[0]] + (1 if '#' in name else 0)
    octave = int(name[-1])
    return 440.0 * 2 ** ((semis + 12 * (octave - 4)) / 12)


GLASS = ((1, 1.0), (2.76, 0.45), (5.4, 0.2), (8.9, 0.08))
BELL = ((1, 1.0), (2.0, 0.35), (3.0, 0.15), (4.2, 0.08))


def write(name, samples, peak=0.85):
    m = max(1e-9, max(abs(v) for v in samples))
    data = b''.join(struct.pack('<h', int(max(-1, min(1, v / m * peak)) * 32767)) for v in samples)
    with tempfile.TemporaryDirectory() as tmp:
        wav = os.path.join(tmp, name + '.wav')
        with wave.open(wav, 'wb') as w:
            w.setnchannels(1)
            w.setsampwidth(2)
            w.setframerate(SR)
            w.writeframes(data)
        subprocess.run(
            ['ffmpeg', '-loglevel', 'error', '-y', '-i', wav, '-c:a', 'libvorbis', '-q:a', '4',
             os.path.join(OUT, name + '.ogg')],
            check=True,
        )


def main():
    os.makedirs(OUT, exist_ok=True)

    # Tap on a gem that heads for the bracket: soft wooden clack.
    write('to_tray', mix(tone(330, 0.12, ((1, 1), (2.3, 0.3)), tau=0.03), noise(0.05, 0.01, 0.5), gain=0.3))

    # Gem lands home: glassy clink. Five pitches up a pentatonic scale so a
    # chain of direct moves climbs like a combo.
    for i, n in enumerate(['E6', 'G6', 'A6', 'C7', 'D7', 'E7', 'G7']):
        write(f'land_{i + 1}', tone(note(n), 0.35, GLASS, tau=0.09))

    # Region sorted: quick rising bell arpeggio.
    s = silence(0.7)
    for k, n in enumerate(['C6', 'E6', 'G6', 'C7']):
        mix(s, tone(note(n), 0.5, BELL, tau=0.18), at=k * 0.06, gain=0.8)
    write('sorted', s)

    # Stone crack and break.
    write('crack', mix(noise(0.25, 0.05, 0.35), tone(110, 0.2, ((1, 1),), tau=0.05), gain=0.6))
    s = mix(noise(0.7, 0.18, 0.25), tone(80, 0.5, ((1, 1), (1.5, 0.4)), tau=0.15, glide=-0.4), gain=0.8)
    for k in range(6):
        mix(s, noise(0.08, 0.02, 0.6), at=0.05 + k * 0.07 + rng.uniform(0, 0.03), gain=0.4)
    write('stone_break', s)

    # Crush pops for the end-of-level cascade (pitch-dropping bubble + fizz).
    for i, f in enumerate([900, 1100, 1350]):
        write(f'crush_{i + 1}', mix(tone(f, 0.18, ((1, 1), (2, 0.3)), tau=0.05, glide=-0.55),
                                    noise(0.12, 0.03, 0.7), gain=0.35))

    # Refused tap: short low buzz.
    write('refuse', tone(150, 0.14, ((1, 1), (3, 0.3), (5, 0.15)), tau=0.06))

    # UI click.
    write('button', tone(1200, 0.06, ((1, 1), (2, 0.2)), tau=0.015))

    # Danger heartbeat (lub-dub).
    s = silence(0.6)
    mix(s, tone(62, 0.25, ((1, 1), (2, 0.3)), tau=0.07))
    mix(s, tone(55, 0.25, ((1, 1), (2, 0.3)), tau=0.07), at=0.18, gain=0.8)
    write('heartbeat', s)

    # Win fanfare: arpeggio into a held major chord with sparkle.
    s = silence(2.4)
    for k, n in enumerate(['C5', 'E5', 'G5', 'C6']):
        mix(s, tone(note(n), 0.5, BELL, tau=0.2), at=k * 0.11, gain=0.7)
    for n in ['C5', 'E5', 'G5', 'C6', 'E6']:
        mix(s, tone(note(n), 1.8, ((1, 1), (2, 0.25), (3, 0.1)), attack=0.02, tau=0.7), at=0.48, gain=0.35)
    for k in range(10):
        mix(s, tone(note('C7') * (1 + 0.5 * rng.random()), 0.3, GLASS, tau=0.06), at=0.5 + k * 0.12, gain=0.25)
    write('win', s)

    # Lose: three falling notes.
    s = silence(1.4)
    for k, n in enumerate(['E5', 'C5', 'A4']):
        mix(s, tone(note(n), 0.7, ((1, 1), (2, 0.3)), attack=0.01, tau=0.3), at=k * 0.28, gain=0.7)
    write('lose', s)

    # Danger sting: two rising alarm pulses over a low swell, played once
    # as moves or the tray run low (the heartbeat keeps the tension after).
    s = silence(1.1)
    mix(s, tone(55, 1.0, ((1, 1), (2, 0.4)), attack=0.25, tau=0.9, glide=0.3), gain=0.5)
    for k, n in enumerate(['A4', 'D5']):
        mix(s, tone(note(n), 0.32, ((1, 1), (3, 0.35), (5, 0.15)), attack=0.01, tau=0.14, glide=0.08),
            at=0.12 + k * 0.3, gain=0.55)
    write('danger', s)

    # Combo rise: a fast shimmer that climbs an octave, under the big
    # combo words (Brilliant!, Dazzling!...).
    s = silence(0.9)
    for k in range(12):
        f = note('C6') * (2 ** (k / 12))
        mix(s, tone(f, 0.25, GLASS, tau=0.07), at=k * 0.035, gain=0.32)
    mix(s, noise(0.6, 0.18, 0.85), at=0.0, gain=0.12)
    write('combo_rise', s)

    # Level start: bright two-note chime.
    s = silence(0.8)
    for k, n in enumerate(['G5', 'D6']):
        mix(s, tone(note(n), 0.6, BELL, tau=0.22), at=k * 0.09, gain=0.6)
    write('start', s)

    # Music: 8 bars at 96 bpm, C - Am - F - G twice. Soft pad + plucked
    # pentatonic arpeggio + light kick. Exactly bar-aligned so it loops.
    bpm, bars = 96, 8
    beat = 60 / bpm
    total = bars * 4 * beat
    s = [0.0] * int(total * SR)
    chords = [['C4', 'E4', 'G4'], ['A3', 'C4', 'E4'], ['F3', 'A3', 'C4'], ['G3', 'B3', 'D4']] * 2
    for b, ch in enumerate(chords):
        t0 = b * 4 * beat
        for n in ch:
            mix(s, tone(note(n), 4 * beat, ((1, 1), (2, 0.15), (3, 0.05)), attack=0.4, tau=3.0), at=t0, gain=0.10)
        arp = ch + [ch[1].replace('3', '4').replace('4', '5', 1)]
        for k in range(8):
            n = arp[k % len(arp)]
            f = note(n) * 2
            mix(s, tone(f, 0.5, BELL, tau=0.16), at=t0 + k * beat / 2, gain=0.09 if k % 2 else 0.12)
        for k in range(4):
            mix(s, tone(70, 0.2, ((1, 1),), tau=0.06, glide=-0.5), at=t0 + k * beat, gain=0.18)
    s = s[: int(total * SR)]
    write('music', s, peak=0.6)


if __name__ == '__main__':
    main()
