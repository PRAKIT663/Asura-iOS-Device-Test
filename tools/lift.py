"""Translate a small, original PowerPC register test using the pinned ps3recomp lifter."""
from pathlib import Path
import json
import struct
import subprocess
import sys

sdk = Path(sys.argv[1]).resolve()
output = Path(sys.argv[2]).resolve()
output.mkdir(parents=True, exist_ok=True)
# addi r3,r3,7 / xori r3,r3,59 / addi r3,r3,-3 / blr
words = (0x38630007, 0x6863003B, 0x3863FFFD, 0x4E800020)
binary = output / 'arithmetic.ppc'
binary.write_bytes(struct.pack('>4I', *words))
functions = output / 'functions.json'
functions.write_text(json.dumps([{'start': 0x10000, 'end': 0x10000 + binary.stat().st_size}]))
subprocess.run([sys.executable, str(sdk / 'tools/ppu_lifter.py'), str(binary), '--raw',
                '--base', '0x10000', '--functions', str(functions), '--single-file',
                '-j', '1', '-o', str(output)], check=True)
