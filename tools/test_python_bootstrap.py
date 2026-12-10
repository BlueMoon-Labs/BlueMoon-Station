"""Exercise shell bootstrap cache migration without installing real packages."""

import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
import unittest


class PythonBootstrapTests(unittest.TestCase):
    def test_old_venv_is_bypassed_and_versioned_venv_is_reused(self):
        bash = os.environ.get('BASH_EXE') or shutil.which('bash')
        if not bash:
            self.skipTest('Bash is required for bootstrap regression checks')
        with tempfile.TemporaryDirectory() as temporary:
            root = Path(temporary)
            bootstrap = root / 'tools/bootstrap'
            bootstrap.mkdir(parents=True)
            shutil.copyfile(Path(__file__).parent / 'bootstrap/python', bootstrap / 'python')
            (root / 'tools/requirements.txt').write_text('')
            cache = root / 'cache'
            old_venv = cache / 'venv/bin'
            old_venv.mkdir(parents=True)
            old_python = old_venv / 'python'
            old_python.write_text('#!/bin/sh\nexit 88\n', newline='\n')
            old_python.chmod(0o700)
            commands = root / 'commands'
            commands.mkdir()
            # Model venv creation and pip only; version checks and the requested
            # command run with the actual Python interpreter executing this test.
            launcher = commands / 'python3'
            launcher.write_text('''#!/bin/sh
printf '%s\\n' "$0 $*" >> "$BOOTSTRAP_TEST_CALLS"
if [ "$1" = '-m' ] && [ "$2" = 'venv' ]; then
    mkdir -p "$3/bin"
    cp "$0" "$3/bin/python"
    chmod +x "$3/bin/python"
    exit 0
fi
if [ "$1" = '-m' ] && [ "$2" = 'pip' ]; then exit 0; fi
exec "$BOOTSTRAP_TEST_PYTHON" "$@"
''', newline='\n')
            launcher.chmod(0o700)
            calls = root / 'calls.log'
            environment = os.environ.copy()
            environment.update({
                'TG_BOOTSTRAP_CACHE': cache.as_posix(),
                'BOOTSTRAP_TEST_CALLS': calls.as_posix(),
                'BOOTSTRAP_TEST_PYTHON': Path(sys.executable).as_posix(),
            })
            version = '.'.join(map(str, sys.version_info[:3]))
            (root / 'dependencies.sh').write_text(f'export PYTHON_VERSION={version}\n')

            def run():
                return subprocess.run(
                    [bash, '--noprofile', '--norc', '-c',
                     'export PATH="$(cd "$1" && pwd):$PATH"; exec /bin/sh "$2" -c \'print("bootstrap-ready")\'',
                     'bootstrap-test', commands.as_posix(), (bootstrap / 'python').as_posix()],
                    env=environment, cwd=root, capture_output=True, text=True, timeout=20,
                )

            first = run()
            self.assertEqual(first.returncode, 0, first.stdout + first.stderr)
            self.assertIn('bootstrap-ready', first.stdout)
            self.assertIn('Creating virtualenv', first.stdout)
            self.assertTrue((cache / f'venv-{version}/bin/python').is_file())
            self.assertIn('-m venv', calls.read_text())
            calls.write_text('')
            second = run()
            self.assertEqual(second.returncode, 0, second.stdout + second.stderr)
            self.assertIn('bootstrap-ready', second.stdout)
            self.assertNotIn('Creating virtualenv', second.stdout)
            self.assertNotIn('-m venv', calls.read_text())
            self.assertNotIn('-m pip', calls.read_text())
            self.assertEqual(old_python.read_text(), '#!/bin/sh\nexit 88\n')


if __name__ == '__main__':
    unittest.main()
