from __future__ import annotations

import queue
import re
import subprocess
import threading
import time
from pathlib import Path

from altirra_bridge import AltirraBridge


class BridgeServer:
    def __init__(self, executable: Path, timeout: float = 15.0):
        self.executable = Path(executable)
        self.timeout = timeout
        self.proc = None
        self.bridge = None
        self._startup = queue.Queue(maxsize=1)
        self._stderr_lines = []

    def _drain(self):
        assert self.proc is not None and self.proc.stderr is not None
        for line in self.proc.stderr:
            self._stderr_lines.append(line.rstrip())
            m = re.search(r"(?i)\[bridge\].*token-file:\s*(.+?)\s*$", line)
            if m:
                try:
                    self._startup.put_nowait(m.group(1).strip().strip('"'))
                except queue.Full:
                    pass

    def __enter__(self):
        if not self.executable.is_file():
            raise FileNotFoundError(self.executable)
        self.proc = subprocess.Popen(
            [str(self.executable), "--bridge=tcp:127.0.0.1:0", "--pacing=unlimited"],
            stdin=subprocess.DEVNULL,
            stdout=subprocess.DEVNULL,
            stderr=subprocess.PIPE,
            text=True,
            encoding="utf-8",
            errors="replace",
        )
        threading.Thread(target=self._drain, daemon=True).start()
        try:
            token_file = self._startup.get(timeout=self.timeout)
        except queue.Empty:
            self.close()
            raise RuntimeError("AltirraBridgeServer nie podal token-file.\n" + "\n".join(self._stderr_lines[-40:]))
        deadline = time.time() + self.timeout
        while time.time() < deadline and not Path(token_file).is_file():
            time.sleep(0.05)
        if not Path(token_file).is_file():
            self.close()
            raise RuntimeError(f"Brak pliku tokenu: {token_file}")
        self.bridge = AltirraBridge.from_token_file(token_file)
        self.bridge.ping()
        return self.bridge

    def close(self):
        if self.bridge is not None:
            try:
                try:
                    self.bridge.quit()
                finally:
                    self.bridge.close()
            except Exception:
                pass
            self.bridge = None
        if self.proc is not None:
            try:
                self.proc.wait(timeout=5)
            except subprocess.TimeoutExpired:
                self.proc.kill()
                self.proc.wait(timeout=5)
            self.proc = None

    def __exit__(self, exc_type, exc, tb):
        self.close()


def as_int(value):
    if isinstance(value, int):
        return value
    s = str(value).strip()
    if s.startswith("$"):
        return int(s[1:], 16)
    return int(s, 0)


def field_int(obj: dict, name: str) -> int:
    for key, value in obj.items():
        if key.lower() == name.lower():
            return as_int(value)
    raise KeyError(f"{name} not present in {sorted(obj)}")


def configure_stock(a: AltirraBridge, standard: str, rom: Path | None = None, basic: bool = False):
    a.pause()
    a.fresh()
    a.config("addons", "stock")
    a.config("machine", "800XL")
    a.config("memory", "64K")
    a.config("video", standard)
    a.config("basic", "true" if basic else "false")
    a.config("randmem", "false")
    a.config("randdelay", "false")
    a.config("fastboot", "false")
    if rom is not None:
        a.config("kernel", str(Path(rom).resolve()))
    return a.config()


def run_until_break(a: AltirraBridge, address: int, max_frames: int = 360):
    bp = a.bp_set(address)
    try:
        a.frame(max_frames)
        clock = a.clock()
        regs = a.regs()
        pc = as_int(regs["PC"])
        if pc != address:
            raise AssertionError(
                f"breakpoint ${address:04X} not reached; PC=${pc:04X}, clock={clock}"
            )
        return regs
    finally:
        try:
            a.bp_clear(bp)
        except Exception:
            pass
