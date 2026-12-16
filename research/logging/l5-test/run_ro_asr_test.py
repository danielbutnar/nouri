"""Nouri l5: Romanian ASR word error rate test (CPU, free, no paid API).

Runs open Whisper models on a fixed sample of the FLEURS Romanian test split
(google/fleurs, CC BY 4.0) and reports WER and CER, plus speed.
Needs: pip install faster-whisper jiwer huggingface_hub
Needs network access to huggingface.co AND its file storage hosts
(cas-server.xethub.hf.co, us.aws.cdn.hf.co). On 2026-12-16 those two hosts
were blocked in the research container, so this script has not been run yet.

Usage: python3 -I run_ro_asr_test.py [N_UTTERANCES=60] [models...]
Example: python3 -I run_ro_asr_test.py 60 small medium
No personal data is used. Audio never leaves the machine.
"""
import csv, os, random, re, sys, tarfile, time, unicodedata

import jiwer
from faster_whisper import WhisperModel
from huggingface_hub import hf_hub_download

N = int(sys.argv[1]) if len(sys.argv) > 1 else 60
MODELS = sys.argv[2:] or ["small", "medium"]
WORK = os.path.join(os.path.dirname(os.path.abspath(__file__)), "work")
os.makedirs(WORK, exist_ok=True)

# The same food sentences Daniel will say on his iPhone (see l5-romanian-voice.md).
# They are used here only as a vocabulary prompt check, not as audio.

def norm(s: str) -> str:
    s = unicodedata.normalize("NFC", s.lower())
    s = s.replace("ş", "ș").replace("ţ", "ț")  # cedilla -> comma below
    s = re.sub(r"[^\w\s]", " ", s)
    return re.sub(r"\s+", " ", s).strip()

def fold(s: str) -> str:  # diacritics removed: shows how much error is only diacritics
    return "".join(c for c in unicodedata.normalize("NFD", s) if unicodedata.category(c) != "Mn")

tsv = hf_hub_download("google/fleurs", "data/ro_ro/test.tsv", repo_type="dataset", local_dir=WORK)
tgz = hf_hub_download("google/fleurs", "data/ro_ro/audio/test.tar.gz", repo_type="dataset", local_dir=WORK)
audio_dir = os.path.join(WORK, "audio")
if not os.path.isdir(audio_dir):
    with tarfile.open(tgz) as t:
        t.extractall(audio_dir, filter="data")

rows = list(csv.reader(open(tsv, encoding="utf-8"), delimiter="\t", quoting=csv.QUOTE_NONE))
random.Random(16122026).shuffle(rows)
rows = rows[:N]
wavs = {}
for root, _, files in os.walk(audio_dir):
    for f in files:
        wavs[f] = os.path.join(root, f)

for size in MODELS:
    model = WhisperModel(size, device="cpu", compute_type="int8")
    refs, hyps, audio_s, t0 = [], [], 0.0, time.time()
    for r in rows:
        path = wavs[r[1]]
        segs, info = model.transcribe(path, language="ro", beam_size=5)
        hyps.append(norm(" ".join(s.text for s in segs)))
        refs.append(norm(r[2]))
        audio_s += int(r[5]) / 16000
    el = time.time() - t0
    print(f"{size}: n={len(rows)} WER={100*jiwer.wer(refs, hyps):.1f}% "
          f"CER={100*jiwer.cer(refs, hyps):.1f}% "
          f"WER_no_diacritics={100*jiwer.wer([fold(x) for x in refs], [fold(x) for x in hyps]):.1f}% "
          f"audio={audio_s:.0f}s time={el:.0f}s RTF={el/audio_s:.2f}")
    for ref, hyp in list(zip(refs, hyps))[:5]:
        print("  REF:", ref, "\n  HYP:", hyp)
