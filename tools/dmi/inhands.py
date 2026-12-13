"""Собрать парные спрайты предмета из его инвентарной иконки.

Из корня проекта: python -m tools.dmi.inhands предмет.dmi состояние левая.dmi
Дополнительные аргументы: --name имя_в_руках --size 9 --grip top
Проверить совмещение с кистями: python -m tools.dmi.inhands --check
"""

import argparse
from pathlib import Path

from PIL import Image, ImageChops, ImageOps

from . import Dmi

ATLAS = Path('icons/mob/inhands/miniatures.dmi')


def miniature(frame, size):
    """Сохраняем резкий контур и мелкие цветные детали при уменьшении."""
    image = frame.crop(frame.getbbox())
    scale = min(1, size / max(image.size))
    shape = tuple(max(1, round(axis * scale)) for axis in image.size)
    smooth = image.resize(shape, Image.Resampling.LANCZOS)
    sharp = image.resize(shape, Image.Resampling.NEAREST)
    result = Image.blend(smooth, sharp, 0.35)
    alpha = smooth.getchannel('A')
    threshold = min(95, alpha.getextrema()[1] // 2)
    result.putalpha(alpha.point(lambda value: 255 if value > threshold else 0))
    return result.crop(result.getbbox())


def make_sprite(frame, size=8, grip='middle'):
    """Якорь (5, 4) в координатах Pillow соответствует (6, 8) в BYOND."""
    if not frame.getbbox():
        raise ValueError('Пустой исходный кадр')
    icon = miniature(frame, min(size, 12))
    # Точка хвата должна приходиться на непрозрачный пиксель, в том числе у колец.
    target_y = {'top': 0.15, 'middle': 0.5, 'bottom': 0.78}[grip] * (icon.height - 1)
    target_x = (icon.width - 1) / 2
    candidates = [(x, y) for y in range(max(0, icon.height - 8), min(icon.height, 5))
                  for x in range(max(0, icon.width - 7), min(icon.width, 6)) if icon.getpixel((x, y))[3]]
    if not candidates:
        if size <= 5:
            raise ValueError('Не удалось найти точку хвата')
        return make_sprite(frame, size - 1, grip)
    cx, cy = min(candidates, key=lambda p: (p[0] - target_x) ** 2 + (p[1] - target_y) ** 2)
    sprite = Image.new('RGBA', (12, 12))
    sprite.paste(icon, (5 - cx, 4 - cy))
    return sprite


def poses(icon):
    """Предпросмотр generated_inhand_icon в порядке DMI — юг, север, восток, запад."""
    # Кисти human_l_hand и human_l_hand_behind из human_parts_greyscale.dmi.
    # На виде сзади отражение идёт относительно x=15, на боковых — x=15.5.
    left = []
    for direction, (x, y) in enumerate(((22, 21), (8, 21), (20, 20), (17, 21))):
        canvas = Image.new('RGBA', (32, 32))
        image = ImageOps.mirror(icon) if direction in (1, 3) else icon
        dx = 6 if direction in (1, 3) else 5
        canvas.paste(image, (x - dx, y - 4))
        if direction == 2:
            # Дальняя рука находится за туловищем.
            canvas.paste((0, 0, 0, 0), (0, 0, 20, 32))
        else:
            # Оставляем видимыми пальцы над местом хвата.
            canvas.paste((0, 0, 0, 0), (x - 1, 19, x + 1, 21))
        left.append(canvas)
    return left, mirror_hand(left)


def mirror_hand(frames):
    """Отражение с обменом боковых ракурсов, без переноса пикселей через край."""
    right = []
    for index in (0, 1, 3, 2):
        image = ImageOps.mirror(frames[index])
        if index < 2 and not image.getchannel('A').crop((0, 0, 1, image.height)).getbbox():
            image = ImageChops.offset(image, -1, 0)
        right.append(image)
    return right


def check_atlas(atlas):
    body = Dmi.from_file('icons/mob/human_parts_greyscale.dmi')
    hands = {}
    for side, far in [('l', 2), ('r', 3)]:
        for direction in range(4):
            name = f'human_{side}_hand' + ('_behind' if direction == far else '')
            hands[side, direction] = body.get_state(name).frames[direction].getchannel('A')
    seen = set()
    for state in atlas.states:
        if state.name in seen or len(state.frames) != 1 or state.movement:
            raise ValueError(f'Некорректное состояние {state.name}')
        seen.add(state.name)
        for side, frames in zip('lr', poses(state.get_frame())):
            for direction, frame in enumerate(frames):
                contact = ImageChops.multiply(hands[side, direction], frame.getchannel('A'))
                if not contact.getbbox():
                    raise ValueError(f'{state.name}: нет контакта с кистью {side}, ракурс {direction}')
    print(f'Проверено миниатюр: {len(seen)}, ракурсов: {len(seen) * 8}')


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('source', type=Path, nargs='?')
    parser.add_argument('state', nargs='?')
    parser.add_argument('left', type=Path, nargs='?')
    parser.add_argument('--check', action='store_true')
    parser.add_argument('--name')
    parser.add_argument('--size', type=int, choices=range(4, 13), default=8)
    parser.add_argument('--grip', choices=('top', 'middle', 'bottom'), default='middle')
    args = parser.parse_args()
    atlas = Dmi.from_file(ATLAS)
    if args.check:
        check_atlas(atlas)
        return
    if not (args.source and args.state and args.left):
        parser.error('Укажите исходный DMI, состояние и DMI левой руки')
    name = args.name or args.state
    key = f'{args.left.resolve().relative_to(Path.cwd()).as_posix()}|{name}'
    source = Dmi.from_file(args.source).get_state(args.state)
    sheet = Dmi.from_file(args.left)
    if any(s.name == name for s in sheet.states) or any(s.name == key for s in atlas.states):
        parser.error('Такой спрайт уже существует')
    sprite = make_sprite(source.get_frame(), args.size, args.grip)
    atlas.state(key).frames = [sprite]
    check_atlas(atlas)
    atlas.to_file(ATLAS)


if __name__ == '__main__':
    main()
