#!/bin/python3

import heapq
import sys
from collections import deque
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


def dijkstra(map: List[List[str]], start: Tuple[int, int]):
    """
    Returns the distances of each point and paths.
    """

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

            distance = curr_distance + 1

            if distance < distances[neighbour]:
                distances[neighbour] = distance
                paths[neighbour] = curr
                heapq.heappush(queue, (distance, neighbour))

    return (distances, paths)


def a_star(
    map: List[List[str]],
    start: List[Tuple[int, int]],
    end: List[Tuple[int, int]],
    precomputed_distances: Dict[Tuple[int, int], int],
):
    def heuristic(curr):
        return max(precomputed_distances[c] for c in curr)

    queue: List = []
    a_new_start = tuple(start)
    a_new_end = tuple(end)
    # Store the estimated cost and estimated cost (f, g, state), where f = g + h
    heapq.heappush(queue, (heuristic(start), 0, a_new_start))
    seen = set()

    while queue:
        f, g, current = heapq.heappop(queue)

        if current == a_new_end:
            return g

        if current in seen:
            continue

        seen.add(current)

        for dy, dx in ((-1, 0), (1, 0), (0, -1), (0, 1)):
            new_state = tuple(
                (
                    (ny, nx)
                    if (
                        (ny := dy + y) >= 0
                        and ny < len(map)
                        and (nx := dx + x) >= 0
                        and nx < len(map[ny])
                        and map[ny][nx] != "#"
                    )
                    else (y, x)
                )
                for (y, x) in current
            )

            if new_state not in seen:
                f = g + 1 + heuristic(new_state)
                heapq.heappush(queue, (f, g + 1, new_state))


def part_one():
    lines = read_lines_to_list()
    answer = 1
    maps = parse_maps(lines)

    # Just BFS each map...? For each robot..?
    # I'm going to have to implement Dijkstra or A* aren't I.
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
    # ---
    # - Hm, what about this - run dijkstra once for each map with weight 0,
    #   find the best path for each, then bump the weights for each map by 999.
    #   Then for each of the best paths, "apply" it to the corresponding path
    #   and subtract 1 or something.
    # ---
    # - Hm no I don't think it's that, it doesn't work :/
    # - In theory I could just make it so we just control each one at the same time...?
    # - Would BFS suffice?
    # - Oh jeez this is really slow...
    # - Hm okay maybe now we A*? And the heuristic saves us...?
    # - Oh god this is still slow and blows up in memory... let's prune some useless stuff we're storing...

    # At least it's per-map and not all maps at once...
    for map in maps:
        starts = []
        ends = []
        precomputed_distances = {}
        for i in range(len(map)):
            for j in range(len(map[i])):
                c = map[i][j]
                if c == "@":
                    _, end = bfs(map, (i, j))
                    # Note: YOU WANT DISTANCES TO THE END. NOT START.
                    # THIS IS WHAT 2 HOURS OF DEBUGGING LOOKS LIKE AHHHHHHHHHHHHH
                    distances, _ = dijkstra(map, end)
                    if distances is None:
                        raise ValueError("DIJKSTRA NONE WHAT")
                    starts.append((i, j))
                    ends.append(end)

                    for k, v in distances.items():
                        if v != 999999:
                            precomputed_distances[k] = v

        path_length = a_star(map, starts, ends, precomputed_distances)
        if path_length is None:
            raise ValueError("A* NONE WHAT")
        answer *= path_length

    print(f"Part 2: {answer}")


part_one()
part_two()
