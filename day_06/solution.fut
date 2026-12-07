import "lib/github.com/diku-dk/sorts/radix_sort"
import "lib/github.com/diku-dk/sorts/merge_sort"
import "lib/github.com/diku-dk/segmented/segmented"

-- This is kind of cheating but I know from the input that
-- there is not going to be more than 10 lights. We'll initialize
-- these to all -1 as a sentinel value.
type instruction = {id: i64, children: [10]i64}

def build_i64 (acc: i64) (curr: u8) : i64 =
  if curr >= '0' && curr <= '9'
  then acc * 10 + i64.u8 (curr - '0')
  else acc

def parse_i64 (input: []u8) : i64 = foldl build_i64 0 input

def find_indices [n] (target: u8) (s: [n]u8) : []i64 =
  filter (\i -> s[i] == target) (iota n)

def sort_and_dedup [n] (xs: [n]i64) : []i64 =
  let sorted = merge_sort (<=) xs
  in map (.0)
         (filter (\(x, i) -> i == 0 || x != sorted[i - 1])
                 (zip sorted (iota n)))

def binary_search [n] (nodes: [n]instruction) (target: i64) : i64 =
  if target < 0
  then -1
  else let (lo, _) =
         loop (lo, hi) = (0, n)
         while lo < hi do
           let mid = lo + (hi - lo) / 2
           in if nodes[mid].id < target
              then (mid + 1, hi)
              else (lo, mid)
       in if lo < n && nodes[lo].id == target
          then lo
          else -1

def line_to_instruction (line: []u8) : instruction =
  -- Oh my god this sucks I regret this.
  -- So I need to basically crawl until I see the '-', then
  -- parse that. THEN I need to repeat this for every comma.

  let dash_index = (find_indices '-' line)[0]
  let comma_indices = find_indices ',' line
  let id = parse_i64 line[0:dash_index]
  let num_commas = length comma_indices
  let unsorted_children =
    tabulate 10 (\i ->
                   if i == 0
                   then if num_commas == 0
                        then parse_i64 line[dash_index + 1:]
                        else parse_i64 line[dash_index + 1:comma_indices[i]]
                   else if i < (length comma_indices)
                   then parse_i64 line[comma_indices[i - 1] + 1:comma_indices[i]]
                   else if i == (length comma_indices)
                   then parse_i64 line[comma_indices[i - 1] + 1:]
                   else -1)
  let children = radix_sort i64.num_bits i64.get_bit unsorted_children
  in {id, children}

def get_instructions [n] (input: [n]u8) : []instruction =
  let trimmed =
    if n > 0 && input[n - 1] == '\n'
    then input[0:n - 1]
    else input
  let m = length trimmed
  let newline_indices = find_indices '\n' trimmed
  let k = length newline_indices
  let starts = tabulate (k + 1) (\i -> if i == 0 then 0 else newline_indices[i - 1] + 1)
  let ends = tabulate (k + 1) (\i -> if i == k then m else newline_indices[i])
  let initial_instructions = map2 (\start end -> line_to_instruction trimmed[start:end]) starts ends
  let initial_sorted_instructions = merge_sort (\a b -> a.id <= b.id) initial_instructions
  -- But wait - we actually also need to iterate a SECOND time, because
  -- we need to add all pairs!

  let expanded_node_list: []i64 =
    expand (\i -> 1 + length i.children)
           (\i j -> if j == 0 then i.id else i.children[j - 1])
           initial_sorted_instructions
  let node_list = sort_and_dedup expanded_node_list
  let valid_nodes = filter (!= -1) node_list
  let reverse_edges =
    merge_sort (\(a, _) (b, _) -> a <= b)
               (filter (\(c, _) -> c != -1)
                       (flatten (map (\i -> map (\c -> (c, i.id)) i.children)
                                     initial_sorted_instructions)))
  let complete_nodes =
    map (\id ->
           let idx = binary_search initial_sorted_instructions id
           let base = if idx != -1 then initial_sorted_instructions[idx].children else []
           let valid_base = filter (!= -1) base
           -- Grab any reverse edges pointing to `id`
           let rev = map (.1) (filter (\(c, _) -> c == id) reverse_edges)
           let all_nbrs = sort_and_dedup (valid_base ++ rev)
           in { id = id
              , children = tabulate 10 (\j -> if j < length all_nbrs then all_nbrs[j] else -1)
              })
        valid_nodes
  in complete_nodes

-- This assumes the nodes are sorted!
def bfs [n] (adjacency_matrix: [n][10]i64) (start_idx: i64) (end_idx: i64) : i64 =
  let to_visit = [start_idx]
  let visited = replicate n false with [start_idx] = true
  let steps = 0
  let (visited, _, steps) =
    loop (visited, to_visit, steps)
    while length to_visit > 0 && !visited[end_idx] do
      let raw_next =
        to_visit
        |> map (\u -> adjacency_matrix[u])
        |> flatten
        |> filter (\v -> v >= 0 && !visited[v])
      let in_next =
        scatter (replicate n false) raw_next (map (\_ -> true) raw_next)
      let to_visit_next =
        filter (\i -> in_next[i]) (iota n)
      -- We're basically shuffling.
      -- See https://futhark-lang.org/examples/gather-and-scatter.html for
      -- more info on how this works!
      let new_visited =
        scatter visited to_visit_next (map (\_ -> true) to_visit_next)
      in (new_visited, to_visit_next, steps + 1)
  in if visited[end_idx] then steps else -1

def part_one (instructions: []instruction) : i64 =
  -- Solution is to just BFS every pair...
  let adjacency_matrix = map (\nd -> map (binary_search instructions) nd.children) instructions
  let result =
    loop (best, answer) = (99999, -1)
    for start in instructions do
      let (_, biggest, invalid) =
        loop (i, biggest, invalid) = (0, 0, false)
        while i < length instructions && !invalid do
          let end = instructions[i]
          let start_idx = binary_search instructions start.id
          let end_idx = binary_search instructions end.id
          let d = bfs adjacency_matrix start_idx end_idx
          in if d < 0
             then (i + 1, biggest, false)
             else if d >= best
             then (i + 1, biggest, true)
             else (i + 1, i64.max biggest d, false)
      in if !invalid && biggest < best then (biggest, start.id) else (best, answer)
  in result.1

def part_two (instructions: []instruction) : (i64, i64) =
  let adjacency_matrix = map (\nd -> map (binary_search instructions) nd.children) instructions
  let corner_indices =
    filter (\i -> length (filter (!= -1) adjacency_matrix[i]) == 2)
           (indices adjacency_matrix)
  let anchors = [(1, (47, 30)), (2, (29, 59)), (3, (56, 35))]
  let (_, top_left_corner_index) =
    loop (i, curr) = (0, -1)
    while i < length corner_indices && curr == -1 do
      let corner_index = corner_indices[i]
      let start_idx = corner_index
      let results =
        map (\a ->
               let end_idx = binary_search instructions a.0
               in a.1.0 + a.1.1 - (bfs adjacency_matrix start_idx end_idx))
            anchors
      in if all (== results[0]) results then (i + 1, corner_index) else (i + 1, curr)
  let (_, top_right_corner_index) =
    loop (i, curr) = (0, -1)
    while i < length corner_indices && curr == -1 do
      let corner_index = corner_indices[i]
      let start_idx = corner_index
      let results =
        map (\a ->
               let end_idx = binary_search instructions a.0
               in a.1.1 - a.1.0 + (bfs adjacency_matrix start_idx end_idx))
            anchors
      in if all (== results[0]) results then (i + 1, corner_index) else (i + 1, curr)
  -- We then want to solve for the system of equations:
  -- tl_x + tl_y = x + y - distance(tl, pt)
  -- tr_x - tr_y = x - y + distance(tr, pt)
  -- Let's now solve for the three corners for point 1
  let one_index = binary_search instructions 1
  let tl = (30 + 47) - bfs adjacency_matrix top_left_corner_index one_index
  let tr = (30 - 47) + bfs adjacency_matrix top_right_corner_index one_index
  -- So, if we want to solve for top left coords:
  let d = bfs adjacency_matrix top_left_corner_index top_right_corner_index
  let tl_x = (tl + tr - d) / 2
  let tl_y = tl - tl_x
  -- Now top-right:
  let tr_y = tl_y
  let tr_x = tl_x + d
  -- Now solve for 2026. We get the distance of it with the top-left
  -- and top-right coords. We then know that, like we mentioned earlier,
  -- that tl_x + tl_y = x + y - distance(tl, pt) - so we can thus determine that
  -- x + y = distance(tl, pt) + tl_x + tl_y. Similarly, for top-right,
  -- we know that x - y = tr_x + tr_y - distance(tr, pt).
  -- So just solve for y and then x!
  let goal_index = binary_search instructions 2026
  let tl_distance = bfs adjacency_matrix top_left_corner_index goal_index
  let tr_distance = bfs adjacency_matrix top_right_corner_index goal_index
  -- x = tr_x - tr_y - tr_distance + y
  -- y = tl_distance + tl_x + tl_y - x
  -- = tl_distance + tl_x + tl_y - (tr_x - tr_y - tr_distance + y)
  -- => 2y = tl_distance + tl_x + tl_y - tr_x + tr_y + tr_distance
  -- => y = (tl_distance + tl_x + tl_y - tr_x + tr_y + tr_distance) / 2
  let y = (tl_distance + tl_x + tl_y - tr_x + tr_y + tr_distance) / 2
  let x = tr_x - tr_y - tr_distance + y
  in (y, x)

def main (input: []u8) : (i64, (i64, i64)) =
  let instructions = get_instructions input
  let answer_one = part_one instructions
  let answer_two = part_two instructions
  in (answer_one, answer_two)
