#!/usr/bin/env python3
"""Drive a quickemu guest through QMP and the QEMU guest agent.

Usage: guest.py VM_DIR ACTION [ARGS] [:: ACTION [ARGS] ...]

QMP actions (VM_DIR/qmp.sock, from extra_args="-qmp unix:VM_DIR/qmp.sock,server=on,wait=off"):
  shot FILE.png          screendump; half size when ImageMagick 'magick' is on PATH
  click X Y [W H]        absolute left click at pixel X,Y on a W x H screen (default 1920 1080)
  dclick X Y [W H]       double click
  move X Y [W H]         absolute pointer move
  key k1[+k2...] ...     send key combos, for example ret tab meta_l+spc
  type TEXT              type text with a US layout
  hmp CMD                human monitor command
  status | powerdown | quit
  wait SECONDS           pause between actions
Guest agent actions (VM_DIR/<name>-agent.sock, created by quickemu):
  ping                   exit 0 when the agent answers
  ps POWERSHELL          run PowerShell in a Windows guest, print its output, exit with its code
"""
import base64
import json
import os
import shutil
import socket
import subprocess
import sys
import time

SHIFTED = {
    "_": "minus", "@": "2", "!": "1", ":": "semicolon", "+": "equal", '"': "apostrophe",
    "?": "slash", "#": "3", "$": "4", "%": "5", "&": "7", "*": "8", "(": "9", ")": "0",
    "|": "backslash", "<": "comma", ">": "dot", "{": "bracket_left", "}": "bracket_right",
    "~": "grave_accent", "^": "6",
}
PLAIN = {
    " ": "spc", "-": "minus", ".": "dot", ",": "comma", "/": "slash", ";": "semicolon",
    "=": "equal", "'": "apostrophe", "\n": "ret", "\t": "tab", "\\": "backslash",
    "[": "bracket_left", "]": "bracket_right", "`": "grave_accent",
}


class Channel:
    """One JSON command channel: a QMP monitor or a guest agent."""

    def __init__(self, path, timeout=120, agent=False):
        self.sock = socket.socket(socket.AF_UNIX, socket.SOCK_STREAM)
        self.sock.settimeout(timeout)
        self.sock.connect(path)
        self.f = self.sock.makefile("rw")
        if agent:
            # Drop stale replies left in the agent channel by an earlier client
            sync = int(time.time()) & 0xFFFFFF
            self.send("guest-sync", id=sync)
            while self.reply() != sync:
                pass
        else:
            self.f.readline()
            self.cmd("qmp_capabilities")

    def send(self, name, **args):
        msg = {"execute": name}
        if args:
            msg["arguments"] = args
        self.f.write(json.dumps(msg) + "\n")
        self.f.flush()

    def reply(self):
        while True:
            line = self.f.readline()
            if not line:
                raise SystemExit("channel closed")
            r = json.loads(line)
            if "error" in r:
                raise SystemExit(f"error: {r['error']}")
            if "return" in r:
                return r["return"]

    def cmd(self, name, **args):
        self.send(name, **args)
        return self.reply()


def pointer(q, x, y, w, h):
    q.cmd("input-send-event", events=[
        {"type": "abs", "data": {"axis": "x", "value": int(x * 32767 / (w - 1))}},
        {"type": "abs", "data": {"axis": "y", "value": int(y * 32767 / (h - 1))}},
    ])


def click(q, count):
    for _ in range(count):
        for down in (True, False):
            q.cmd("input-send-event", events=[{"type": "btn", "data": {"down": down, "button": "left"}}])
            time.sleep(0.1)


def keys(q, names):
    q.cmd("send-key", keys=[{"type": "qcode", "data": k} for k in names])


def type_text(q, text):
    for ch in text:
        if ch.isupper():
            keys(q, ["shift", ch.lower()])
        elif ch.isalnum():
            keys(q, [ch])
        elif ch in PLAIN:
            keys(q, [PLAIN[ch]])
        elif ch in SHIFTED:
            keys(q, ["shift", SHIFTED[ch]])
        time.sleep(0.06)


def screendump(q, path):
    path = os.path.abspath(path)
    q.cmd("screendump", filename=path, format="png")
    if shutil.which("magick"):
        subprocess.run(["magick", path, "-resize", "50%", path], check=True)
    print(path)


def powershell(agent, script):
    encoded = base64.b64encode(script.encode("utf-16-le")).decode()
    pid = agent.cmd("guest-exec", path="powershell.exe", **{
        "arg": ["-NoProfile", "-NonInteractive", "-EncodedCommand", encoded],
        "capture-output": True,
    })["pid"]
    for _ in range(600):
        st = agent.cmd("guest-exec-status", pid=pid)
        if st.get("exited"):
            for k in ("out-data", "err-data"):
                if st.get(k):
                    sys.stdout.write(base64.b64decode(st[k]).decode("utf-8", "replace"))
            sys.exit(st.get("exitcode", 0))
        time.sleep(1)
    sys.exit("timeout")


def run(vm_dir, op, args, qmp):
    if op == "wait":
        time.sleep(float(args[0]))
    elif op == "ping":
        try:
            Channel(agent_socket(vm_dir), timeout=5, agent=True).cmd("guest-ping")
        except (OSError, SystemExit):
            sys.exit(1)
    elif op == "ps":
        powershell(Channel(agent_socket(vm_dir), timeout=20, agent=True), " ".join(args))
    elif op == "shot":
        screendump(qmp(), args[0])
    elif op in ("click", "dclick", "move"):
        x, y = int(args[0]), int(args[1])
        w, h = (int(args[2]), int(args[3])) if len(args) >= 4 else (1920, 1080)
        pointer(qmp(), x, y, w, h)
        if op != "move":
            time.sleep(0.15)
            click(qmp(), 2 if op == "dclick" else 1)
    elif op == "key":
        for combo in args:
            keys(qmp(), combo.split("+"))
            time.sleep(0.15)
    elif op == "type":
        type_text(qmp(), " ".join(args))
    elif op == "hmp":
        print(qmp().cmd("human-monitor-command", **{"command-line": " ".join(args)}))
    elif op == "status":
        print(qmp().cmd("query-status"))
    elif op == "powerdown":
        qmp().cmd("system_powerdown")
    elif op == "quit":
        qmp().cmd("quit")
    else:
        sys.exit(f"unknown action: {op}")


def agent_socket(vm_dir):
    return os.path.join(vm_dir, os.path.basename(os.path.normpath(vm_dir)) + "-agent.sock")


def main():
    if len(sys.argv) < 3:
        sys.exit(__doc__)
    vm_dir, words = sys.argv[1], sys.argv[2:] + ["::"]
    monitor = []

    def qmp():
        if not monitor:
            monitor.append(Channel(os.path.join(vm_dir, "qmp.sock")))
        return monitor[0]

    action = []
    for word in words:
        if word != "::":
            action.append(word)
        elif action:
            run(vm_dir, action[0], action[1:], qmp)
            action = []


if __name__ == "__main__":
    main()
