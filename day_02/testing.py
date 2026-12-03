#!/bin/python3

import sys
from collections import Counter
from itertools import cycle, islice, permutations
from typing import List

sys.setrecursionlimit(100000)
FILE = sys.argv[1] if len(sys.argv) > 1 else "input.txt"


def read_lines_to_list() -> List[str]:
    lines: List[str] = []
    with open(FILE, "r", encoding="utf-8") as f:
        for line in f:
            line = line.strip()
            lines.extend(list(line))

    return lines


def part_one():
    lines = read_lines_to_list()
    answer = 0

    pattern = cycle(list("roygbv"))

    for instruction in lines:
        next(pattern)
        index = next((i for i, w in enumerate(pattern) if w == instruction))
        list(islice(pattern, 5))
        answer += index + 1

    print(f"Part 1: {answer}")


def part_two():
    lines = read_lines_to_list()
    counter = Counter(lines)
    best_answer = 0

    for program_components in permutations(counter.items()):
        program = []
        for i, c in program_components:
            program.extend([i] * c)

        answer = 0
        pattern = cycle(list("roygbv"))

        for instruction in program:
            next(pattern)
            index = next((i for i, w in enumerate(pattern) if w == instruction))
            list(islice(pattern, 5))
            answer += index + 1
        best_answer = max(best_answer, answer)

    print(f"Part 2: {best_answer}")


part_one()
part_two()
