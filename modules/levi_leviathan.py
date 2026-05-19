#!/usr/bin/env python3
import sys, subprocess
a=sys.argv[1:]
if not a: print("TAIGER-LEVIATHAN|ALEX|PREDATOR_90"); sys.exit(0)
r=subprocess.run(a, capture_output=True, text=True)
print(r.stdout + r.stderr)