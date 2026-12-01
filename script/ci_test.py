#!/usr/bin/env python3
"""Bound a stalled CI test runner and keep native diagnostics before stopping it."""
import argparse
import os
from pathlib import Path
import selectors
import signal
import subprocess
import sys
import time


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--idle-seconds', type=float, default=90)
    parser.add_argument('--build-idle-seconds', type=float, default=600)
    parser.add_argument('--diagnostics', type=Path, default=Path('dist/ci-diagnostics'))
    parser.add_argument('command', nargs=argparse.REMAINDER)
    args = parser.parse_args()
    command = args.command[1:] if args.command[:1] == ['--'] else args.command
    if not command or min(args.idle_seconds, args.build_idle_seconds) <= 0:
        parser.error('provide a command and positive idle limits')
    args.diagnostics.mkdir(parents=True, exist_ok=True)
    process = subprocess.Popen(command, stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                               start_new_session=True, bufsize=0)
    selector = selectors.DefaultSelector()
    selector.register(process.stdout, selectors.EVENT_READ)
    last_output = time.monotonic()
    testing = False
    tail = b''
    with (args.diagnostics / 'tests.log').open('wb') as log:
        while selector.get_map():
            for key, _ in selector.select(timeout=0.5):
                chunk = os.read(key.fileobj.fileno(), 65536)
                if not chunk:
                    selector.unregister(key.fileobj)
                    continue
                log.write(chunk); log.flush()
                sys.stdout.buffer.write(chunk); sys.stdout.buffer.flush()
                last_output = time.monotonic()
                combined = tail + chunk
                testing |= b'Testing Library Version' in combined
                tail = combined[-4096:]
            limit = args.idle_seconds if testing else args.build_idle_seconds
            if process.poll() is None and time.monotonic() - last_output > limit:
                print('CI test runner stalled without output; collecting native stacks', flush=True)
                snapshot = subprocess.run(['ps', '-axo', 'pid=,ppid=,comm='], capture_output=True, text=True, check=True).stdout
                (args.diagnostics / 'processes.txt').write_text(snapshot)
                rows = [line.strip().split(None, 2) for line in snapshot.splitlines()]
                descendants = {process.pid}
                while True:
                    expanded = descendants | {int(row[0]) for row in rows if len(row) == 3 and int(row[1]) in descendants}
                    if expanded == descendants:
                        break
                    descendants = expanded
                for row in rows:
                    if len(row) == 3 and int(row[0]) in descendants and any(s in row[2] for s in ('swiftpm-testing', '.xctest', 'METATRONPackageTests')):
                        try:
                            subprocess.run(['sample', row[0], '2', '1', '-file', str(args.diagnostics / ('sample-' + row[0] + '.txt'))], timeout=15, check=False)
                        except subprocess.TimeoutExpired:
                            print('Native sample exceeded its diagnostic time limit', flush=True)
                os.killpg(process.pid, signal.SIGTERM)
                try:
                    process.wait(timeout=5)
                except subprocess.TimeoutExpired:
                    os.killpg(process.pid, signal.SIGKILL); process.wait()
                return 124
    return process.wait()


if __name__ == '__main__':
    sys.exit(main())
