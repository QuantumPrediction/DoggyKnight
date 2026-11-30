"""The Golden Knight, six chamber suites.

Pitch names use scientific pitch (C4 = MIDI 60). Durations are in eighths,
including in compound meters. An omitted duration is one eighth; "_" is a rest.
Each lettered phrase has four bars. Each performance row names a phrase, its
soloist, the orchestration density (1–4) and its dynamic. Pulse patterns index
chord tones; slash chords give the bass player an independent inversion.
"""
from dataclasses import dataclass


@dataclass(frozen=True)
class Phrase:
    chords: str
    tune: str
    answer: str = ""


@dataclass(frozen=True)
class Cue:
    title: str
    tonality: str
    meter: str
    bpm: int                 # Quarter-note tempo, also in 6/8 and 7/8.
    grouping: tuple          # Metrical accents measured in eighth notes.
    palette: tuple           # Bass, plucked motion, inner strings/winds, answering voice.
    bass_line: str           # onset:chord-tone:length
    pulse: str               # onset:chord-tone:length
    alternate: str
    percussion: str          # Instrument at an eighth-note onset, @gain.
    phrases: dict
    form: str                # phrase:performer:density:dynamic
    room: float              # Decay of this ensemble's shared space in seconds.


# The flautist climbs through a D-major arpeggio; the violin takes the answer as
# the harp rocks across two dotted pulses. At the bridge the guardian's low,
# dotted horn call interrupts short bowed replies, with the opening held back.
MEADOW = Cue(
    "小徑上的金色腳印", "D major", "6/8", 90, (3, 3),
    ("cello", "harp", "viola", "clarinet"),
    "0:0:2.4 3:2:1.3", "0:0:1.6 2:2:1 3:1:1.4 5:3:1", "0:0:1.3 1:2:1 2:3:1 4:1:1.5",
    "frame:0@.72 shaker:2@.42 frame:3@.48 rim:5@.45",
    {
        "A": Phrase("Dadd9 G/B Em7 A", "_ A4 D5:2 F#5 E5 | B5:2 A5 G5:2 D5 | E5:2 G5 F#5 E5 B4 | C#5:3 A4:2"),
        "a": Phrase("D/F# Gadd9 Em7 A7", "D5:3 E5 F#5 A5 | G5:2 D5 B4:2 D5 | E5:2 B4 G4 B4 D5 | C#5:2 E5 A4:3"),
        "B": Phrase("Bm7 F#m/A Gmaj7 D/A", "F#4:2 A4 B4:2 D5 | C#5:2 A4 E5:2 C#5 | B4:3 _ A4 B4 | A4:4 _ F#4",
                    "_:3 D4:2 F#4 | E4:3 _:3 | _:2 D4 G4:2 F#4 | E4:2 D4:3"),
        "b": Phrase("Em7 Bm/D G A7", "G4:2 B4 D5:3 | F#5:2 D5 B4:3 | A4 B4 D5 G5:2 E5 | E5:2 C#5 A4:3"),
        "C": Phrase("G6 D/F# Em7 Asus4", "B4:4 _ A4 | A4:3 F#4:2 _ | G4:2 E4:2 B3:2 | D4:4 E4"),
        "Z": Phrase("D/F# G6 Em7 A7", "F#5:2 A5 D6:2 A5 | G5:2 E5 D5:3 | B4 D5 E5 G5 F#5 E5 | C#5:3 B4:2 A4"),
    },
    "A:flute:2:.88 a:flute:2:.91 B:violin:3:.88 b:violin:3:.94 C:clarinet:1:.69 C:flute:2:.77 A:flute:4:.98 Z:violin:4:.96", .72)

BRIDGE = Cue(
    "空盔甲的三聲叩問", "D minor", "4/4", 113, (3, 3, 2),
    ("cello", "pizz", "horn", "bassoon"),
    "0:0:2.6 3:0:1.3 6:2:1.2", "0:0:1.1 3:2:1 4.5:1:.8 6:0:1", "0:0:1 2.5:2:1 4:3:1 6:1:1 7:2:.7",
    "timpani:0@.9 rim:3@.7 frame:4.5@.43 timpani:6@.6 snare:7@.45",
    {
        "A": Phrase("Dm Dm/C Bb A5", "D4:3 _ A3:2 D4:2 | F4:2 E4 D4:3 _:2 | Bb3:3 D4 F4:2 C4:2 | E4:5 _ A3:2"),
        "a": Phrase("Dm F/C Gm/Bb A7", "D4:2 F4 A4:3 G4:2 | F4:3 C4 F4:2 E4:2 | D4:2 Bb3 D4:2 G4:3 | C#4:4 E4:2 A3:2"),
        "B": Phrase("Bbmaj7 C Dm Am/C", "F4:2 _ A4 C5:3 A4 | G4:2 E4 G4:2 C5:3 | A4:3 F4 D4:2 A4:2 | G4 E4:2 C4:2 _:3",
                    "D3:4 F3:2 _:2 | _:2 C3:2 E3:3 | F3:4 _:2 D3:2 | E3:4 G3:2"),
        "b": Phrase("Gm F/A Bb A7", "Bb4:3 A4 G4:4 | A4 C5:2 A4 F4:4 | D5:2 Bb4 G4 F4:3 D4 | C#4:4 _:2 A3:2"),
        "C": Phrase("D5 Eb/D Dm A/C#", "D3:4 _:3 A2 | Eb3:3 G3:2 F3:2 _ | D3:3 A3:2 F3:3 | E3:4 C#3:2 _:2"),
        "Z": Phrase("Bb Gm/D A7 Asus4", "Bb3:2 F4 Bb4:3 A4:2 | G4:3 D4 Bb3:2 D4:2 | E4 A4:3 G4 E4:3 | D4:4 A3:2 _:2"),
    },
    "A:horn:2:.83 a:cello:3:.90 B:violin:3:.92 b:violin:4:.96 C:bassoon:1:.74 C:cello:3:.82 A:horn:4:1 Z:horn:4:.97", .90)

ROUND_TABLE = Cue(
    "橡木廳的行列", "F major", "4/4", 106, (2, 2, 2, 2),
    ("bassoon", "pizz", "viola", "horn"),
    "0:0:2.7 4:2:2.3", "1:1:1.25 3:2:.85 5:1:1.2 7:3:.8", "0:0:.8 1.5:2:1 3:3:1 5:2:1.2 7:1:.7",
    "frame:0@.7 rim:2@.62 shaker:3.5@.3 frame:4@.46 snare:6@.55",
    {
        "A": Phrase("F6 Bb6/F Gm7 C7", "C4 F4:2 A4 C5:3 A4 | D5:2 Bb4 F4:2 _ G4 A4 | Bb4:3 A4 G4 D4:2 _ | E4 G4:2 E4 C4:3 _"),
        "a": Phrase("F/A Dm7 Bbmaj7 C", "F4:2 A4 C5:2 D5:3 | F5:2 E5 D5 A4:3 _ | Bb4:2 D5 F5:2 D5:2 Bb4 | G4:3 E4 C4:3 _"),
        "B": Phrase("Am7 Dm Gm C/E", "C5:3 E5 D5:2 C5:2 | A4:3 F4 A4:3 _ | G4:2 D5 Bb4:3 A4 G4 | G4:3 E4 C4:3 _",
                    "_:3 C4 E4:3 _ | F4:4 _:4 | _:2 Bb3 D4:3 F4:2 | E4:4 C4:2"),
        "b": Phrase("Bb F/A Gm7 C7", "Bb4 D5:2 Bb4 F4:3 _ | C5:3 A4 C5:2 F5:2 | D5:2 C5 Bb4 G4:2 D4:2 | E4:4 G4:2 _:2"),
        "C": Phrase("Dm7 Am/C Bbmaj7 Csus4", "A3:3 D4 F4:3 _ | E4:2 C4 A3:4 _ | D4:3 F4 Bb3:3 C4 | F4:2 D4:2 C4:4"),
        "Z": Phrase("F/A Bb6 Gm7 C7", "C5:2 F5 E5 C5:3 A4 | D5:3 F5 D5:2 Bb4:2 | G4:2 Bb4 D5 G5:2 F5:2 | E5:3 G4 C5:2 _:2"),
    },
    "A:oboe:2:.84 a:oboe:3:.87 C:horn:1:.78 B:violin:3:.9 b:violin:3:.94 C:horn:2:.82 A:oboe:4:.94 Z:violin:4:.97", .77)

GREEN_KNIGHT = Cue(
    "荊棘決鬥的迴旋", "G Dorian", "3/4", 94, (2, 2, 2),
    ("cello", "harp", "viola", "horn"),
    "0:0:1.5 4:2:.8", "1:2:.9 2:1:.8 3.5:3:.7 5:2:.7", "0:0:.8 2:2:1.4 4:1:1.4",
    "timpani:0@.67 snare:2@.6 rim:4@.56 shaker:5.5@.37",
    {
        "A": Phrase("Gm6 C/G Gm/D D7", "G4 Bb4 D5 _ C5 Bb4 | E5:2 D5 C5 G4:2 | G4 Bb4 D5 F5:2 D5 | C5:2 A4 F#4:3"),
        "a": Phrase("Gm Bb/F C/E D7", "G4:2 D5 Bb4 A4 G4 | F5:2 D5 C5 Bb4:2 | G4 C5 E5 G5:2 E5 | A4:2 F#4 D4:3"),
        "B": Phrase("Ebmaj7 Fsus4 Gm C", "Bb4:3 G4:2 D4 | C5:2 Bb4 F4:2 G4 | D5:3 Bb4 A4 G4 | E4:2 G4 C5:2 _"),
        "b": Phrase("Bb F/A C/G D7", "F5:2 Bb4 C5 D5:2 | C5:2 A4 G4 F4:2 | E4 G4 C5:2 E5 D5 | C5:2 F#4 D4:3"),
        "C": Phrase("Gm Dm/F C/E Eb", "G3:3 D4:2 _ | A3:2 D4 C4:3 | E3:3 G3 C4:2 | G3:2 Bb3:2 Eb4:2"),
        "Z": Phrase("Gm C/E D7 Gm/D", "G4 Bb4 D5 G5:2 F5 | E5:3 C5:2 G4 | A4 C5 D5 F#5:2 A4 | G4:3 D4:2 _"),
    },
    "A:violin:3:.91 a:violin:3:.94 B:oboe:2:.84 b:oboe:3:.9 C:cello:1:.78 C:bassoon:2:.82 A:violin:4:.98 Z:violin:4:1", .68)

LAKE = Cue(
    "霧面上的倒影", "A Dorian", "5/4", 102, (3, 3, 2, 2),
    ("cello", "harp", "viola", "flute"),
    "0:0:5.5 6:2:2.5", "0:0:2.4 2:2:2.8 4:3:2.4 6:1:2.6 9:2:1", "0:0:2 3:2:2.5 5:3:2 7:1:1.7 9:4:1",
    "water:0@.48 brush:3@.48 bell:6@.40 frame:8@.48",
    {
        "A": Phrase("Am9 D6/A Gmaj7 Em7", "_:2 E5:3 B4:2 C5:2 D5 | F#5:4 E5:2 A4:3 _ | B4:3 D5:2 A5:3 G5:2 | F#5 E5:4 B4:3 _:2"),
        "a": Phrase("Cmaj7 G/B D6/A Em7", "G5:3 E5:3 C5:2 B4:2 | D5:4 B4:2 A4:3 _ | F#4 A4:2 D5:4 E5:3 | B4:4 G4:2 E4:2 _:2"),
        "B": Phrase("D6 Fmaj7 Am7 Em", "A4:4 F#4:2 E4:3 D4 | A4:3 C5:2 F4:4 _ | E4:2 G4 B4:2 C5:3 A4:2 | G4:4 E4:3 _:3",
                    "_:5 D5:2 E5:3 | _:3 A5:3 G5:4 | _:5 E5:2 G5:3 | B4:5 _:5"),
        "b": Phrase("Gmaj7 D/F# Am9 Em7", "B4:3 A4:2 G4:3 D4:2 | A4:4 F#4:3 D4:3 | E4:3 B4:3 C5:2 A4:2 | G4:3 E4:4 _:3"),
        "C": Phrase("Am9 C/G D/F# Em7", "A4:5 _:2 E4:3 | G4:5 E4:3 _:2 | D4:4 A4:4 F#4:2 | G4:5 B4:3 _:2"),
        "Z": Phrase("Cmaj7 Em/B D6/A Asus2", "E5:2 G5:3 B5:2 A5:3 | G5:4 E5:2 B4:3 _ | F#5:3 E5:2 D5:3 A4:2 | B4:4 E5:3 _:3"),
    },
    "A:flute:2:.78 a:flute:2:.84 C:clarinet:1:.68 B:violin:2:.85 b:violin:3:.90 C:clarinet:2:.72 A:flute:3:.90 Z:flute:3:.88", 1.42)

MORGANA = Cue(
    "鏡塔裡的兩個名字", "E harmonic minor", "7/8", 103, (3, 2, 2),
    ("cello", "harp", "viola", "oboe"),
    "0:0:2.5 3:2:1 5:0:1.5", "0:0:1 1:2:.9 2:3:.8 3:1:1.2 5:2:1.3", "0:0:1.1 2:1:1.4 4:3:1 5.5:2:1",
    "water:0@.47 rim:3@.72 frame:5@.66 shaker:6@.42",
    {
        "A": Phrase("Em B7/D# Am/C B7", "E5:2 B4 D#5:2 E5 G5 | F#5:3 D#5:2 B4:2 | E5:2 C5 B4:2 A4 C5 | B4:3 F#4:2 D#5:2"),
        "a": Phrase("Em/G D/F# Cmaj7 B7", "E5:2 G5 B5:2 A5 G5 | F#5:2 A5 D5:3 _ | E5:3 C5:2 G4:2 | F#4 B4 D#5 F#5:2 E5 D#5"),
        "B": Phrase("Am Em/G F#dim B7", "C5:3 E5:2 A4:2 | B4:4 G4:2 _ | A4 C5:2 F#4:2 A4:2 | B4:2 F#4 D#4:4",
                    "A3:3 _:2 E4:2 | _:3 G3:2 B3:2 | C4:3 _:4 | D#4:3 F#3:4"),
        "b": Phrase("Cmaj7 Am6 Em/B B7", "G5:3 E5:2 C5:2 | F#5:2 E5 C5:2 A4:2 | E5:3 B4:2 G4:2 | D#5:3 F#5:2 A5:2"),
        "C": Phrase("Em/D Cmaj7 Am/E B7", "G4:4 E4:2 _ | C4:3 G4:2 E4:2 | A3:2 B3 C4:4 | D#4:5 _:2"),
        "Z": Phrase("Em/G Cmaj7 Am/E B7", "B4 E5 G5 B5:2 G5 E5 | G5:3 B5:2 E5:2 | C5:3 A4:2 E5:2 | F#5:2 D#5 B4:3 _"),
    },
    "A:oboe:2:.85 a:violin:3:.88 B:clarinet:2:.84 b:violin:3:.91 C:cello:1:.73 C:clarinet:3:.79 A:oboe:4:.96 Z:violin:4:.99", 1.18)

DROWNED = Cue(
    "里昂尼斯的潮鐘", "Bb major / G minor", "6/8", 91, (3, 3),
    ("bassoon", "harp", "cello", "clarinet"),
    "0:0:3.6 4:2:1", "0:0:1.6 2.5:2:1.1 4:1:1.2", "0:1:1.3 1.5:2:1.1 3:3:1.6 5:1:.8",
    "water:0@.65 rim:2.5@.49 brush:3@.61 water:5@.42",
    {
        "A": Phrase("Bbadd9 F/A Gm7 Ebmaj7", "_ F4 Bb4 D5:2 C5 | A4:3 F4 C5:2 | Bb4 G4:2 D4:2 F4 | G4:4 _:2"),
        "a": Phrase("Cm7 Bb/D Eb Fsus4", "_ G4 C5 Eb5:2 D5 | F5:2 D5 Bb4:3 | G4:2 Bb4 Eb5 D5 C5 | C5:2 Bb4 F4:3"),
        "B": Phrase("Gm Eb/Bb Cm7 D7", "D4:3 G4:2 F4 | Eb4:2 Bb3 G3:3 | G3:2 C4 Eb4:2 G4 | F#4:3 A4:2 _",
                    "_:3 Bb4 A4 G4 | Bb4:3 _:3 | _:2 G4 Bb4:3 | A4:3 F#4:2"),
        "b": Phrase("Ebmaj7 F Gm7 Bb/F", "Bb4:2 G4 D5:2 Bb4 | A4:2 C5 F5:3 | D5:3 Bb4 G4 F4 | Bb4:3 F4:2 _"),
        "C": Phrase("Gm7 F/A Ebmaj7 F", "D5:3 _ Bb4:2 | C5:4 A4:2 | G4:3 D5:2 _ | A4:2 F4:4"),
        "Z": Phrase("Eb Bb/D Cm7 F7", "G4 Bb4 Eb5 G5:2 F5 | D5:2 Bb4 F5:2 D5 | Eb5:3 G4 Bb4 C5 | A4:4 _ F4"),
    },
    "A:clarinet:2:.84 a:clarinet:2:.88 B:cello:2:.85 b:oboe:3:.91 C:bell:1:.65 C:flute:2:.77 A:clarinet:3:.92 Z:oboe:4:.94", 1.27)

KRAKEN = Cue(
    "八臂宮廷舞", "C minor", "4/4", 111, (3, 2, 3),
    ("bassoon", "pizz", "cello", "clarinet"),
    "0:0:1.4 2.5:2:.8 4:0:1 6:1:.8", "1:2:.75 3:1:.9 5.5:3:.9 7:2:.6", "0:0:.8 2:2:.75 3.5:3:1 5:1:.75 7:2:.65",
    "frame:0@.83 rim:2.5@.73 water:3.5@.56 frame:5@.63 rim:7@.75",
    {
        "A": Phrase("Cm Ab/C Bb G7", "C3:2 G3 _ Bb3:2 Ab3 G3 | Eb3:2 Ab3 C4:2 _ G3:2 | D3 F3 Bb3 _ F3:2 D3:2 | G3:3 _ B3 D4:2 _"),
        "a": Phrase("Cm/Eb Fm Ab G7", "Eb3:2 G3 C4:2 _ Bb3 G3 | F3 Ab3 C4 F4:2 C4:2 _ | Eb4:3 C4 Ab3:2 Eb3:2 | D3 G3 B3 D4:2 B3 G3 _"),
        "B": Phrase("Eb Bb/D Cm7 Gm", "Bb4:3 G4 F4 Eb4 G4 Bb4 | D5:2 Bb4 F4:2 _ D4:2 | G4:3 Bb4 C5:2 Eb5:2 | D5:2 Bb4 A4 G4:3 _"),
        "b": Phrase("Abmaj7 Fm Cm/G G7", "Eb5:2 C5 Ab4:2 C5 Eb5 _ | F5:3 Eb5 C5:2 Ab4:2 | G4 C5 Eb5 G5:2 Eb5:2 _ | F5 D5:2 B4:2 G4:2 _"),
        "C": Phrase("Cm Bb/C Ab/C G7", "C4:3 _:2 G4:2 _ | Bb4:2 F4:3 _:3 | Ab4:3 Eb4 C4:3 _ | D4:2 B3:2 G3:3 _"),
        "Z": Phrase("Fm Ab/C G7 Cm/G", "F3 Ab3 C4 F4:2 Eb4 C4 Ab3 | C4:2 Ab3 Eb4:3 C4:2 | D4:2 B3 G3 _ B3 D4 F4 | Eb4:2 C4 G3:3 _:2"),
    },
    "A:bassoon:2:.9 a:cello:3:.94 B:clarinet:2:.85 b:clarinet:3:.94 C:oboe:1:.74 A:bassoon:3:.9 a:cello:4:.95 Z:bassoon:4:.99", .80)

DRAGONS = Cue(
    "雪線上的兩道煙", "E minor / G major", "3/4", 86, (2, 2, 2),
    ("cello", "harp", "viola", "horn"),
    "0:0:3.6 4:2:1", "0:0:2.2 2:2:1.6 4:3:1.6", "0:0:1.6 1:2:1.4 3:1:1.6 5:3:.9",
    "brush:0@.6 bell:2@.38 frame:4@.52 shaker:5@.32",
    {
        "A": Phrase("Em9 Cmaj7 G/B D6", "B4:3 E5 F#5 G5 | E5:4 B4:2 | D5:3 G4 B4 D5 | A4:4 F#4:2"),
        "a": Phrase("Em Cmaj7 Dsus4 B7", "B4:2 E5 G5:2 A5 | B5:3 G5 E5 D5 | A5:2 G5 E5:2 D5 | D#5:3 B4:2 _"),
        "B": Phrase("G D/F# Cmaj7 Em/B", "G4:3 B4 D5:2 | A4:3 F#4 D4:2 | E4 G4 B4 E5:3 | G4:2 E4 B3:3",
                    "B3:4 D4:2 | _:2 A3 D4:3 | C4:3 _:3 | _:2 B3:2 E4:2"),
        "b": Phrase("Am7 G/B C6 B7", "C5:2 B4 A4:3 | D5:3 B4:2 G4 | E5:3 C5 A4 G4 | F#4:2 D#4 B3:3"),
        "C": Phrase("Cmaj7 G/B Am9 B7", "E4:3 B3:3 | D4:4 G3:2 | C4:3 E4:3 | D#4:3 F#4:2 _"),
        "Z": Phrase("Em/G Cadd9 D B7", "B4 E5 G5 B5:3 | G5:2 E5 D5:3 | A5:3 F#5 D5 A4 | D#5:3 B4:2 _"),
    },
    "A:flute:2:.78 a:bell:2:.74 B:horn:3:.88 b:horn:3:.92 C:cello:1:.72 C:clarinet:2:.77 A:flute:4:.93 Z:violin:4:.96", 1.34)

TWO_DRAGONS = Cue(
    "雙翼對歌", "B minor / D major", "6/8", 96, (3, 3),
    ("cello", "pizz", "viola", "horn"),
    "0:0:1.8 2:2:.6 3:0:1.5 5:1:.75", "0:0:.7 1:2:.7 2:3:.7 3:1:.8 4:2:.8 5:3:.7", "0:0:1.4 2:3:1.25 3.5:2:.8 5:1:.8",
    "timpani:0@.95 snare:2@.54 frame:3@.76 rim:4.5@.5 snare:5@.65",
    {
        "A": Phrase("Bm G D/A F#7", "B3:3 F#3 B3 D4 | G3:2 D4 G4:3 | A3:2 D4 F#4 E4 D4 | C#4:3 F#3:2 _",
                    "_:3 F#5:2 E5 | D5:2 B4:3 _ | _:2 A5:2 F#5:2 | E5:2 C#5:2 _:2"),
        "a": Phrase("Bm/D Em7 G F#7", "D4 F#4 B4 _ A4 F#4 | G4:2 E4 B3:3 | D4 G4 B4 D5:2 B4 | A#4:2 F#4 C#4:3"),
        "B": Phrase("D A/C# Bm Gmaj7", "F#5:3 A5 F#5 E5 | E5:2 C#5 A4:3 | D5 F#5 B5 A5:2 F#5 | G5:2 D5 B4:3",
                    "D4:3 _:3 | _:2 E4:2 A3:2 | B3:3 D4:2 _ | G3:3 D4:2 G4"),
        "b": Phrase("Em7 D/F# G F#7", "G5:3 B5 A5 G5 | F#5 D5 A4 F#4:3 | B4:2 D5 G5:2 D5 | C#5 A#4 F#4 C#5:2 _"),
        "C": Phrase("Bm A/C# D F#7", "D4:3 F#4:3 | E4:3 C#4:3 | A4:2 F#4 D4:3 | C#4:2 A#3 F#3:3"),
        "Z": Phrase("G Em7 F#7 Bm/F#", "G4 B4 D5 G5:2 F#5 | E5:2 B4 G4:3 | F#4 A#4 C#5 E5 C#5 A#4 | B4:3 F#4:2 _"),
    },
    "A:horn:3:.92 a:horn:3:.95 B:violin:3:.92 b:flute:3:.91 C:cello:1:.78 B:violin:4:.97 A:horn:4:1 Z:violin:4:1", 1.04)

CAMLAN = Cue(
    "旗影下的歸途", "C minor", "4/4", 90, (2, 2, 2, 2),
    ("cello", "pizz", "viola", "horn"),
    "0:0:3.2 4:0:1.5 6.5:2:.9", "0:0:1.3 3:2:.9 4:1:1.8 7:3:.8", "0:0:1.5 2:2:1.3 4.5:1:1.5 6:3:1",
    "frame:0@.72 brush:2@.46 snare:4@.63 rim:6.5@.43",
    {
        "A": Phrase("Cm Abmaj7 Eb/G Gsus4", "G3:4 C4:2 D4 Eb4 | C4:3 Bb3 G3:3 _ | Bb3:2 G3 Eb3:2 G3:3 | D4:3 C4 G3:3 _"),
        "a": Phrase("Cm/Eb Fm9 Ab G7", "G3:2 Eb4 D4 C4:3 G3 | Ab3:3 C4 F4:3 _ | Eb4:2 C4 Ab3:2 Bb3 C4 _ | B3:4 G3:2 _:2"),
        "B": Phrase("Eb Bb/D Abmaj7 Cm/G", "Bb4:3 G4 Eb4:2 G4 Bb4 | F4:3 D4 F4:4 | G4:2 C5 Bb4 Ab4:3 _ | G4:4 Eb4:3 _",
                    "_:4 Bb3:3 _ | _:2 F3:2 Bb3:3 _ | C4:4 _:4 | Eb4:2 C4:3 G3:3"),
        "b": Phrase("Fm7 Eb/G Ab G7", "Ab4:2 C5 Eb5 C5:3 Bb4 | Bb4:3 G4 Eb4:3 _ | C5:4 Ab4:2 F4:2 | G4:3 D4 B3:3 _"),
        "C": Phrase("Abmaj7 Gm Fm Gsus4", "Eb4:4 C4:2 _:2 | D4:4 Bb3:2 _:2 | C4:3 Ab3 F3:3 _ | G3:5 D4:2 _"),
        "Z": Phrase("Cm/Eb Fm7 Ab G7", "G4:3 C5:2 D5 Eb5 G5 | F5:3 Eb5 C5:3 _ | Eb5:4 C5:2 Ab4:2 | B4:3 G4 D4:2 _:2"),
    },
    "A:cello:2:.82 a:cello:2:.88 C:horn:1:.71 B:violin:3:.88 b:violin:3:.92 C:clarinet:2:.75 A:cello:3:.92 Z:violin:4:.96", 1.12)

AVALON = Cue(
    "阿瓦隆的誓約", "D minor, with a D major window", "4/4", 118, (3, 3, 2),
    ("cello", "pizz", "viola", "horn"),
    "0:0:2.3 3:2:1.4 5:0:1.2 7:2:.7", "0:0:.8 1.5:2:.8 3:1:.9 4:0:.8 6:3:.9 7:2:.7", "0:0:.9 2:2:1.2 4:1:1 5.5:3:1.2 7:2:.75",
    "timpani:0@.98 snare:2@.52 frame:3@.8 rim:4.5@.58 snare:6@.8 frame:7@.46",
    {
        "A": Phrase("Dm Bb/F Gm A7", "D4:2 A3 F4 A4:3 G4 | F4:3 Bb3 D4:2 F4:2 | G4:2 D4 Bb3 G3:2 D4:2 | E4:3 C#4 A3:3 _"),
        "a": Phrase("Dm/F C/E Bb A", "A4:2 F4 D4 F4 A4 D5:2 | G4:3 E4 C4:2 G4:2 | Bb4:3 F4 D4:2 Bb3:2 | C#4 E4 A4:2 E4:3 _"),
        "B": Phrase("D G/B Bm A", "A4:2 D5 F#5 A5:3 F#5 | G5:3 D5 B4:2 G4:2 | F#5:3 D5 B4:3 F#4 | E5:3 C#5 A4:3 _",
                    "D4:3 F#4 A4:3 _ | B3:4 D4:3 _ | D4:3 B3 F#3:4 | C#4:4 A3:4"),
        "b": Phrase("G D/F# Em A7", "B4 D5:2 G5 F#5:2 D5:2 | A5:3 F#5 D5:2 A4:2 | G5:2 E5 B4 G4:3 E4 | C#5:3 A4 E4:3 _"),
        "C": Phrase("Bbmaj7 F/A Gm7 A7", "F4:3 D4 Bb3:4 | C4:3 A3 F3:4 | D4:2 Bb3 G3:2 D4:3 | C#4:4 E4:2 _:2"),
        "Z": Phrase("Gm Bb A7 Dm/A", "G4 Bb4 D5 G5:2 F5 D5 Bb4 | F5:3 D5 Bb4:2 F4:2 | A4 C#5 E5 A5:2 E5 C#5 A4 | D5:3 A4 D4:3 _"),
    },
    "A:horn:3:.86 a:horn:3:.93 C:cello:1:.76 B:violin:3:.94 b:violin:4:.98 C:clarinet:2:.81 A:horn:4:.99 Z:violin:4:1", 1.14)

SCORES = {
    "field": MEADOW, "boss": BRIDGE, "field_2": ROUND_TABLE, "boss_2": GREEN_KNIGHT,
    "field_3": LAKE, "boss_3": MORGANA, "field_4": DROWNED, "boss_4": KRAKEN,
    "field_5": DRAGONS, "boss_5": TWO_DRAGONS, "field_6": CAMLAN, "boss_6": AVALON,
}
