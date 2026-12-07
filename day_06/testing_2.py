#!/bin/python3

import sys
from collections import defaultdict, deque
from typing import Dict, List, Set, Tuple

sys.setrecursionlimit(100000)
FILE = sys.argv[1] if len(sys.argv) > 1 else "input.txt"


def read_lines_to_list() -> List[str]:
    lines: List[str] = []
    with open(FILE, "r", encoding="utf-8") as f:
        for line in f:
            line = line.strip()
            lines.append(line)

    return lines


def get_distance(start: int, end: int, graph: Dict[int, Set[int]]) -> int:
    to_visit = deque([(start, 0)])
    visited = set([start])

    while to_visit:
        curr, distance = to_visit.popleft()

        for child in graph.get(curr, []):
            if child == end:
                return distance + 1

            if child not in visited:
                visited.add(child)
                to_visit.append((child, distance + 1))

    return 9999


def part_one():
    lines = read_lines_to_list()

    graph: Dict[int, Set[int]] = defaultdict(set)
    for line in lines:
        [id, lights] = line.split("-", 1)
        for l in lights.split(","):
            graph[int(id)].add(int(l))
            graph[int(l)].add(int(id))

    answer = 0

    # To find the center, find the node with the shortest max distances to every other node.
    best = 99999
    answer = -1
    for start in graph:
        biggest_distance = 0

        for end in graph:
            d = get_distance(start, end, graph)
            if d >= best:
                break

            biggest_distance = max(biggest_distance, d)
        else:
            if biggest_distance < best:
                answer = start
                best = biggest_distance

    print(f"Part 1: {answer}")


def part_two():
    lines = read_lines_to_list()

    graph: Dict[int, Set[int]] = defaultdict(set)
    for line in lines:
        [id, lights] = line.split("-", 1)
        for l in lights.split(","):
            graph[int(id)].add(int(l))
            graph[int(l)].add(int(id))

    # Basically, find the corners, then solve a linear system of eqeuations.
    corners = [point for point in graph if len(graph[point]) == 2]
    anchors = [(1, (47, 30)), (2, (29, 59)), (3, (56, 35))]

    top_left = None
    for corner in corners:
        results = set()
        for target, (y, x) in anchors:
            results.add(x + y - get_distance(corner, target, graph))

        if len(results) == 1:
            top_left = corner
            break
    assert top_left

    top_right = None
    for corner in corners:
        results = set()
        for target, (y, x) in anchors:
            results.add(x - y + get_distance(corner, target, graph))

        if len(results) == 1:
            top_right = corner
            break
    assert top_right

    # We then want to solve for the system of equations:
    # tl_x + tl_y = x + y - distance(tl, pt)
    # tr_x - tr_y = x - y + distance(tr, pt)
    # Let's now solve for the three corners for point 1
    tl = (30 + 47) - get_distance(top_left, 1, graph)
    tr = (30 - 47) + get_distance(top_right, 1, graph)

    # So, if we want to solve for top left coords:
    tl_x = (tl + tr - get_distance(top_left, top_right, graph)) // 2
    tl_y = tl - tl_x

    # Now top-right:
    tr_y = tl_y
    tr_x = tl_x + get_distance(top_left, top_right, graph)

    # Now solve for 2026. We get the distance of it with the top-left
    # and top-right coords. We then know that, like we mentioned earlier,
    # that tl_x + tl_y = x + y - distance(tl, pt) - so we can thus determine that
    # x + y = distance(tl, pt) + tl_x + tl_y. Similarly, for top-right,
    # we know that x - y = tr_x + tr_y - distance(tr, pt).
    # So just solve for y and then x!
    tl_distance = get_distance(top_left, 2026, graph)
    tr_distance = get_distance(top_right, 2026, graph)

    # x = tr_x - tr_y - tr_distance + y
    # y = tl_distance + tl_x + tl_y - x
    # = tl_distance + tl_x + tl_y - (tr_x - tr_y - tr_distance + y)
    # => 2y = tl_distance + tl_x + tl_y - tr_x + tr_y + tr_distance
    # => y = (tl_distance + tl_x + tl_y - tr_x + tr_y + tr_distance) // 2

    y = (tl_distance + tl_x + tl_y - tr_x + tr_y + tr_distance) // 2
    x = tr_x - tr_y - tr_distance + y

    print(f"Part 2: {y},{x}")


# part_one()
part_two()
