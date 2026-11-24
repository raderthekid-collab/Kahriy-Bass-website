#!/usr/bin/env python3
"""Runs every tests/*_spec.lua under a Lua runtime (lupa). Exit 1 on any failure."""
import glob, os, sys
import lupa

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
os.chdir(ROOT)

PRELUDE = r'''
local results = {passed = 0, failed = 0, failures = {}}
function describe(name, fn) _G.__suite = name; fn() end
function it(name, fn)
  local ok, err = pcall(fn)
  if ok then results.passed = results.passed + 1
  else results.failed = results.failed + 1
    table.insert(results.failures, (_G.__suite or "") .. " > " .. name .. ": " .. tostring(err)) end
end
function expect(actual)
  return {
    toBe = function(expected) if actual ~= expected then error("expected " .. tostring(expected) .. ", got " .. tostring(actual), 2) end end,
    toBeTruthy = function() if not actual then error("expected truthy, got " .. tostring(actual), 2) end end,
    toBeNil = function() if actual ~= nil then error("expected nil, got " .. tostring(actual), 2) end end,
    toBeBetween = function(lo, hi) if actual < lo or actual > hi then error(("expected %s in [%s,%s]"):format(actual, lo, hi), 2) end end,
  }
end
function load_module(path)
  local f = assert(io.open(path, "r")); local src = f:read("a"); f:close()
  local chunk = assert(load(src, "@" .. path))
  return chunk()
end
return results
'''

total_fail = 0
specs = sorted(glob.glob("tests/*_spec.lua"))
if len(sys.argv) > 1:
    specs = [s for s in specs if any(a in s for a in sys.argv[1:])]
for spec in specs:
    lua = lupa.LuaRuntime(unpack_returned_tuples=True)
    results = lua.execute(PRELUDE)
    lua.execute(open(spec).read())
    print(f"{spec}: {results.passed} passed, {results.failed} failed")
    for f in results.failures.values():
        print("   FAIL", f)
    total_fail += results.failed
print("ALL PASSED" if total_fail == 0 else f"{total_fail} FAILED")
sys.exit(1 if total_fail else 0)
