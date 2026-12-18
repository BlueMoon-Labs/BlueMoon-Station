import argparse
import hashlib
import io
import json
import re
from functools import lru_cache
from http.server import BaseHTTPRequestHandler, HTTPServer
from pathlib import Path

import soundfile as sf
import torch


# Алфавит и индексы дикторов из v5_cis_base_jit.ipynb команды Silero.
MODEL_SHA256 = 'd7d361caf78b8480bcd65a0c367af665a2bf6f06c8507306e3781dc7c6ce781b'
SYMBOLS = "|||!'+,-.:;?hабвгдежзийклмнопрстуфхцчшщъыьэюяёєіїјўґғҕҗҙқҝҡңҥҫүұҳҷҹһӑӗәӝӟӣӥӧөӯӱӳӵӏ—… "
TOKENS = {symbol: index for index, symbol in enumerate(SYMBOLS)}
SPEAKERS = {'ru_igor': 30, 'ru_ekaterina': 28}
SAMPLE_RATE = 48000
MAX_CHARS = 160
MAX_SECONDS = 10
MAX_BODY_BYTES = 4096
STRESS = {word.replace('+', ''): word for word in (
    'п+оли х+очет кр+екер пров+ерьте крист+алл долбо+ёбы б+оже +он в+от рассло+ится '
    'вызыв+айте ш+аттл кт+о забр+ал +эти ч+ертовы м+одсьюты подключ+ите сол+яры '
    'безд+ельники жив+ой р+ай попуг+аев +я жив+у умир+аю сн+ова пустот+а отступ+ает '
    'в+ещи кот+орые в+идел пр+ожил мн+ожество ж+изней жд+ёте нас+илие порожд+ает '
    'кр+овь оп+ять кон+ец в+ыпустите мен+я никогд+а зак+ончится инжен+еры прив+ет'
).split()}


def normalize(text):
    text = re.sub(r'[^а-яё!?.,:;… —-]', ' ', text.lower())
    text = ' '.join(text.split())
    if not re.search('[а-яё]', text):
        return ''
    return re.sub('[а-яё]+', lambda m: STRESS.get(m[0], m[0]), text)


class Synthesizer:
    def __init__(self, path):
        with path.open('rb') as model_file:
            if hashlib.file_digest(model_file, 'sha256').hexdigest() != MODEL_SHA256:
                raise ValueError('Контрольная сумма модели Silero не совпадает')
            model_file.seek(0)
            self.model = torch.jit.load(model_file, map_location='cpu').eval()

    @lru_cache(maxsize=128)
    @torch.inference_mode()
    def synthesize(self, voice, text):
        tokens = torch.tensor([[2, *(TOKENS[char] for char in text), 1]])
        samples = self.model(tokens, torch.tensor([SPEAKERS[voice]])).flatten()
        if not 0 < samples.numel() <= SAMPLE_RATE * MAX_SECONDS or not samples.isfinite().all():
            return None
        samples *= 0.78 / samples.abs().max().clamp_min(0.01)
        output = io.BytesIO()
        sf.write(output, samples.numpy(), SAMPLE_RATE, format='OGG', subtype='VORBIS')
        return output.getvalue(), round(samples.numel() * 1000 / SAMPLE_RATE)


class SpeechHandler(BaseHTTPRequestHandler):
    timeout = 2

    def log_message(self, format, *args):
        # Реплики не пишем в журналы.
        pass

    def do_POST(self):
        if self.path != '/polly':
            return self.send_error(404)
        if self.headers.get_content_type() != 'application/json':
            return self.send_error(415)
        try:
            size = int(self.headers.get('Content-Length', '0'))
            if not 0 < size <= MAX_BODY_BYTES:
                return self.send_error(413)
            data = json.loads(self.rfile.read(size).decode('utf-8'))
            voice, text = data['voice'], data['text']
            if not isinstance(voice, str) or voice not in SPEAKERS or not isinstance(text, str):
                return self.send_error(400)
            if not 0 < len(text) <= MAX_CHARS:
                return self.send_error(400)
        except (ValueError, KeyError, TypeError, RecursionError):
            return self.send_error(400)

        text = normalize(text)
        try:
            result = self.server.synth.synthesize(voice, text) if text else None
        except (RuntimeError, torch.jit.Error):
            return self.send_error(503)
        if not result:
            self.send_response(204)
            self.end_headers()
            return
        audio, duration_ms = result
        self.send_response(200)
        self.send_header('Content-Type', 'audio/ogg')
        self.send_header('Content-Length', str(len(audio)))
        self.send_header('X-Duration-Ms', str(duration_ms))
        self.end_headers()
        self.wfile.write(audio)


def main():
    parser = argparse.ArgumentParser(description='Локальная озвучка Поли')
    parser.add_argument('model', type=Path, help='Путь к v5_cis_base_nostress.jit')
    args = parser.parse_args()
    torch.set_num_threads(2)
    synth = Synthesizer(args.model)
    for voice in SPEAKERS:
        synth.synthesize(voice, normalize('Поли хочет крекер!'))
    with HTTPServer(('127.0.0.1', 17843), SpeechHandler) as server:
        server.synth = synth
        server.serve_forever()


if __name__ == '__main__':
    main()
