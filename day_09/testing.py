#!/bin/python3

import sys
from dataclasses import dataclass
from enum import Enum
from typing import List

sys.setrecursionlimit(100000)
FILE = sys.argv[1] if len(sys.argv) > 1 else "input.txt"


def read_lines_to_maze() -> List[List[str]]:
    lines = []
    with open(FILE, "r", encoding="utf-8") as f:
        for line in f:
            line = line.strip()
            lines.append(list(line))

    return lines


def pretty_print_maze_state(maze_state):
    print("--- order is up down left right ---")
    for row in maze_state:
        for cell in row:
            print(cell, end=" ")
        print()
    print("--- order is up down left right ---")


def pretty_print_maze(maze):
    for row in maze:
        for cell in row:
            print(cell, end="")
        print()


def get(list, i):
    return list[i] if i >= 0 and i < len(list) else None


def get2(list, i, j):
    return (
        list[i][j] if i >= 0 and i < len(list) and j >= 0 and j < len(list[i]) else None
    )


class State(Enum):
    Unknown = 0
    Yes = 1
    No = 2

    def __str__(self):
        match self:
            case State.Unknown:
                val = "u"
            case State.Yes:
                val = "y"
            case State.No:
                val = "n"

        return f"{val}"


@dataclass
class Cell:
    up: State
    down: State
    left: State
    right: State

    def __str__(self):
        return f"{self.up}{self.down}{self.left}{self.right}"

    def num_unknowns(self) -> int:
        return sum(
            value == State.Unknown
            for value in (self.up, self.down, self.left, self.right)
        )

    def num_yes(self) -> int:
        return sum(
            value == State.Yes for value in (self.up, self.down, self.left, self.right)
        )

    def num_no(self) -> int:
        return sum(
            value == State.No for value in (self.up, self.down, self.left, self.right)
        )


def str_to_cell(val: str) -> Cell:
    match val:
        case "|":
            return Cell(State.Yes, State.Yes, State.No, State.No)
        case "-":
            return Cell(State.No, State.No, State.Yes, State.Yes)
        case "F":
            return Cell(State.No, State.Yes, State.No, State.Yes)
        case "7":
            return Cell(State.No, State.Yes, State.Yes, State.No)
        case "L":
            return Cell(State.Yes, State.No, State.No, State.Yes)
        case "J":
            return Cell(State.Yes, State.No, State.Yes, State.No)
        case ".":
            return Cell(State.Unknown, State.Unknown, State.Unknown, State.Unknown)
        case "#":
            return Cell(State.No, State.No, State.No, State.No)
        case _:
            raise ValueError(f"invalid maze char - {val}")


def cell_to_str(cell: Cell) -> str:
    up = cell.up
    down = cell.down
    left = cell.left
    right = cell.right

    if up == State.No and down == State.No and left == State.No and right == State.No:
        return "#"
    elif (
        up == State.Unknown
        or down == State.Unknown
        or left == State.Unknown
        or right == State.Unknown
    ):
        return "."
    elif up == State.No and down == State.No and left == State.No and right == State.No:
        return ""
    elif (
        up == State.Yes and down == State.Yes and left == State.No and right == State.No
    ):
        return "|"
    elif (
        up == State.No and down == State.No and left == State.Yes and right == State.Yes
    ):
        return "-"
    elif (
        up == State.No and down == State.Yes and left == State.No and right == State.Yes
    ):
        return "F"
    elif (
        up == State.No and down == State.Yes and left == State.Yes and right == State.No
    ):
        return "7"
    elif (
        up == State.Yes and down == State.No and left == State.No and right == State.Yes
    ):
        return "L"
    elif (
        up == State.Yes and down == State.No and left == State.Yes and right == State.No
    ):
        return "J"
    else:
        # For now fall back to an unknown...?
        return "."
        # raise ValueError(f"invalid cell - {cell}")


def solve_cell(cell: Cell) -> Cell:
    """Update a cell with 2 or less unknowns to what it must be."""

    num_yes = cell.num_yes()
    if num_yes != 2 and cell.num_no() != 2:
        raise ValueError("????")

    if num_yes == 2:
        default_cell = State.No
    else:
        default_cell = State.Yes

    up = default_cell if cell.up == State.Unknown else cell.up
    down = default_cell if cell.down == State.Unknown else cell.down
    left = default_cell if cell.left == State.Unknown else cell.left
    right = default_cell if cell.right == State.Unknown else cell.right

    return Cell(up, down, left, right)


def prefill_maze(maze: List[List[str]]):
    height = len(maze)
    width = len(maze[0])

    # Hard code the corners. I have some if statements for some tests though.
    if maze[0][0] == ".":
        maze[0][0] = "F"

    if maze[0][-1] == ".":
        maze[0][-1] = "7"

    if maze[-1][0] == ".":
        maze[-1][0] = "L"

    if maze[-1][-1] == ".":
        maze[-1][-1] = "J"

    # Crawl for places with obstructions on the edges - if there is one,
    # then it must be a corner piece facing away.
    for j in range(1, width - 1):
        if maze[0][j] == "#":
            if maze[0][j - 1] == ".":
                maze[0][j - 1] = "7"
            if maze[0][j + 1] == ".":
                maze[0][j + 1] = "F"

        if maze[-1][j] == "#":
            if maze[-1][j - 1] == ".":
                maze[-1][j - 1] = "J"
            if maze[-1][j + 1] == ".":
                maze[-1][j + 1] = "L"

    for i in range(1, height - 1):
        if maze[i][0] == "#":
            if maze[i - 1][0] == ".":
                maze[i - 1][0] = "L"
            if maze[i + 1][0] == ".":
                maze[i + 1][0] = "F"

        if maze[i][-1] == "#":
            if maze[i - 1][-1] == ".":
                maze[i - 1][-1] = "J"
            if maze[i + 1][-1] == ".":
                maze[i + 1][-1] = "7"


def candidate_shapes(cell: Cell):
    current = (cell.up, cell.down, cell.left, cell.right)
    result = []

    for shape in ("|", "-", "F", "7", "L", "J"):
        candidate = str_to_cell(shape)
        proposed = (candidate.up, candidate.down, candidate.left, candidate.right)

        if all(
            known == State.Unknown or known == value
            for known, value in zip(current, proposed)
        ):
            result.append(shape)

    return result


def record_cell_state(maze_state, undo_log, y, x):
    cell = maze_state[y][x]
    undo_log.append((y, x, Cell(cell.up, cell.down, cell.left, cell.right)))


def rollback_maze_state(maze_state, undo_log, mark):
    while len(undo_log) > mark:
        y, x, previous = undo_log.pop()
        maze_state[y][x] = previous


class LoopTracker:
    DIRECTIONS = (
        ("up", -1, 0, "down", 0),
        ("down", 1, 0, "up", 1),
        ("left", 0, -1, "right", 2),
        ("right", 0, 1, "left", 3),
    )

    def __init__(self, height, width, expected_size):
        self.width = width
        self.expected_size = expected_size
        self.parent = list(range(height * width))
        self.size = [1] * (height * width)
        self.history = []

    def find(self, node):
        while self.parent[node] != node:
            node = self.parent[node]
        return node

    def add_edge(self, first, second):
        first_root = self.find(first)
        second_root = self.find(second)

        if first_root == second_root:
            return self.size[first_root] != self.expected_size

        if self.size[first_root] < self.size[second_root]:
            first_root, second_root = second_root, first_root

        self.history.append(
            (second_root, first_root, self.size[first_root])
        )
        self.parent[second_root] = first_root
        self.size[first_root] += self.size[second_root]
        return False

    def snapshot(self):
        return len(self.history)

    def rollback(self, snapshot):
        while len(self.history) > snapshot:
            child, root, old_size = self.history.pop()
            self.parent[child] = child
            self.size[root] = old_size

    def initialize(self, maze_state):
        for y, row in enumerate(maze_state):
            for x, cell in enumerate(row):
                for side, dy, dx, opposite_side, _ in self.DIRECTIONS:
                    value = getattr(cell, side)
                    ny, nx = y + dy, x + dx
                    neighbor = get2(maze_state, ny, nx)

                    if neighbor is None:
                        if value == State.Yes:
                            return False
                        continue

                    opposite_value = getattr(neighbor, opposite_side)
                    if (
                        value != State.Unknown
                        and opposite_value != State.Unknown
                        and value != opposite_value
                    ):
                        return False

                    if (dy > 0 or dx > 0) and value == State.Yes:
                        if opposite_value == State.Yes and self.add_edge(
                            y * self.width + x, ny * self.width + nx
                        ):
                            return False

        return True

    def observe_cell(self, maze_state, y, x, before):
        cell = maze_state[y][x]

        for side, dy, dx, opposite_side, index in self.DIRECTIONS:
            value = getattr(cell, side)
            ny, nx = y + dy, x + dx
            neighbor = get2(maze_state, ny, nx)

            if neighbor is None:
                if value == State.Yes:
                    return False
                continue

            opposite_value = getattr(neighbor, opposite_side)
            if (
                value != State.Unknown
                and opposite_value != State.Unknown
                and value != opposite_value
            ):
                return False

            if (
                before[index] != State.Yes
                and value == State.Yes
                and opposite_value == State.Yes
                and self.add_edge(y * self.width + x, ny * self.width + nx)
            ):
                return False

        return True


def set_cell_side(maze_state, undo_log, i, j, side, value):
    cell = maze_state[i][j]
    if getattr(cell, side) == value:
        return False

    if undo_log is not None:
        record_cell_state(maze_state, undo_log, i, j)
    setattr(cell, side, value)
    return True


def try_solve_maze_state(maze_state, undo_log=None, loop_tracker=None):
    height = len(maze_state)
    width = len(maze_state[0])

    while True:
        changes = 0
        for i in range(height):
            for j in range(width):
                curr = maze_state[i][j]
                before = (curr.up, curr.down, curr.left, curr.right)
                if curr.num_unknowns() > 0 and (
                    curr.num_no() == 2 or curr.num_yes() == 2
                ):
                    if undo_log is not None:
                        record_cell_state(maze_state, undo_log, i, j)
                    maze_state[i][j] = solve_cell(curr)
                    changes += 1
                elif curr.num_unknowns() > 0:
                    if curr.up == State.Unknown:
                        top = get2(maze_state, i - 1, j)
                        if top is None:
                            changes += set_cell_side(
                                maze_state, undo_log, i, j, "up", State.No
                            )
                        elif top.down != State.Unknown:
                            changes += set_cell_side(
                                maze_state, undo_log, i, j, "up", top.down
                            )

                    if curr.down == State.Unknown:
                        bottom = get2(maze_state, i + 1, j)
                        if bottom is None:
                            changes += set_cell_side(
                                maze_state, undo_log, i, j, "down", State.No
                            )
                        elif bottom.up != State.Unknown:
                            changes += set_cell_side(
                                maze_state, undo_log, i, j, "down", bottom.up
                            )

                    if curr.left == State.Unknown:
                        left = get2(maze_state, i, j - 1)
                        if left is None:
                            changes += set_cell_side(
                                maze_state, undo_log, i, j, "left", State.No
                            )
                        elif left.right != State.Unknown:
                            changes += set_cell_side(
                                maze_state, undo_log, i, j, "left", left.right
                            )

                    if curr.right == State.Unknown:
                        right = get2(maze_state, i, j + 1)
                        if right is None:
                            changes += set_cell_side(
                                maze_state, undo_log, i, j, "right", State.No
                            )
                        elif right.left != State.Unknown:
                            changes += set_cell_side(
                                maze_state, undo_log, i, j, "right", right.left
                            )

                if loop_tracker is not None and not loop_tracker.observe_cell(
                    maze_state, i, j, before
                ):
                    return False

        if changes == 0:
            return maze_state


def search_maze_state(maze_state, should_have_seen, undo_log, loop_tracker):
    entry_mark = len(undo_log)
    loop_mark = loop_tracker.snapshot()

    if try_solve_maze_state(maze_state, undo_log, loop_tracker) is False:
        rollback_maze_state(maze_state, undo_log, entry_mark)
        loop_tracker.rollback(loop_mark)
        return False

    branch_y = -1
    branch_x = -1
    branch_candidates = None

    for i, row in enumerate(maze_state):
        for j, cell in enumerate(row):
            if cell.num_unknowns() == 0:
                continue

            candidates = candidate_shapes(cell)
            if not candidates:
                rollback_maze_state(maze_state, undo_log, entry_mark)
                loop_tracker.rollback(loop_mark)
                return False

            if branch_candidates is None or len(candidates) < len(branch_candidates):
                branch_y = i
                branch_x = j
                branch_candidates = candidates
                if len(branch_candidates) == 1:
                    break
        if branch_candidates is not None and len(branch_candidates) == 1:
            break

    if branch_candidates is None:
        if verify_finished_maze(maze_state, should_have_seen):
            return True
        rollback_maze_state(maze_state, undo_log, entry_mark)
        loop_tracker.rollback(loop_mark)
        return False

    for shape in branch_candidates:
        branch_mark = len(undo_log)
        branch_loop_mark = loop_tracker.snapshot()
        before = (
            maze_state[branch_y][branch_x].up,
            maze_state[branch_y][branch_x].down,
            maze_state[branch_y][branch_x].left,
            maze_state[branch_y][branch_x].right,
        )
        record_cell_state(maze_state, undo_log, branch_y, branch_x)
        maze_state[branch_y][branch_x] = str_to_cell(shape)

        if not loop_tracker.observe_cell(
            maze_state, branch_y, branch_x, before
        ):
            rollback_maze_state(maze_state, undo_log, branch_mark)
            loop_tracker.rollback(branch_loop_mark)
            continue

        if search_maze_state(
            maze_state, should_have_seen, undo_log, loop_tracker
        ):
            return True

        rollback_maze_state(maze_state, undo_log, branch_mark)
        loop_tracker.rollback(branch_loop_mark)

    rollback_maze_state(maze_state, undo_log, entry_mark)
    loop_tracker.rollback(loop_mark)
    return False


def fill_maze(
    maze: List[List[str]], fill_all=False, should_have_seen=0
) -> List[List[Cell]] | None:
    height = len(maze)
    width = len(maze[0])
    prefill_maze(maze)

    maze_state: List[List[Cell]] = []

    for i in range(height):
        row = []
        for j in range(width):
            row.append(str_to_cell(maze[i][j]))
        maze_state.append(row)

    try_solve_maze_state(maze_state)

    if not fill_all:
        return maze_state

    loop_tracker = LoopTracker(height, width, should_have_seen)
    if not loop_tracker.initialize(maze_state):
        return None

    undo_log = []
    if search_maze_state(
        maze_state, should_have_seen, undo_log, loop_tracker
    ):
        return maze_state
    return None


def convert_maze_state(maze_state, maze):
    for i in range(len(maze_state)):
        for j in range(len(maze_state[0])):
            try:
                maze[i][j] = cell_to_str(maze_state[i][j])
            except ValueError as e:
                raise ValueError(f"error {e} at {i, j}")


def get_maze_from_state(maze_state):
    height = len(maze_state)
    width = len(maze_state[0])
    maze: List[List[str]] = []

    for i in range(height):
        row = []
        for j in range(width):
            row.append(cell_to_str(maze_state[i][j]))
        maze.append(row)

    return maze


def score_maze(maze) -> int:
    result = 0
    for i in range(len(maze)):
        for j in range(len(maze[0])):
            curr = maze[i][j]
            factor = 1 + i + (j * 1000)
            score = 0
            match curr:
                case "|":
                    score += 2
                case "-":
                    score += 3
                case "F":
                    score += 5
                case "7":
                    score += 7
                case "L":
                    score += 11
                case "J":
                    score += 13
                case ".":
                    pass
                case "#":
                    pass
                case _:
                    raise ValueError(f"invalid maze char - {curr}")
            result += score * factor
    return result


def verify_finished_maze(maze_state, should_have_seen):
    """Just walk the entire maze basically from 0, 0; if it reaches 0, 0 again and walks every non-obstruction, then we must have done it."""

    seen = set()
    to_visit = [(0, 0)]

    # pretty_print_maze(get_maze_from_state(maze_state))
    # print("---------------------------")
    # pretty_print_maze_state(maze_state)
    # print("---------------------------")

    while to_visit:
        y, x = to_visit.pop()
        seen.add((y, x))

        deltas = []

        match cell_to_str(maze_state[y][x]):
            case "|":
                deltas = [(-1, 0), (1, 0)]
            case "-":
                deltas = [(0, -1), (0, 1)]
            case "F":
                deltas = [(1, 0), (0, 1)]
            case "7":
                deltas = [(1, 0), (0, -1)]
            case "L":
                deltas = [(-1, 0), (0, 1)]
            case "J":
                deltas = [(-1, 0), (0, -1)]
            case ".":
                return False
            case "#":
                return False
            case _:
                raise ValueError(f"invalid maze char")

        for dy, dx in deltas:
            ny, nx = dy + y, dx + x

            if not (
                ny >= 0 and ny < len(maze_state) and nx >= 0 and nx < len(maze_state[0])
            ):
                # It's invalid if this happens, you're walking into a wall.
                return False

            candidate: Cell = maze_state[ny][nx]

            # We have to ensure that the direction we're moving is valid.
            if dy < 0 and candidate.down != State.Yes:
                # For example, if we're moving up, the candidate cell must accept
                # us moving up.
                return False
            if dy > 0 and candidate.up != State.Yes:
                return False
            if dx < 0 and candidate.right != State.Yes:
                return False
            if dx > 0 and candidate.left != State.Yes:
                return False

            if (ny, nx) in seen:
                continue

            to_visit.append((ny, nx))

    return len(seen) == should_have_seen


def part_one():
    maze = read_lines_to_maze()
    answer = 0

    # Shapes:
    # - # (obstruction)
    # - . (damaged trace)
    # - | (vertical trace)
    # - - (horizontal)
    # - F / 7 / L / J (corner)
    #
    # We also know that all tiles connect EXACTLY two directions.

    # I'm guessing we're going to have to solve everything later...
    # probably the assumption of exactly 2 won't hold?
    # But for now we only need to solve... parts of it? We can assume
    # corners? Or maybe BFS/DFS is actually needed.

    maze_state = fill_maze(maze)

    # pretty_print_maze_state(maze_state)

    convert_maze_state(maze_state, maze)

    # pretty_print_maze(maze)

    answer = score_maze(maze)

    print(f"Part 1: {answer}")


def part_two():
    maze = read_lines_to_maze()
    answer = 0

    num_non_obstructions = 0
    for i in range(len(maze)):
        for j in range(len(maze[0])):
            if maze[i][j] != "#":
                num_non_obstructions += 1

    maze_state = fill_maze(maze, fill_all=True, should_have_seen=num_non_obstructions)
    if maze_state is None:
        print("maze state is none...")
        return
    convert_maze_state(maze_state, maze)
    # pretty_print_maze(maze)

    answer = score_maze(maze)

    print(f"Part 2: {answer}")


part_one()
part_two()
