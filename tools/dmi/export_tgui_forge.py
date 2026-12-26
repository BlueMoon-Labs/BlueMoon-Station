import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / 'tools'))
from dmi import Dmi


SOURCE = ROOT / 'modular_bluemoon/icons/obj/machines/universal_forge.dmi'
OUTPUT = ROOT / 'tgui/packages/tgui/assets'
MONITOR_CROP = (16, 15, 29, 25)
STATE_FILES = {
    'load': 'forge_load.webp',
    'welding': 'forge_welding.webp',
}


def export_state(dmi, state_name, output_name, crop=None):
    state = dmi.get_state(state_name)
    frame_indices = list(range(len(state.frames)))
    if state.rewind and len(frame_indices) > 2:
        frame_indices.extend(range(len(frame_indices) - 2, 0, -1))

    frames = [state.frames[index] for index in frame_indices]
    if crop:
        frames = [frame.crop(crop) for frame in frames]
    delays = [max(10, round(state.delays[index] * 100)) for index in frame_indices]
    output_path = OUTPUT / output_name
    frames[0].save(
        output_path,
        format='WEBP',
        save_all=True,
        append_images=frames[1:],
        duration=delays,
        loop=0,
        lossless=True,
        exact=True,
        method=6,
    )
    return output_path, len(frames)


def main():
    if hasattr(sys.stdout, 'reconfigure'):
        sys.stdout.reconfigure(encoding='utf-8')
    dmi = Dmi.from_file(SOURCE)
    output_path, frame_count = export_state(dmi, 'On', 'forge_monitor_on.webp', crop=MONITOR_CROP)
    print(f'{output_path.relative_to(ROOT)}: {frame_count} кадров')
    for state_name, output_name in STATE_FILES.items():
        output_path, frame_count = export_state(dmi, state_name, output_name)
        print(f'{output_path.relative_to(ROOT)}: {frame_count} кадров')


if __name__ == '__main__':
    main()
