#!/bin/python3

import sys
from typing import List

FILE = sys.argv[1] if len(sys.argv) > 1 else "input.txt"


def read_lines_to_list() -> List[str]:
    lines: List[str] = []
    with open(FILE, "r", encoding="utf-8") as f:
        for line in f:
            line = line.strip()
            lines.append(line)

    return lines


def explore(barcode: str) -> int:
    # Logic:
    # - Try smallest to largest sequence lengths
    # - Try "overlaying" the sequence on top - if it fails, move on
    #   If we come across a "?", we can ignore it.
    for sequence_length in range(1, len(barcode) + 1):
        current_sequence = ["!"] * sequence_length

        checking = 0
        invalid = False
        while checking < len(barcode):
            # print(
            #     f"checking barcode part {barcode[checking:checking + sequence_length]}, with sequence {"".join(current_sequence)}"
            # )
            for i in range(0, sequence_length):

                if checking + i >= len(barcode):
                    break

                if barcode[checking + i] == "?":
                    continue
                elif current_sequence[i] == "!":
                    current_sequence[i] = barcode[checking + i]
                elif barcode[checking + i] == current_sequence[i]:
                    continue
                else:
                    invalid = True
                    break

            checking += sequence_length

            if invalid:
                break
        else:
            return sequence_length

    return 9999999


def part_one():
    lines = read_lines_to_list()
    answer = 0

    for barcode in lines:
        sequence_len = explore(barcode)
        # print(f"{barcode} - {sequence_len}")
        answer += sequence_len

    print(f"Part 1: {answer}")


def part_two():
    lines = read_lines_to_list()
    answer = 0

    barcode = "".join(lines)
    answer = explore(barcode)

    print(f"Part 2: {answer}")


part_one()
part_two()
