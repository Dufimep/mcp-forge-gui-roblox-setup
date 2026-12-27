# The voice of Forgotten Salvation

- Spoken by VOICEVOX, character 青山龍星 (Aoyama Ryusei). The credit **VOICEVOX:青山龍星** has to be shown in the game and on its page.
- Allowed: an individual may use it, also in a game that sells things, as long as that credit is shown. A company has to ask the owner of the voice first. Read the terms again before a change: `TERMS.txt` in https://github.com/VOICEVOX/voicevox_vvm
- Not allowed: training another voice on it, or passing it off as a person.
- Each file: left = the line, right = the same line deeper (only in shouts). 48 kHz, it begins with a breath.
- Made again with `tools/voice_salv.py` (the score of every line is in there), then put into the second sound file with `tools/audio_salv.py`.
- To use another voice: record one file for each line with the same names (left channel enough), set where the first word starts (`lead` in `spoken(...)`, `tools/audio_salv.py`), and run `tools/audio_salv.py <folder>`.
