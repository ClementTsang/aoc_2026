#!/bin/python3

import sys
from collections import defaultdict
from dataclasses import dataclass
from enum import Enum
from typing import Dict, List, Tuple

FILE = sys.argv[1] if len(sys.argv) > 1 else "input.txt"


def read_lines_to_list() -> List[str]:
    lines: List[str] = []
    with open(FILE, "r", encoding="utf-8") as f:
        for line in f:
            line = line.strip()
            lines.append(line)

    return lines


class InstructionType(Enum):
    RELATIVE = 1
    ABSOLUTE = 2
    BETWEEN = 3


@dataclass
class Instruction:
    instruction_type: InstructionType
    # Only set if instruction type is ABSOLUTE
    coordinates: Tuple[int, int] = (-1, -1)
    # Only set if instruction type is BETWEEN
    between: Tuple[str, str] = ("?", "?")
    # Only set if instruction type is RELATIVE
    relative: Tuple[int, int, str] = (-1, -1, "?")


def parse_instructions(lines: List[str]) -> Dict[str, List[Instruction]]:
    instructions = defaultdict(list)

    for line in lines:
        splits = line.split(" ")
        name = splits[0]
        if splits[2] == "at":
            ty = InstructionType.ABSOLUTE
            x, y = splits[3].split(",", 1)
            instructions[name].append(
                Instruction(instruction_type=ty, coordinates=(int(x), int(y)))
            )
        elif splits[2] == "between":
            ty = InstructionType.BETWEEN
            a = splits[3]
            b = splits[5]
            instructions[name].append(
                Instruction(instruction_type=ty, between=((a, b)))
            )
        else:
            ty = InstructionType.RELATIVE
            x, y = splits[2].split(",", 1)
            location = splits[4]
            instructions[name].append(
                Instruction(instruction_type=ty, relative=(int(x), int(y), location))
            )

    return instructions


def search(curr: str, instructions: Dict[str, List[Instruction]]) -> Tuple[int, int]:
    # You can kind of just cheat and take the first one for this...
    curr_instruction = instructions[curr][0]

    match curr_instruction.instruction_type:
        case InstructionType.ABSOLUTE:
            return curr_instruction.coordinates
        case InstructionType.BETWEEN:
            a, b = curr_instruction.between

            a_coords = search(a, instructions)
            b_coords = search(b, instructions)

            return ((a_coords[0] + b_coords[0]) // 2, (a_coords[1] + b_coords[1]) // 2)
        case InstructionType.RELATIVE:
            x_offset, y_offset, where = curr_instruction.relative

            where_coords = search(where, instructions)
            return (x_offset + where_coords[0], y_offset + where_coords[1])


# Holy moly I haven't written this since uni.
#
# Just as a reminder to myself on how the heck this works:
# - A is the coefficient matrix, b is the constants vector.
# - Build an augmented matrix with A and b
# - Forward-elimination to move zeroes below the diagonal, so you end up in row echelon form.
# - Back-substitution to solve from bottom-up now that we only have one unknown variable at the bottom row.
def gaussian_elimination(A, b):
    rows = len(b)
    cols = len(A[0])

    M = [row[:] + [b[i]] for i, row in enumerate(A)]

    # Require this since otherwise we dbz :/
    pivot_row = 0
    pivots = []

    for col in range(cols):
        if pivot_row >= rows:
            break

        best = max(range(pivot_row, rows), key=lambda i: abs(M[i][col]))
        if abs(M[best][col]) <= 0:
            continue

        M[pivot_row], M[best] = M[best], M[pivot_row]
        pivots.append((pivot_row, col))

        for i in range(pivot_row + 1, rows):
            factor = M[i][col] / M[pivot_row][col]
            for j in range(col, cols + 1):
                M[i][j] -= factor * M[pivot_row][j]

        pivot_row += 1

    x = [0] * cols
    for r, col in reversed(pivots):
        sum_ax = sum(M[r][j] * x[j] for j in range(col + 1, cols))
        x[col] = (M[r][cols] - sum_ax) / M[r][col]

    return x


def solve(target: str, instructions: Dict[str, List[Instruction]]) -> Tuple[int, int]:
    # We just do Gaussian elimination to solve this :/

    A = []
    b_x = []
    b_y = []

    variable_set = set()
    for val, entry in instructions.items():
        variable_set.add(val)
        for inst in entry:
            match inst.instruction_type:
                case InstructionType.ABSOLUTE:
                    pass
                case InstructionType.RELATIVE:
                    variable_set.add(inst.relative[2])
                case InstructionType.BETWEEN:
                    variable_set.update(inst.between)

    variables = list(variable_set)
    rows = len(variables)

    # We want to map the variable names -> index for easy lookup
    # when we initialize our matrix.
    var_indices = {v: i for i, v in enumerate(variables)}

    for val, entry in instructions.items():
        for inst in entry:
            row = [0] * rows
            match inst.instruction_type:
                case InstructionType.ABSOLUTE:
                    # Since this is basically "val = (x, y)",
                    # this is just equal to val = x or y

                    row[var_indices[val]] = 1
                    A.append(row)
                    b_x.append(inst.coordinates[0])
                    b_y.append(inst.coordinates[1])
                case InstructionType.RELATIVE:
                    # This is val = where + (dx, dy).
                    # As such, this is equal to val - where = dx or dy.

                    x_offset, y_offset, where = inst.relative
                    row[var_indices[val]] = 1
                    row[var_indices[where]] = -1

                    A.append(row)
                    b_x.append(x_offset)
                    b_y.append(y_offset)
                case InstructionType.BETWEEN:
                    # This is val = (a + b) / 2
                    # So, for 2val - a - b = 0

                    a, b = inst.between
                    row[var_indices[val]] += 2
                    row[var_indices[a]] -= 1
                    row[var_indices[b]] -= 1

                    A.append(row)
                    b_x.append(0)
                    b_y.append(0)

    solved_x = gaussian_elimination(A, b_x)
    solved_y = gaussian_elimination(A, b_y)

    return (int(solved_x[var_indices[target]]), int(solved_y[var_indices[target]]))


def part_one():
    lines = read_lines_to_list()
    answer = 0

    instructions = parse_instructions(lines)
    target = "SHOVEL"

    # Just do a search I guess...?
    answer = search(target, instructions)

    print(f"Part 1: {answer[0]},{answer[1]}")


def part_two():
    lines = read_lines_to_list()
    answer = 0

    instructions = parse_instructions(lines)
    target = "X"

    if "X" not in instructions:
        print("There is no X target in your instructions, skipping part 2.")
        return

    answer = solve(target, instructions)

    if answer is not None:
        print(f"Part 2: {answer[0]},{answer[1]}")


part_one()
part_two()
