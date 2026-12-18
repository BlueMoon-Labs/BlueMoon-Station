import argparse
import re
import shlex
import subprocess
import tarfile
import tempfile
from pathlib import Path, PurePosixPath


SOURCE = Path(__file__).resolve().parent
INDEX = Path('index.html')


def site_files():
    # В публикацию попадают только ресурсы страницы и лицензия шрифта.
    html = (SOURCE / INDEX).read_text(encoding='utf-8')
    names = set(re.findall(r'''(?:src|href)=["']assets/([^"']+)["']''', html))
    names.add('OFL-Manrope.txt')
    assets = SOURCE / 'assets'
    available = {p.name for p in assets.iterdir() if p.is_file() and not p.is_symlink()}
    for name in sorted(names & available):
        if name.endswith('.css'):
            css = (assets / name).read_text(encoding='utf-8')
            names.update(re.findall(r'''url\(\s*["']?([^"')\s]+)''', css))
    missing = names - available
    if missing:
        raise ValueError('Нет файлов в assets или не совпадает регистр имён: ' + ', '.join(sorted(missing)))
    return [Path('assets') / name for name in sorted(names)] + [INDEX]


def publish(target, files):
    target = target.resolve()
    if target == SOURCE or target == target.parent or (target / 'assets').is_symlink():
        raise ValueError(f'Нужен отдельный каталог сайта: {target}')
    (target / 'assets').mkdir(parents=True, exist_ok=True)

    # Nginx кеширует assets на год. Проверяем все конфликты до замены index.html.
    with tempfile.TemporaryDirectory(dir=target, prefix='.deploy-') as temp:
        staged = []
        for relative in files:
            dest = target / relative
            data = (SOURCE / relative).read_bytes()
            if dest.is_symlink():
                raise ValueError(f'По пути назначения обнаружена символьная ссылка: {dest}')
            if dest.exists():
                if dest.read_bytes() == data:
                    continue
                if relative != INDEX:
                    raise ValueError(f'Файл {relative} изменился. Обновите его имя и ссылки на него.')
            pending = Path(temp) / relative.name
            pending.write_bytes(data)
            pending.chmod(0o644)
            staged.append((pending, dest))
        for pending, dest in staged:
            pending.replace(dest)
    print(f'Сайт в {target}. Обновлено файлов: {len(staged)} из {len(files)}.')


def publish_ssh(args, files):
    command = ['ssh', '-T']
    if args.port:
        command.extend(['-p', str(args.port)])
    if args.identity:
        command.extend(['-o', 'IdentitiesOnly=yes', '-i', str(args.identity.expanduser())])

    # Передаём файлы и запускаем тот же установщик во временном каталоге Linux.
    remote = '''set -e
stage=$(mktemp -d)
trap 'rm -rf -- "$stage"' EXIT
tar -xf - -C "$stage"
python3 "$stage/deploy.py" --target ''' + shlex.quote(args.target)
    with tempfile.TemporaryFile() as stream:
        with tarfile.open(fileobj=stream, mode='w') as archive:
            for relative in [Path('deploy.py'), *files]:
                archive.add(SOURCE / relative, arcname=relative.as_posix(), recursive=False)
        stream.seek(0)
        subprocess.run([*command, '--', args.ssh, remote], stdin=stream, check=True)


def main():
    parser = argparse.ArgumentParser(description='Проверка и публикация визитки Bluemoon')
    operation = parser.add_mutually_exclusive_group(required=True)
    operation.add_argument('--check', action='store_true', help='проверить ресурсы без публикации')
    operation.add_argument('--target', help='каталог сайта на этом компьютере или на сервере')
    parser.add_argument('--ssh', metavar='USER@HOST', help='сервер Linux или псевдоним OpenSSH')
    parser.add_argument('-p', '--port', type=int, help='порт SSH')
    parser.add_argument('-i', '--identity', type=Path, help='путь к ключу SSH')
    args = parser.parse_args()
    if args.ssh and (not args.target or not PurePosixPath(args.target).is_absolute()):
        parser.error('Для --ssh укажите абсолютный путь Linux в --target.')
    if not args.ssh and (args.port is not None or args.identity):
        parser.error('Параметры -p и -i требуют --ssh.')
    if args.port is not None and not 1 <= args.port <= 65535:
        parser.error('Порт должен быть от 1 до 65535.')
    try:
        files = site_files()
        if args.check:
            print(f'Проверено файлов: {len(files)}.')
        elif args.ssh:
            publish_ssh(args, files)
        else:
            publish(Path(args.target).expanduser(), files)
    except subprocess.CalledProcessError as error:
        parser.exit(1, f'Публикация по SSH прервана, код {error.returncode}.\n')
    except (OSError, ValueError, tarfile.TarError) as error:
        parser.exit(1, f'Ошибка публикации: {error}\n')


if __name__ == '__main__':
    main()
