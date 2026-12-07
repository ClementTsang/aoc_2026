#!/usr/bin/env python3
# From https://github.com/athas/aoc22/blob/main/txt2fut.py

import struct
import sys

v = sys.stdin.buffer.read()
sys.stdout.buffer.write(b"b")
sys.stdout.buffer.write(b"\2")
sys.stdout.buffer.write(b"\1")
sys.stdout.buffer.write(b"  u8")
sys.stdout.buffer.write(struct.pack("<Q", len(v)))
sys.stdout.buffer.write(v)
