# Voce locale

Sintesi vocale tutta nel browser, solo desktop, utilizzabile offline come PWA.

- **Kokoro 82M v1.0** (q8, Apache 2.0): 17 voci (italiano, inglese US e UK), miscela di timbro e prosodia con una seconda voce.
- **Piper** (MIT): Paola e Riccardo (italiano), Lessac (US), Alan (UK).
- **Fonemi**: eSpeak NG in WebAssembly (phonemizer di Piper).
- **Inferenza**: ONNX Runtime Web 1.20.1 su CPU. Il service worker aggiunge COOP/COEP, quindi la pagina è isolata e usa più thread.
- **Post produzione**: timbro (tono, formanti, intonazione con vocoder di fase), poi un rack riordinabile: EQ, saturazione, lo-fi,
  vocoder, ring mod, delay corto, chorus, vibrato, eco, riverbero, spazio (HRTF e larghezza), limitatore finale. Loop ed export WAV.

## Struttura

- `index.html`: interfaccia e logica.
- `sw.js`: interfaccia rete-prima, modelli in cache (offline).
- `lib/`: ONNX Runtime, phonemizer, dati eSpeak, vocabolario Kokoro, lamejs (MP3, LGPL).
- `models/`, `voices/`: modelli ONNX e voci Kokoro (scaricati da `scarica-risorse.sh`, circa 330 MB).

## Avvio in locale

```
bash scarica-risorse.sh
python3 -m http.server 8000
```
