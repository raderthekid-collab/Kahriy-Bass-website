#!/usr/bin/env python3
"""Inlines src/ files into src/map/Install.lua -> paste/InstallMap.lua (one paste for Studio)."""
import os, re

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

def read(rel):
    with open(os.path.join(ROOT, rel), encoding="utf-8") as f:
        return f.read()

def long_string(text):
    level = 1
    while ("]" + "=" * level + "]") in text:
        level += 1
    eq = "=" * level
    # a newline right after the opening bracket is dropped by Lua, so add one to keep text exact
    return "[" + eq + "[\n" + text + "]" + eq + "]"

def main():
    template = read("src/map/Install.lua")
    out = re.sub(r"^--@@MODULE:(\S+)$", lambda m: read(m.group(1)).rstrip("\n"), template, flags=re.M)
    out = re.sub(r"--@@STRING:(\S+)", lambda m: long_string(read(m.group(1))), out)
    os.makedirs(os.path.join(ROOT, "paste"), exist_ok=True)
    path = os.path.join(ROOT, "paste", "InstallMap.lua")
    with open(path, "w", encoding="utf-8") as f:
        f.write(out)
    print(f"wrote {os.path.relpath(path, ROOT)} ({len(out.splitlines())} lines)")

if __name__ == "__main__":
    main()
