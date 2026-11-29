#!/usr/bin/env bash
# Scarica runtime, modelli e voci accanto a index.html. Serve: curl, npm, python3 con numpy.
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p lib models voices
TMP=$(mktemp -d)
HF=https://huggingface.co
GH=https://github.com/rhasspy/piper/releases/download/v0.0.2

echo "Runtime ONNX e phonemizer…"
(cd "$TMP" && npm pack onnxruntime-web@1.20.1 @diffusionstudio/piper-wasm@1.0.0 >/dev/null)
tar xzf "$TMP"/onnxruntime-web-1.20.1.tgz -C "$TMP"
sed '/sourceMappingURL/d' "$TMP"/package/dist/ort.bundle.min.mjs > lib/ort.bundle.js
cp "$TMP"/package/dist/ort-wasm-simd-threaded.wasm lib/ort-wasm.wasm
rm -rf "$TMP"/package
tar xzf "$TMP"/diffusionstudio-piper-wasm-1.0.0.tgz -C "$TMP"
cp "$TMP"/package/build/piper_phonemize.js lib/phonemize.js
cp "$TMP"/package/build/piper_phonemize.wasm lib/phonemize.wasm
cp "$TMP"/package/build/piper_phonemize.data lib/espeak-ng-data.bin
(cd "$TMP" && npm pack lamejs@1.2.1 >/dev/null && tar xzf lamejs-1.2.1.tgz package/lame.min.js) && cp "$TMP"/package/lame.min.js lib/

echo "Kokoro 82M q8…"
curl -fL -o models/kokoro-q8.onnx $HF/onnx-community/Kokoro-82M-v1.0-ONNX/resolve/main/onnx/model_quantized.onnx
curl -fL -o "$TMP"/voices.bin https://github.com/thewh1teagle/kokoro-onnx/releases/download/model-files-v1.0/voices-v1.0.bin
python3 - "$TMP"/voices.bin <<'PY'
import sys, io, zipfile, numpy as np
z = zipfile.ZipFile(sys.argv[1])
for n in "if_sara im_nicola af_heart af_bella af_nicole af_sarah af_sky am_michael am_adam am_fenrir am_puck bf_emma bf_isabella bf_lily bm_george bm_fable bm_lewis".split():
    np.load(io.BytesIO(z.read(n + ".npy"))).astype(np.float32).tofile(f"voices/{n}.bin")
PY

echo "Piper…"
curl -fL -o models/it-paola-medium.onnx $HF/rhasspy/piper-voices/resolve/main/it/it_IT/paola/medium/it_IT-paola-medium.onnx
for v in en-us-lessac-medium en-gb-alan-low it-riccardo_fasol-x-low; do
  curl -fL $GH/voice-$v.tar.gz | tar xz -C "$TMP"
done
mv "$TMP"/en-us-lessac-medium.onnx models/
mv "$TMP"/en-gb-alan-low.onnx models/
mv "$TMP"/it-riccardo_fasol-x-low.onnx models/it-riccardo-xlow.onnx
rm -rf "$TMP"
echo "Fatto. Avvia un server locale qui (python3 -m http.server) e apri http://localhost:8000"
