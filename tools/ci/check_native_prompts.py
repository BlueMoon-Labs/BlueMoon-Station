import bisect
import re
import subprocess
import sys
from dataclasses import dataclass
from pathlib import Path, PurePosixPath

from tools.asset_lint.references import DMLexer


# Исключения ограничены конкретными реализациями fallback, а не каталогом TGUI.
FALLBACK_PROCS = {
    "code/modules/tgui_input/alert.dm": {"/proc/tgui_alert"},
    "code/modules/tgui_input/checkboxes.dm": {"/proc/tgui_input_checkboxes"},
    "code/modules/tgui_input/color.dm": {
        "/proc/tgui_input_color", "/proc/complete_native_color_input",
    },
    "code/modules/tgui_input/list.dm": {"/proc/tgui_input_list"},
    "code/modules/tgui_input/number.dm": {"/proc/tgui_input_number"},
    "code/modules/tgui_input/text.dm": {"/proc/tgui_input_text_raw"},
}
MARKERS = re.compile(r'//|/\*|\{"|"|\'|@|\[|\]|^[ \t]*#[ \t]*(?:warn|error)\b', re.M)
CALL = re.compile(r"(?<![\w/.:])\b(input|alert)\s*\(")
PROCEDURE = re.compile(r"^(/[\w/]+)[ \t]*\(", re.M)
INPUT_TYPES = re.compile(r"\s*as\s+((?:\w+\s*\|\s*)*\w+)")
UPLOAD_TYPES = {"file", "icon", "sound"}


class PromptLexer(DMLexer):
    # Используем существующий разбор строк, raw-литералов и вложенных комментариев.
    # В отличие от поиска ассетов, сохраняем исполняемый код внутри интерполяций.
    def __init__(self, text):
        super().__init__(text)
        self.code = ["\n" if char == "\n" else " " for char in text]

    def masked_code(self):
        self._scan_code(0)
        return "".join(self.code)

    def _show(self, start, end):
        self.code[start:end] = self.text[start:end]

    def _read_expression(self, pos):
        return self._scan_code(pos, interpolation=True)

    def _scan_code(self, pos, interpolation=False):
        depth = 1
        while match := MARKERS.search(self.text, pos):
            start = match.start()
            self._show(pos, start)
            token = match.group()
            if token == "//":
                pos = self._line_end(start)
            elif token == "/*":
                pos = self._skip_block_comment(match.end())
            elif token == '{"':
                pos = self._read_string(match.end(), multiline=True)
            elif token == '"':
                pos = self._read_string(match.end(), multiline=False)
            elif token == "'":
                pos = self._read_resource(match.end())
            elif token == "@":
                pos = self._read_raw_string(match.end())
            elif token in ("[", "]"):
                if interpolation:
                    depth += 1 if token == "[" else -1
                    if depth == 0:
                        return match.end()
                self._show(start, match.end())
                pos = match.end()
            else:
                pos = self._line_end(start)
        self._show(pos, len(self.text))
        return len(self.text)


@dataclass(frozen=True)
class NativePrompt:
    path: str
    line: int
    name: str

    def __str__(self):
        return f"{self.path}:{self.line}: обычный {self.name}() нужно перенести в TGUI"


def is_tool(path):
    parts = PurePosixPath(path.replace("\\", "/")).parts
    return parts[:1] == ("tools",) or parts[:2] == ("citadel", "tools")


def closing_parenthesis(code, start):
    depth = 1
    for pos in range(start, len(code)):
        if code[pos] == "(":
            depth += 1
        elif code[pos] == ")":
            depth -= 1
            if depth == 0:
                return pos
    return None


def check_source(path, source):
    path = str(path).replace("\\", "/")
    if is_tool(path):
        return []
    code = PromptLexer(source).masked_code()
    # Продолжение строки не должно скрывать вызов между именем и открывающей скобкой.
    code = re.sub(r"\\([ \t]*\n)", r" \1", code)
    procedures = list(PROCEDURE.finditer(code))
    starts = [proc.start() for proc in procedures]
    fallbacks = FALLBACK_PROCS.get(path, set())
    errors = []
    for call in CALL.finditer(code):
        if code[:call.start()].rstrip().endswith((".", "/")):
            continue
        procedure_index = bisect.bisect_right(starts, call.start()) - 1
        if procedure_index >= 0 and procedures[procedure_index].group(1) in fallbacks:
            continue
        close = closing_parenthesis(code, call.end())
        if call.group(1) == "input" and close is not None:
            types = INPUT_TYPES.match(code, close + 1)
            if types and UPLOAD_TYPES.intersection(re.split(r"\s*\|\s*", types.group(1))):
                continue
        errors.append(NativePrompt(path, source.count("\n", 0, call.start()) + 1, call.group(1)))
    return errors


def main():
    # Проверяем отслеживаемые игровые DM-файлы, включая модульные и ещё не включённые.
    root = Path(__file__).resolve().parents[2]
    paths = subprocess.check_output(
        ["git", "ls-files", "-z", "--", "*.dm"], cwd=root,
    ).decode("utf-8").split("\0")
    checked = 0
    errors = []
    for path in paths:
        if not path or is_tool(path):
            continue
        source = (root / path).read_text(encoding="utf-8-sig")
        checked += 1
        errors.extend(check_source(path, source))
    for error in errors:
        print(error, file=sys.stderr)
    print(f"Проверено DM-файлов: {checked}; обычных нативных диалогов: {len(errors)}.")
    return int(bool(errors) or not checked)


if __name__ == "__main__":
    sys.exit(main())
