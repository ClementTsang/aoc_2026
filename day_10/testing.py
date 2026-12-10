#!/bin/python3

import heapq
import sys
from collections import defaultdict, deque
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


def parse_maps(lines) -> List[List[List[str]]]:
    curr_map = []
    maps = []

    for line in lines:
        if line == "":
            maps.append(curr_map)
            curr_map = []
        else:
            row = list(line)
            curr_map.append(row)

    maps.append(curr_map)
    return maps


# Return the cost and where the end is.
def bfs(map: List[List[str]], start: Tuple[int, int]) -> Tuple[int, Tuple[int, int]]:
    steps = 0

    to_visit = deque([(start, 0)])
    visited = dict()

    while to_visit:
        curr, distance = to_visit.popleft()
        visited[curr] = distance

        y, x = curr

        if map[y][x] == "S":
            return (distance, (y, x))

        steps += 1

        for dy, dx in ((-1, 0), (1, 0), (0, -1), (0, 1)):
            ny, nx = (dy + y, dx + x)

            if (
                ny >= 0
                and ny < len(map)
                and nx >= 0
                and nx < len(map[ny])
                and (ny, nx) not in visited
                and map[ny][nx] != "#"
            ):
                to_visit.append(((ny, nx), distance + 1))

    return (-1, (-1, -1))


def dijkstra(map: List[List[Tuple[str, int]]], start: Tuple[int, int]):
    distances = {(j, i): 999999 for j in range(len(map)) for i in range(len(map[j]))}
    distances[start] = 0

    paths: Dict[Tuple[int, int], Tuple[int, int] | None] = {
        (j, i): None for j in range(len(map)) for i in range(len(map[j]))
    }
    queue = [(0, start)]

    while queue:
        curr_distance, curr = heapq.heappop(queue)

        if curr_distance > distances[curr]:
            continue

        y, x = curr

        for dy, dx in ((-1, 0), (1, 0), (0, -1), (0, 1)):
            ny, nx = (dy + y, dx + x)
            neighbour = (ny, nx)

            if not (
                ny >= 0
                and ny < len(map)
                and nx >= 0
                and nx < len(map[ny])
                and map[ny][nx] != "#"
            ):
                continue

            _, neighbour_weight = map[ny][nx]
            distance = curr_distance + neighbour_weight

            if distance < distances[neighbour]:
                distances[neighbour] = distance
                paths[neighbour] = curr
                heapq.heappush(queue, (distance, neighbour))

    return (distances, paths)


def dijkstra_path(paths: Dict, target: Tuple[int, int]) -> List[Tuple[int, int]]:
    path = []

    current = target
    while current is not None:
        path.append(current)
        current = paths[current]

    return path[::-1]


def part_one():
    lines = read_lines_to_list()
    answer = 1
    maps = parse_maps(lines)

    # Just BFS each map...? For each robot..?
    # I'm going to have to implement Dijkstra aren't I.
    for map in maps:
        map_sum = 0

        for i in range(len(map)):
            for j in range(len(map[i])):
                c = map[i][j]
                if c == "@":
                    distance, _ = bfs(map, (i, j))
                    map_sum += distance

        answer *= map_sum

    print(f"Part 1: {answer}")


def part_two():
    lines = read_lines_to_list()
    answer = 1
    maps = parse_maps(lines)

    # Of course it wouldn't just be blind BFS :/
    #
    # Hm, first thought was oh, could we just BFS individually,
    # get all paths, and find the lowest, but the problem
    # is that once it reaches the shelter it can leave it.
    # So you need a path that either finishes them all at the same
    # time (unlikely) or throw instructions it can't follow so
    # it rams into a corner/is not affected (wow this is like those
    # 2 game challenges lol).

    # Thoughts:
    # - What if we Dijkstra? And weigh any path that solves it less...
    # - That _might_ actually handle the "oops it might move out" case...
    # - Ugh I have a feeling I'm gonna need Dijkstra regardless... I knew it...
    #
    # - Hm, what about this - run dijkstra once for each map with weight 0,
    #   find the best path for each, then bump the weights for each map by 999.
    #   Then for each of the best paths, "apply" it to the corresponding path
    #   and subtract 1 or something.

    # At least it's per-map and not all maps at once...
    for map in maps:

        # Let's test it out, get a map and assign weights of 0...
        weighted_map = []
        for row in map:
            tmp_row = []
            for cell in row:
                tmp_row.append((cell, 0))
            weighted_map.append(tmp_row)

        first_pass_info = []
        for i in range(len(map)):
            for j in range(len(map[i])):
                c = map[i][j]
                if c == "@":
                    _, paths = dijkstra(weighted_map, (i, j))
                    _, end = bfs(map, (i, j))

                    path = dijkstra_path(paths, end)

                    first_pass_info.append(
                        (
                            (i, j),  # Starting node,
                            end,  # Ending node,
                            path,  # Best path
                        )
                    )

        # Take advantage of the fact that all the mazes are the "same"
        # when it comes to size I think, and the starting area is always
        # the corner, so you can just shift it based on the diff of S.
        # Note that you have to shift each path for EVERY maze!
        adjusted_nodes = defaultdict(int)
        for start_a, _, path_a in first_pass_info:
            for start_b, _, _ in first_pass_info:
                dy = start_a[0] - start_b[0]
                dx = start_a[1] - start_b[1]

                for y, x in path_a:
                    ny = y + dy
                    nx = x + dx
                    adjusted_nodes[(ny, nx)] += 1

        print(adjusted_nodes)
        for i in range(len(weighted_map)):
            for j in range(len(weighted_map[i])):
                cell, _ = weighted_map[i][j]
                new_weight = 999 - adjusted_nodes[(j, i)]
                weighted_map[i][j] = (cell, new_weight)
        print(weighted_map)

        map_sums = []
        for start, end, _ in first_pass_info:
            _, paths = dijkstra(weighted_map, start)
            path = dijkstra_path(paths, end)
            map_sums.append(len(path))

        print(map_sums)
        answer *= min(map_sums)

    print(f"Part 2: {answer}")


part_one()
part_two()
