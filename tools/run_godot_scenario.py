"""Run one POSIX CI scenario with isolated saves and stop promptly on Godot errors.

Usage: python3 tools/run_godot_scenario.py --timeout 840 -- godot --headless
       --script res://tests/example.gd
The save directory is retained for diagnosis. Successful runs discard shader caches.
The Linux gameplay job uses this launcher; native Windows package checks are separate.
"""
import argparse
import codecs
import os
from pathlib import Path
import re
import selectors
import shutil
import signal
import subprocess
import sys
import tempfile
import time

ANSI = re.compile(r"\x1b\[[0-?]*[ -/]*[@-~]")
GODOT_ERROR = re.compile(
    r"^(?:SCRIPT )?ERROR:|^amdgpu: [^\n]*context is lost\."
    r"|^handle_crash: Program crashed with signal [0-9]+", re.MULTILINE
)


def stop_owned_processes(process):
    """The process group was created by this invocation, never an existing app."""
    if os.name == "posix":
        try:
            os.killpg(process.pid, signal.SIGTERM)
        except ProcessLookupError:
            pass
    elif process.poll() is None:
        process.terminate()
    try:
        process.wait(timeout=2)
    except subprocess.TimeoutExpired:
        if os.name == "posix":
            try:
                os.killpg(process.pid, signal.SIGKILL)
            except ProcessLookupError:
                pass
        else:
            process.kill()
        process.wait()
    # A descendant may ignore TERM even after the direct child has exited.
    if os.name == "posix":
        try:
            os.killpg(process.pid, signal.SIGKILL)
        except ProcessLookupError:
            pass


def run(command, timeout):
    cache = Path(os.environ.get("XDG_CACHE_HOME", Path.home() / ".cache"))
    base = Path(os.environ.get("XDG_DATA_HOME", cache / "harbortown-tests"))
    base.mkdir(parents=True, exist_ok=True)
    data = tempfile.mkdtemp(prefix="scenario-", dir=base)
    environment = os.environ.copy()
    environment["XDG_DATA_HOME"] = data
    environment["XDG_CONFIG_HOME"] = str(Path(data) / "config")
    environment["XDG_CACHE_HOME"] = str(Path(data) / "cache")
    print("Scenario user data: " + data, flush=True)
    try:
        process = subprocess.Popen(command, stdout=subprocess.PIPE,
                                   stderr=subprocess.STDOUT, env=environment,
                                   start_new_session=os.name == "posix")
    except OSError as error:
        print("Could not start scenario: " + str(error), file=sys.stderr)
        return 127
    decoder = codecs.getincrementaldecoder("utf-8")("replace")
    selector = selectors.DefaultSelector()
    selector.register(process.stdout, selectors.EVENT_READ)
    deadline = time.monotonic() + timeout
    error_seen = False
    abort_at = None
    reason = None
    line = ""
    try:
        while selector.get_map():
            now = time.monotonic()
            if now >= deadline:
                reason = "timeout"
                break
            if abort_at is not None and now >= abort_at:
                reason = "logged error"
                break
            for key, _ in selector.select(min(.1, max(0, deadline - now))):
                block = os.read(key.fd, 65536)
                if not block:
                    selector.unregister(key.fileobj)
                    continue
                decoded = decoder.decode(block)
                sys.stdout.write(decoded)
                sys.stdout.flush()
                line += decoded
                if GODOT_ERROR.search(ANSI.sub("", line)):
                    error_seen = True
                    # Preserve the following stack trace before terminating a hung test.
                    if abort_at is None:
                        abort_at = time.monotonic() + .3
                if "\n" in line:
                    line = line.rsplit("\n", 1)[-1]
        if reason is None and error_seen:
            reason = "logged error"
        if reason is not None:
            stop_owned_processes(process)
            # Pipes are now closed by our process group; retain buffered diagnostics.
            remainder = process.stdout.read()
            if remainder:
                sys.stdout.write(decoder.decode(remainder))
            print("\nScenario stopped: " + reason, flush=True)
        else:
            # A child may close stdout but continue running, so retain the deadline.
            try:
                process.wait(timeout=max(.001, deadline - time.monotonic()))
            except subprocess.TimeoutExpired:
                reason = "timeout"
                stop_owned_processes(process)
                print("\nScenario stopped: timeout", flush=True)
    except BaseException:
        stop_owned_processes(process)
        raise
    finally:
        selector.close()
        process.stdout.close()
    if reason == "timeout":
        return 124
    if error_seen:
        return 1
    code = process.returncode
    if code == 0:
        # Each run gets a new profile, so future runs cannot reuse this cache.
        profile = Path(data).absolute()
        for cache_dir in profile.glob("godot/app_userdata/*/shader_cache"):
            try:
                if cache_dir.resolve() == cache_dir and cache_dir.is_dir():
                    shutil.rmtree(cache_dir)
            except OSError as exc:
                print(f"Could not remove scenario shader cache: {exc}", file=sys.stderr)
    return code if code >= 0 else 128 - code


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--timeout", type=float, default=840)
    parser.add_argument("command", nargs=argparse.REMAINDER)
    args = parser.parse_args()
    command = args.command[1:] if args.command[:1] == ["--"] else args.command
    if not command:
        parser.error("a scenario command is required after --")
    if args.timeout <= 0:
        parser.error("--timeout must be positive")
    return run(command, args.timeout)


if __name__ == "__main__":
    sys.exit(main())
