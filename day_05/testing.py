#!/bin/python3

import sys
from itertools import product
from typing import List

sys.setrecursionlimit(100000)
FILE = sys.argv[1] if len(sys.argv) > 1 else "input.txt"


def read_buttons() -> List[str]:
    lines: List[str] = []
    with open(FILE, "r", encoding="utf-8") as f:
        for line in f:
            line = line.strip()
            lines.extend(line.split(" "))

    return lines


def handle_button(button: str, current_value: int) -> int:
    if len(button) == 3:
        return current_value * 10 + int(button[1])
    elif button.startswith("[*"):
        return current_value * int(button[2])
    elif button.startswith("[/"):
        return current_value // int(button[2])
    elif "->" in button:
        return int((str(current_value).replace(button[1], button[4])))
    elif button == "[oct]":
        return int(f"{current_value:o}")
    elif button == "[bksp]":
        s = str(current_value)[:-1]
        return int(s) if s else 0
    else:
        return 0


def part_one():
    buttons = read_buttons()
    answer = 0
    seen = set()

    for i in range(1, 4):
        for bs in product(buttons, repeat=i):
            value = 0
            for b in bs:
                value = handle_button(b, value)

            seen.add(value)

    answer = sum(v for v in seen)
    print(f"Part 1: {answer}")


def part_two():
    buttons = read_buttons()
    answer = 0
    seen = set()

    def sol(current):
        if current in seen:
            return
        else:
            seen.add(current)
            for b in buttons:
                new_value = handle_button(b, current)
                if new_value <= 9999:
                    sol(new_value)

    sol(0)
    answer = sum(v for v in seen)
    print(f"Part 2: {answer}")


part_one()
part_two()
