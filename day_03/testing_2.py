#!/bin/python3

import sys
from itertools import combinations
from typing import List

sys.setrecursionlimit(100000)
FILE = sys.argv[1] if len(sys.argv) > 1 else "input.txt"


def read_lines_to_list() -> List[List[str]]:
    lines: List[List[str]] = []
    with open(FILE, "r", encoding="utf-8") as f:
        for line in f:
            line = line.strip()
            lines.append(list(line))

    return lines


def get_trees() -> set:
    lines = read_lines_to_list()
    trees = set()

    for row in range(len(lines)):
        for col in range(len(lines[row])):
            if lines[row][col] == "#":
                # Adds it as a complex number.
                # Alternatively, can do row + col * 1j
                trees.add(complex(row, col))

    return trees


def part_one():
    answer = 0
    trees = get_trees()
    seen = set()

    for a, b in combinations(trees, 2):
        if a.imag == b.imag or a.real == b.real:
            diff = a - b
            c = a - diff * 1j
            d = b - diff * 1j

            if c in trees and d in trees:
                seen.add(tuple(sorted([a, b, c, d], key=lambda p: (p.real, p.imag))))

    answer = len(seen)
    print(f"Part 1: {answer}")


def part_two():
    answer = 0
    trees = get_trees()
    seen = set()

    for a, b in combinations(trees, 2):
        diff = a - b
        c = a - diff * 1j
        d = b - diff * 1j

        if c in trees and d in trees:
            seen.add(tuple(sorted([a, b, c, d], key=lambda p: (p.real, p.imag))))

    answer = len(seen)

    print(f"Part 2: {answer}")


part_one()
part_two()
