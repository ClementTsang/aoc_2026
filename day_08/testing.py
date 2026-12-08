#!/bin/python3

import math
import sys
from dataclasses import dataclass
from typing import Dict, List, Tuple

sys.setrecursionlimit(100000)
FILE = sys.argv[1] if len(sys.argv) > 1 else "input.txt"


def read_lines_to_list() -> List[str]:
    lines: List[str] = []
    with open(FILE, "r", encoding="utf-8") as f:
        for line in f:
            line = line.strip()
            lines.append(line)

    return lines


@dataclass
class Password:
    seed: str
    start: int
    length: int


def parse_input(lines: List[str]) -> Password:
    seed = lines[0].split(" ")[-1]
    start = int(lines[1].split(" ")[-1])
    length = int(lines[2].split(" ")[-1])
    return Password(seed, start, length)


def part_one():
    lines = read_lines_to_list()
    pw = parse_input(lines)

    curr = pw.seed

    itx = 0
    step = 1
    while len(curr) < pw.start:
        to_add = curr[itx : itx + step][::-1]
        curr = curr + to_add

        itx += 1
        step += 1

    to_add = curr[itx : itx + step][::-1]
    curr = curr + to_add
    password = curr[pw.start - 1 : pw.start - 1 + pw.length]

    print(f"Part 1: {password}")


def part_two():
    lines = read_lines_to_list()
    password = ""
    pw = parse_input(lines)
    wow = 100000000000000

    # My first thought was there was some cycle, since it almost
    # felt like there was a slow/fast pattern somewhere... but no lol.
    # I also stared at the test inputs for some pattern but nope.
    #
    # TL;DR use triangular numbers, we're growing by 1, 2, 3... etc.
    # The nth triangular number is equal to n(n+1) / 2. We can
    # also get the step something is added using the triangular root.
    # More info: https://en.wikipedia.org/wiki/Triangular_number
    #
    # To better illustrate what's happening (when accounting for 0-index):
    # step 0: take 1 character from 0..1, store it in seed_len + 1..seed_len + 2
    # step 1: take 2 characters from 1..3, store it in seed_len + 2..seed_len + 4
    # step 2: take 3 characters from 2..5, store it in seed_len + 4..seed_len + 7
    # step 3: take 4 characters from 3..7, store it in seed_len + 7..seed_len + 11
    # ...
    # So, the mapping for step `n` is [n..(2n + 1)] -> [(seed_len + (n * (n + 1)) / 2 + 1)..(seed_len + (n * (n + 1)) / 2 + 1 + n)]
    # But wait! This doesn't account for the reverse step! Since the _entire_ string is reversed,
    # that means it's more like:
    # [2n..(n - 1)] -> [(seed_len + (n * (n + 1)) / 2 + 1)..(seed_len + (n * (n + 1)) / 2 + 1 + n)]
    #
    # So:
    # [2n..(n - 1)] -> [(seed_len + (n * (n + 1)) / 2 + 1)..(seed_len + (n * (n + 1)) / 2 + 1 + n)]
    # for step `n`, `n` is zero-indexed. Or in other words,
    # for some index, offset in row `n` by `o`, then:
    # index = seed_len + (n * (n + 1)) / 2 + 1 + o = 2n - o
    def recurse(index: int) -> str:
        if index < len(pw.seed):
            return pw.seed[index]

        # Accounts for the seed length being part of the string index length.
        curr = index - len(pw.seed)

        # Get the triangular root, which inverts n(n+1) / 2,
        # solving for n - or in other words, this is our "step"
        # when going forward, or the row in the triangle, that
        # includes the current index.
        triangular_root = int(math.sqrt(8 * curr + 1) - 1) // 2

        # Now that we know the row, using the fact that n(n+1) / 2,
        # we need to figure out how far we're offset from that row
        # for our current number (since we rounded down).
        #
        # For example, if we were finding 50, the triangular root
        # is ~9.51 -> 9. 9 * 10 / 2 = 45; that means we're the 5th
        # value on the _10th_ row.
        row_start = (triangular_root * (triangular_root + 1)) // 2
        offset = curr - row_start

        # We have to handle that things are reversed here, as well
        # as determine what our next index to explore is. From above,
        # we determined that it's therefore just `2n - o`!
        next_index = 2 * triangular_root - offset

        return recurse(next_index)

    password = "".join(
        (recurse(i + wow) for i in range(pw.start - 1, pw.length + pw.start - 1))
    )
    print(f"Part 2: {password}")


part_one()
part_two()
