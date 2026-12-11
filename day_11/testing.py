#!/bin/python3

import sys
from typing import Dict, List

sys.setrecursionlimit(100000)
FILE = sys.argv[1] if len(sys.argv) > 1 else "input.txt"


def read_lines_to_list() -> List[str]:
    lines: List[str] = []
    with open(FILE, "r", encoding="utf-8") as f:
        for line in f:
            line = line.strip()
            lines.append(line)

    return lines


def part_one():
    lines = read_lines_to_list()
    answer = 0

    acc = 2026
    for line in lines:
        rhs = line.split(" = ")[-1]
        tokens = rhs.split(" ")

        if "if" in tokens:
            op = tokens[5]
            value = tokens[6]

            if eval(f"acc {op} {value}"):
                acc = eval(f"{tokens[0]} {tokens[1]} {tokens[2]}")
        else:
            acc = eval(rhs)

    answer = acc
    print(f"Part 1: {answer}")


def part_two():
    lines = read_lines_to_list()
    answer = 0

    ranges = [(2026, 2026)]

    for line in lines[::-1]:
        rhs = line.split(" = ")[-1]
        tokens = rhs.split(" ")

        l = tokens[0]
        op = tokens[1]
        r = tokens[2]
        cond = None
        cond_val = 0

        new_ranges = []

        if len(tokens) > 3:
            # Must handle the if statement - this is basically an extra condition
            # while we iterate over the ranges.
            cond = tokens[5]
            cond_val = int(tokens[6])

        for low, high in ranges:
            if op == "+":
                new_low = low - int(r)
                new_high = high - int(r)
            else:
                new_low = int(l) - high
                new_high = int(l) - low

            if cond == "<":
                new_high = min(new_high, cond_val - 1)
            elif cond == ">":
                new_low = max(new_low, cond_val + 1)

            if new_low <= new_high:
                new_ranges.append((new_low, new_high))

            if cond == "<" and high >= max(low, cond_val):
                new_ranges.append((max(low, cond_val), high))

            if cond == ">" and low <= min(high, cond_val):
                new_ranges.append((low, min(high, cond_val)))

        # Collapse all ranges if possible.
        new_ranges.sort()
        i = 0
        while True:
            if (i + 1) >= len(new_ranges):
                break

            curr = new_ranges[i]
            after = new_ranges[i + 1]

            if after[0] <= curr[1] + 1:
                new_ranges.pop(i + 1)
                new_ranges[i] = (curr[0], max(curr[1], after[1]))
            else:
                i += 1

        ranges = new_ranges

    for low, high in ranges:
        answer += high - low + 1
    print(f"Part 2: {answer}")


part_one()
part_two()
