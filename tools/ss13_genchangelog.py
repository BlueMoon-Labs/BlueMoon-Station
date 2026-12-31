'''
Usage:
    $ python ss13_genchangelog.py html/changelogs/

ss13_genchangelog.py - Generate changelog from YAML.

Copyright 2013 Rob "N3X15" Nelson <nexis@7chan.org>

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in
all copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN
THE SOFTWARE.
'''

from __future__ import print_function
import yaml, os, glob, sys, re, time, argparse, subprocess
from datetime import datetime, date, timedelta, timezone
from time import time

today = date.today()

fileDateFormat = "%Y-%m"

opt = argparse.ArgumentParser()
opt.add_argument('ymlDir', help='The directory of YAML changelogs we will use.')

args = opt.parse_args()
archiveDir = os.path.join(args.ymlDir, 'archive')

all_changelog_entries = {}

# Do not change the order, add to the bottom of the array if necessary
validPrefixes = [
    'bugfix',
    'wip',
    'qol',
    'soundadd',
    'sounddel',
    'rscadd',
    'rscdel',
    'imageadd',
    'imagedel',
    'spellcheck',
    'experiment',
    'balance',
    'code_imp',
    'refactor',
    'config',
    'admin',
    'server',
    'sound',
    'image',
    'map',
]

def dictToTuples(inp):
    return [(k, v) for k, v in inp.items()]

def git_changelog_additions(pathspecs, since=None):
    '''Пути YAML ченджлога -> (дата появления в основной истории, commit sha).

    Дата берётся по первому появлению файла в mainline (в день слияния PR), а не
    по дню запуска компилятора, иначе все накопившиеся записи падают на одну дату.
    '''
    if isinstance(pathspecs, str):
        pathspecs = [pathspecs]
    if not pathspecs:
        return {}
    command = ['git', 'log', '--first-parent', '--diff-filter=A', '--format=@@%H %ct', '--name-only']
    if since is not None:
        command.append('--since=' + since.isoformat())
    command += ['--'] + list(pathspecs)
    try:
        output = subprocess.run(command, check=True, capture_output=True).stdout.decode('utf-8')
    except (OSError, subprocess.CalledProcessError) as error:
        print('Skipping git changelog dates: {0}'.format(error), file=sys.stderr)
        return {}
    additions = {}
    sha = created = None
    for line in output.splitlines():
        if line.startswith('@@'):
            sha, stamp = line[2:].split()
            created = datetime.fromtimestamp(int(stamp), timezone.utc).date()
            continue
        path = line.strip()
        if created is None or not path or not path.endswith('.yml') or path in additions:
            continue
        additions[path] = (created, sha)
    return additions

old_changelog_cache = os.path.join(args.ymlDir, '.all_changelog.yml')

if os.path.isfile(old_changelog_cache):
    try:
        print('Reading old changelog cache...')
        data = {}
        with open(old_changelog_cache,encoding='utf-8') as f:
            (_, all_changelog_entries) = yaml.load_all(f, Loader=yaml.SafeLoader)

            # Categorize changes by year and month
            for _date in all_changelog_entries.keys():
                ty = type(_date).__name__
                formattedDate = _date.strftime(fileDateFormat)
                if not formattedDate in data:
                    data[formattedDate] = {}
                data[formattedDate][_date] = all_changelog_entries[_date]
            # Write files with changes by year and month
            for month in data.keys():
                print("Writing " + month + ".yml...")
                if not os.path.exists(archiveDir):
                    os.makedirs(archiveDir)
                currentFile = os.path.join(archiveDir, month + '.yml')
                with open(currentFile, 'w', encoding='utf-8', newline='\n') as f:
                    yaml.dump(data[month], f, default_flow_style=False, allow_unicode=True)
        # Remove the old changelog cache, as we won't use it anymore
        print("Removing old changelog cache...")
        os.remove(old_changelog_cache)
        old_changelog_html = os.path.join(args.ymlDir, '..', 'changelog.html')
        if os.path.isfile(old_changelog_html):
            print("Removing old changelog html...")
            os.remove(old_changelog_html)
    except Exception as e:
        print("Failed to read old changelog cache:")
        print(e, file=sys.stderr)

print('Reading changelogs...')
pending_files = []
for fileName in sorted(glob.glob(os.path.join(args.ymlDir, "*.yml"))):
    name, ext = os.path.splitext(os.path.basename(fileName))
    if name.startswith('.') or name == 'example':
        continue
    pending_files.append(fileName)
pending_paths = [os.path.relpath(fileName).replace(os.sep, '/') for fileName in pending_files]
additions = git_changelog_additions(pending_paths)
for fileName in pending_files:
    name, ext = os.path.splitext(os.path.basename(fileName))
    fileName = os.path.abspath(fileName)
    relative_path = os.path.relpath(fileName).replace(os.sep, '/')
    entry_date = additions.get(relative_path, (today, None))[0]
    formattedDate = entry_date.strftime(fileDateFormat)
    monthFile = os.path.join(archiveDir, formattedDate + '.yml')
    print(' Reading {}...'.format(fileName))
    cl = {}
    with open(fileName, 'r',encoding='utf-8') as f:
        cl = yaml.load(f, Loader=yaml.SafeLoader)
    currentEntries = {}
    if os.path.exists(monthFile):
        with open(monthFile,'r',encoding='utf-8') as f:
            currentEntries = yaml.load(f, Loader=yaml.SafeLoader)
    if entry_date not in currentEntries:
        currentEntries[entry_date] = {}
    author_entries = currentEntries[entry_date].get(cl['author'], [])
    # Номер PR из имени AutoChangeLog-pr-N.yml: окно ченджлога ставит по нему ссылку
    pr_match = re.match(r'AutoChangeLog-pr-(\d+)$', name)
    if len(cl['changes']):
        new = 0
        for change in cl['changes']:
            if pr_match:
                change = dict(change, pr=int(pr_match.group(1)))
            if change not in author_entries:
                (change_type, _) = dictToTuples(change)[0]
                if change_type not in validPrefixes:
                    print('  {0}: Invalid prefix {1}'.format(fileName, change_type), file=sys.stderr)
                author_entries += [change]
                new += 1
        currentEntries[entry_date][cl['author']] = author_entries
        if new > 0:
            print('  Added {0} new changelog entries.'.format(new))

    if cl.get('delete-after', False):
        if os.path.isfile(fileName):
            print('  Deleting {0} (delete-after set)...'.format(fileName))
            os.remove(fileName)

    with open(monthFile, 'w', encoding='utf-8', newline='\n') as f:
        yaml.dump(currentEntries, f, default_flow_style=False, allow_unicode=True)


def change_matches(change, cl_changes):
    '''Сравнивает запись архива с записью исходного YAML, игнорируя добавленный позже номер PR.'''
    base = {key: value for key, value in change.items() if key != 'pr'}
    for source_change in cl_changes:
        if {key: value for key, value in source_change.items() if key != 'pr'} == base:
            return True
    return False


def changelog_sources(since):
    '''YAML ченджлога, добавленные в git начиная с since: (дата, номер PR или None, автор, изменения).'''
    additions = git_changelog_additions(':(glob)html/changelogs/*.yml', since)
    sources = []
    for path, (created, sha) in additions.items():
        name = os.path.splitext(os.path.basename(path))[0]
        if name.startswith('.') or name == 'example':
            continue
        shown = subprocess.run(['git', 'cat-file', 'blob', '{0}:{1}'.format(sha, path)], capture_output=True)
        if shown.returncode:
            continue
        try:
            cl = yaml.load(shown.stdout.decode('utf-8'), Loader=yaml.SafeLoader)
        except yaml.YAMLError:
            continue
        if isinstance(cl, dict) and cl.get('changes'):
            match = re.match(r'AutoChangeLog-pr-(\d+)$', name)
            pr = int(match.group(1)) if match else None
            sources.append((created, pr, str(cl.get('author')), cl['changes']))
    return sources


def repair_month(entries, sources, seen, month):
    '''Дописывает номер PR, переносит запись на дату слияния PR и убирает повторную компиляцию.
    seen - уже встреченные записи, общий для месяцев, которые чинятся подряд.'''
    changed = False
    month_key = month.strftime(fileDateFormat)
    repaired = {}
    for day in sorted(entries.keys()):
        for author in list(entries[day].keys()):
            for change in entries[day][author]:
                target_pr = change.get('pr')
                matches = []
                for created, pr, cl_author, cl_changes in sources:
                    if cl_author != str(author) or created > day:
                        continue
                    if target_pr is not None and pr != target_pr:
                        continue
                    if change_matches(change, cl_changes):
                        matches.append((created, pr))
                matches.sort(key=lambda match: match[0])
                target_day = day
                if matches:
                    latest_created = matches[-1][0]
                    if target_pr is None:
                        # Два разных PR, созданных в тот же день с тем же текстом, не различить - номер не ставим.
                        latest_prs = {pr for created, pr in matches if created == latest_created and pr is not None}
                        if len(latest_prs) == 1:
                            change = dict(change, pr=latest_prs.pop())
                            changed = True
                    if latest_created.strftime(fileDateFormat) == month_key:
                        target_day = latest_created
                if target_day != day:
                    changed = True
                if 'pr' in change:
                    key = (str(author), tuple(sorted((k, str(v)) for k, v in change.items())))
                    if key in seen:
                        changed = True
                        continue
                    seen.add(key)
                repaired.setdefault(target_day, {}).setdefault(str(author), []).append(change)
    if repaired != entries:
        changed = True
    entries.clear()
    entries.update(repaired)
    return changed


# Записи без номера PR получают его, а попавшие на дату компиляции - дату слияния PR.
# Текущий и прошлый месяц, чтобы пережить смену месяца.
first_of_month = today.replace(day=1)
previous_month = (first_of_month - timedelta(days=1)).replace(day=1)
try:
    sources = changelog_sources(previous_month - timedelta(days=31))
except (OSError, subprocess.CalledProcessError) as e:
    print('Skipping changelog repair: {0}'.format(e), file=sys.stderr)
    sources = None
if sources is not None:
    seen = set()
    for month in (previous_month, first_of_month):
        monthFile = os.path.join(archiveDir, month.strftime(fileDateFormat) + '.yml')
        if not os.path.exists(monthFile):
            continue
        with open(monthFile, 'r', encoding='utf-8') as f:
            entries = yaml.load(f, Loader=yaml.SafeLoader) or {}
        if repair_month(entries, sources, seen, month):
            print('Repaired entries in {0}'.format(monthFile))
            with open(monthFile, 'w', encoding='utf-8', newline='\n') as f:
                yaml.dump(entries, f, default_flow_style=False, allow_unicode=True)
