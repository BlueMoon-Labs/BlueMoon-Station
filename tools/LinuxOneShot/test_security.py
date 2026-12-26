"""Check bootstrap credentials and precompile logs without deploying TGS."""

import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest


class BootstrapCredentialsTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.dotnet = os.environ.get("DOTNET_EXE") or shutil.which("dotnet")
        cls.assembly = Path(__file__).parent / "SetupProgram/bin/Release/net10.0/SetupProgram.dll"
        if not cls.dotnet or not cls.assembly.exists():
            raise unittest.SkipTest("Build SetupProgram in Release with .NET 10 first")

    def run_bootstrap(self, password):
        environment = os.environ.copy()
        for key in ("TGS_ADMIN_PASSWORD", "TGS_REPO", "TGS_BYOND"):
            environment.pop(key, None)
        if password is not None:
            environment["TGS_ADMIN_PASSWORD"] = password
        return subprocess.run(
            [self.dotnet, str(self.assembly)], env=environment,
            capture_output=True, text=True, timeout=10,
        )

    def test_missing_or_short_password_fails_before_network_access(self):
        for password in (None, "", "short", " " * 20):
            with self.subTest(password_length=len(password or "")):
                result = self.run_bootstrap(password)
                self.assertEqual(result.returncode, 4)
                self.assertIn("Set TGS_ADMIN_PASSWORD", result.stdout)
                self.assertNotIn("Attempting to reestablish", result.stdout)
                self.assertEqual(result.stderr, "")

    def test_private_password_is_not_logged(self):
        password = "test-only-credential-value"
        result = self.run_bootstrap(password)
        self.assertEqual(result.returncode, 1)
        self.assertIn("TGS_REPO", result.stdout)
        self.assertNotIn(password, result.stdout + result.stderr)


class PrecompileCredentialsTests(unittest.TestCase):
    def test_password_stays_out_of_logs_and_command_arguments(self):
        bash = os.environ.get("BASH_EXE") or shutil.which("bash")
        if not bash:
            self.skipTest("Bash is required for the precompile regression test")
        script = Path(__file__).parent / "SetupProgram/PreCompile.sh"
        with tempfile.TemporaryDirectory() as temporary:
            root = Path(temporary)
            repository = root / "repository"
            work = root / "instance/Configuration"
            commands = root / "commands"
            for directory in (repository / "config/entries", repository / "SQL", work,
                              root / "instance/GameStaticFiles", commands):
                directory.mkdir(parents=True, exist_ok=True)
            (repository / "dependencies.sh").write_text(
                "RUST_G_VERSION=test\nRUST_G_COMMIT=test-commit\nRUST_G_TOOLCHAIN_VERSION=test-toolchain\n",
                newline="\n",
            )
            (repository / "config/entries/dbconfig.txt").write_text("old config\n")
            (repository / "SQL/schema.sql").write_text("-- fixture\n")
            bootstrap = repository / "tools/bootstrap/node"
            bootstrap.parent.mkdir(parents=True)
            bootstrap.write_text("#!/bin/bash\nexit 0\n", newline="\n")
            (repository / "tgui/bin").mkdir(parents=True)
            (repository / "tgui/bin/tgui").touch()
            (work / "rust-g/target/i686-unknown-linux-gnu/release").mkdir(parents=True)
            (work / "rust-g/target/i686-unknown-linux-gnu/release/librust_g.so").touch()

            # No real package installation, repository fetching, builds or SQL.
            stubs = {
                "git": 'if [ "$*" = "rev-parse HEAD" ]; then echo test-commit; fi\n',
                "rustup": 'case " $* " in *" test-toolchain "*) exit 0 ;; *) exit 89 ;; esac\n',
                "cargo": "exit 0\n",
                "sudo": "exit 0\n",
                "mysqlshow": '[ "$MYSQL_PWD" = "$EXPECTED_PASSWORD" ] || exit 88\n'
                             'printf "mysqlshow %s\\n" "$*" >> "$CALL_LOG"\n',
                "mysql": '[ "$MYSQL_PWD" = "$EXPECTED_PASSWORD" ] || exit 88\n'
                         'printf "mysql %s\\n" "$*" >> "$CALL_LOG"\n',
            }
            for name, body in stubs.items():
                command = commands / name
                command.write_text("#!/bin/bash\n" + body, newline="\n")
                command.chmod(0o700)
            bootstrap.chmod(0o700)
            password = "test-only space * \\n literal-password"
            environment = os.environ.copy()
            environment.update({
                "MYSQL_ROOT_PASSWORD": password,
                "EXPECTED_PASSWORD": password,
                "CALL_LOG": (root / "calls.log").as_posix(),
                "TGS_ADMIN_CKEY": "testadmin",
                "TGS_PREFIXED_SCHEMA_FILE": "SQL/schema.sql",
                "TGS_SCHEMA_MAJOR_VERSION": "5",
                "TGS_SCHEMA_MINOR_VERSION": "0",
            })
            result = subprocess.run(
                [bash, "--noprofile", "--norc", "-c",
                 'export PATH="$(cd "$1" && pwd):$PATH"; exec /bin/bash -x "$2" "$3"',
                 "test-precompile", commands.as_posix(),
                 script.resolve().as_posix(), repository.as_posix()],
                cwd=work, env=environment, capture_output=True, text=True, timeout=20,
            )
            self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
            self.assertNotIn(password, result.stdout + result.stderr)
            self.assertNotIn("literal-password", result.stdout + result.stderr)
            arguments = (root / "calls.log").read_text()
            self.assertEqual(len(arguments.splitlines()), 4)
            self.assertNotIn(password, arguments)
            self.assertNotIn("--password", arguments)
            config = root / "instance/GameStaticFiles/config/entries/dbconfig.txt"
            self.assertIn("FEEDBACK_PASSWORD " + password + "\n", config.read_text())
            if os.name != "nt":
                self.assertEqual(config.stat().st_mode & 0o777, 0o600)


if __name__ == "__main__":
    unittest.main()
