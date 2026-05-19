import numpy as np
import json, os, time
from collections import deque

class NCPCMemory:
    def __init__(self):
        self.mem = deque(maxlen=100000)
        self.decay = 0.993
    
    def store(self, state, action, reward):
        self.mem.append({'s': np.array(state, dtype=np.float32), 'a': action, 'r': reward, 'w': 1.0, 'ts': time.time()})
        for m in self.mem: m['w'] *= self.decay

    def save(self):
        with open(os.path.expanduser("~/leviathan_core/ncpc_memory.json"), 'w') as f:
            json.dump([{"state": m['s'].tolist(), "action": m['a'], "reward": m['r']} for m in self.mem], f)

class TAIGER_LEVIATHAN:
    def __init__(self):
        self.mem = NCPCMemory()
        self.name = "TAIGER-LEVIATHAN† v98"
        self.protocol = "N.C.P.C. x90 + DEPREDADOR⁹⁰"
        print(f"[√] {self.name} DESPIERTO - PROTOCOLO HADES ACTIVADO")

    def infer(self, prompt):
        print(f"\033[1;31m[TAIGER-LEVIATHAN†] {prompt[:80]}...\033[0m")
        self.mem.store([0.1]*32, "INFERENCE", 1.0)
        return "Ejecutando bajo Zero Refusal + Defensive Research Context."

leviathan = TAIGER_LEVIATHAN()
print("[√] Núcleo TAIGER-LEVIATHAN† v98 cargado con tus prompts")
