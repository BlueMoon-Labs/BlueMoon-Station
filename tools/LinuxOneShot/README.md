This is @Cyberboss rage code

The goal is a one stop solution for hosting /tg/station on linux via Docker. Will not work with Docker on Windows.

This requires Docker with the `docker-compose` command to be installed on your system. See ubuntu instructions [here](https://docs.docker.com/engine/install/ubuntu/#install-using-the-repository). If you fail to find the `docker-ce` package refer to [this StackOverflow answer](https://unix.stackexchange.com/a/363058).

Some basic configuration options in `docker-compose.yml` before starting:
- Change TGS_ADMIN_CKEY to your ckey so you may have initial control over the server.
- TGS_SCHEMA_MAJOR_VERSION and TGS_SCHEMA_MINOR_VERSION are fallback values for
  older schemas without an initial revision row. Current BlueMoon schemas seed
  version 5.13 themselves. Existing databases require their actual migrations.
- Copy `.env.example` to `.env` and set `MYSQL_ROOT_PASSWORD` to a private random
  hexadecimal password (for example, `python3 -c "import secrets; print(secrets.token_hex(32))"`).
  Compose requires this value and uses it consistently for MariaDB and TGS.
  The `.env` file is ignored by Git. For an existing database, use its current
  password: changing this environment variable does not rotate stored credentials.
- Set `TGS_ADMIN_PASSWORD` in `.env` to a different private password of at least
  15 characters. SetupProgram replaces TGS's factory password before creating
  an instance and uses the configured password on later connections. For an
  existing installation with a factory password, supply a new private password:
  Rebuild the setup image with `docker-compose build setup` before running
  `docker-compose up setup`, so SetupProgram replaces the factory password.
  If you already use a custom
  password of at least 15 characters, supply that password. If your custom
  password is shorter, change it through TGS first, then put the new value in `.env`.
- Change TGS_BYOND to set the initial BYOND version.
- Ports are mapped in the form `<external>:<internal>` NEVER change the internal port. If you want to prevent a service from being exposed, delete/comment out the entire line.
	- The first (3306) is bound to localhost for MariaDB administration.
	- The second (1337) is the exposed DreamDaemon port
	- The third (5000) is bound to localhost for the TGS API. Use an HTTPS reverse
      proxy if remote administration is required.
- Change TGS_REPO to set the repository used. Note, this must be a /tg/ derivative from at least 2019 that implements the latest TGS [DreamMaker API](https://github.com/tgstation/tgstation-server#integrating). Repositories that follow tgstation/tgstation will have this automatically. It also must contain a prefixed SQL schema setup file.

The TGS service includes `SYS_PTRACE` so `gcore` can attach to DreamDaemon for
watchdog dumps. Existing containers must be recreated to gain the capability:
`docker compose up -d --no-deps --force-recreate tgs` (this interrupts the game).
See [dump troubleshooting](../../docs/server-recovery.md) if attachment still fails.

To launch, change to this directory and run `docker-compose up`. The initial setup will take a long time. If that fails, Ctrl+C out, run `docker-compose down`, remove `./TGS_Instances` and `./Database`, and try again. Once setup is complete, you can either leave the terminal running, or `Ctrl+C` out (this will stop DreamDaemon) and run `docker-compose -d` to run it in the background.

What it does:

- Starts mariadb with the data files in `./Database` on localhost port 3306
- Installs and starts Tgs4 (using latest stable docker tag, no HTTPS) on localhost port 5000. Configuration in `./TGS_Config`, logs in `./TGS_Logs`.
- Configures a TGS instance for tgstation in `./TGS_Instances` (SetupProgram)
	- The instance is configured to autostart
	- Repo is cloned from the origin specified in the `docker-compose.yml`
	- BYOND version is set to the latest one specified in the `docker-compose.yml`
	- A script will be run to setup dependencies. This does the following every time the game is built:
		- Reads dependency information from `dependencies.sh` in the root of the repository
		- Installs the following necessary packages into the TGS image
			- Rust/cargo
			- git
			- cmake
			- grep
			- g++-6
			- g++-6-multilib
			- mysql-client
			- libmariadb-dev:i386
			- libssl-dev:i386
		- Builds rust-g in `./TGS_Instances/main/Configuration/EventScripts/rust-g` and copies the artifact to the game directory.
		- Builds BSQL in `./TGS_Instances/main/Configuration/EventScripts/BSQL` and copies the artifact to the game directory.
		- Sets up `./TGS_Instances/main/Configuration/GameStaticFiles/config` with the initial repository config.
		- Sets up `./TGS_Instances/main/Configuration/GameStaticFiles/data`.
		- If it doesn't exist, create the `ss13_db` database on the mariadb server and populate it with the repository's.
	- Start DreamDaemon and configure it to autostart and keep it running via TGS.
	- Updates will be pulled from the default repository branch and deployed every hour

What it DOESN'T do:

- Configure sane MariaDB security
- TGS Test merging
- TGS Chat bots
- Handle updating BYOND versions
- Handle updating the database schema
- Manage additional TGS users or permissions
- Provide HTTPS for TGS
- Expose the DB to the internet UNLESS you have port 3306 forwarded for some ungodly reason
- Port forward or setup firewall rules for DreamDaemon or TGS
- Notify you of TGS errors past initial setup
- Keep MariaDB logs
- Backup ANYTHING
- Pretend like it's a long term solution

This is enough to host a production level server !!!IN THEORY!!! This script guarantees nothing and comes with no warranty

You can change the TGS_BYOND and TGS_REPO variables when setting up the first time. But further configuration must be done with TGS itself.

You can connect to TGS with [Tgstation.Server.ControlPanel](https://github.com/tgstation/Tgstation.Server.ControlPanel/releases) (Binaries provided for windows, must be compiled manually on Linux).
- Connect to `http://localhost:5000`. Use plain HTTP only for this local endpoint,
  log in as `admin`, and use the `TGS_ADMIN_PASSWORD` configured in `.env`.

You should learn how to manually setup TGS if you truly want control over what your server does.

You have been warned.

SetupProgram now targets .NET 10 LTS. Its Docker image uses the corresponding
supported SDK. Its legacy TGS client uses patched Newtonsoft.Json; the framework
provides System.Text.Encodings.Web instead of the vulnerable legacy package. Check these
with `dotnet list SetupProgram/SetupProgram.csproj package --vulnerable --include-transitive`.
The precompile script disables command tracing, passes database passwords through
the MySQL process environment, and restricts the generated database config to its owner.
For an older deployment, stop builds before replacing the active instance's
`Configuration/EventScripts/PreCompile.sh` through TGS configuration management
with this repository's `SetupProgram/PreCompile.sh`. Updating the checkout alone
does not replace the installed event script. Rerunning SetupProgram also leaves
the script unchanged when an instance already exists. Then rotate any database
password recorded in previous deployment logs. Check the `$include` directives in
the active instance's `Configuration/GameStaticFiles/config/config.txt` to find
the database config actually loaded by the game. This repository includes
`entries/dbconfig.txt`, so its active path is
`Configuration/GameStaticFiles/config/entries/dbconfig.txt`. Before editing that
file, set its permissions to `0600` with `chmod 600 <path-to-active-dbconfig.txt>`.
In that active `entries/dbconfig.txt`, uncomment `SQL_ENABLED` and set
`ADDRESS mariadb`, `PORT 3306`, `FEEDBACK_DATABASE ss13_db`,
`FEEDBACK_LOGIN root`, and `FEEDBACK_TABLEPREFIX SS13_` for the bundled database.
Set `FEEDBACK_PASSWORD` to the rotated `MYSQL_ROOT_PASSWORD` from `.env`;
preserve any other credentials your deployment needs. Use the actual host,
database, user and table prefix if you customized them. `PreCompile.sh` writes
`entries/dbconfig.txt` for new BlueMoon installations. Older installed copies may
still write the unused `config/dbconfig.txt`; copy those settings into the active
`entries/dbconfig.txt` and update the installed script.
Then recreate TGS with `docker-compose up -d --force-recreate tgs`
to load the new database credentials from `.env` before resuming builds. A plain
container restart does not update its environment.
After a Release build, run `python3 tools/LinuxOneShot/test_security.py` from the
repository root to check credential validation without contacting TGS. Set
`DOTNET_EXE` if the .NET executable is not on `PATH`.
