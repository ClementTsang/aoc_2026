#!/bin/python3

import sys
from typing import Dict, List, Tuple

sys.setrecursionlimit(100000)
FILE = sys.argv[1] if len(sys.argv) > 1 else "input.txt"


def read_lines_to_list() -> List[List[str]]:
    lines: List[List[str]] = []
    with open(FILE, "r", encoding="utf-8") as f:
        for line in f:
            line = line.strip()
            lines.append(list(line))

    return lines


def part_one():
    lines = read_lines_to_list()
    height = len(lines)
    width = len(lines[0])
    answer = 0

    for i in range(height):
        for j in range(width):
            curr = lines[i][j]

            if curr == ".":
                continue

            # check if a square can be formed from this corner if it's a #

            for k in range(i + 1, height):
                diff = k - i
                if (
                    lines[k][j] == "#"
                    and j + diff < width
                    and lines[i][j + diff] == "#"
                    and lines[k][j + diff] == "#"
                ):
                    answer += 1

    print(f"Part 1: {answer}")


def part_two():
    lines = read_lines_to_list()
    height = len(lines)
    width = len(lines[0])
    answer = 0
    seen = set()

    for i in range(height):
        for j in range(width):
            curr = lines[i][j]

            if curr == ".":
                continue

            # check if a square can be formed from this corner if it's a #.
            # given we can "rotate", it means we need to do a bit of a search
            # for a bunch of right + down - if we find one, then apply the offset
            # but rotated.

            for k in range(i + 1, height):
                for l in range(0, width):
                    # This is the "upper-right-most" corner.
                    if lines[k][l] != "#":
                        continue

                    i_diff = k - i
                    j_diff = l - j

                    # There should thus be 2 more corners:
                    a_y = k + j_diff
                    a_x = l - i_diff

                    b_y = i + j_diff
                    b_x = j - i_diff

                    if (
                        a_y >= 0
                        and a_y < height
                        and a_x >= 0
                        and a_x < width
                        and lines[a_y][a_x] == "#"
                    ) and (
                        b_y >= 0
                        and b_y < height
                        and b_x >= 0
                        and b_x < width
                        and lines[b_y][b_x] == "#"
                    ):
                        corners = frozenset(
                            tuple(
                                sorted(
                                    [
                                        (i, j),
                                        (k, l),
                                        (a_y, a_x),
                                        (b_y, b_x),
                                    ]
                                )
                            )
                        )
                        if corners not in seen:
                            answer += 1
                            seen.add(corners)

    print(f"Part 2: {answer}")


part_one()
part_two()
