#!/usr/bin/env jconsole

{{
    if. 3 <: # ARGV do.
        file_path =: 2 { ARGV
    else.
        file_path =: < 'input.txt'
    end.
}} ''

contents =. 1!:1 file_path

get_mazes =: 3 : 0
    NB. Handle CRLF because who knows maybe it's Windows.
    text =. y -. CR
    maze_groups =. (LF,LF) splitstring text
    
    NB. Adds a newline, ;._2 cuts with the last character (LF),
    NB. and then ] returns unboxed substrings, which are then 
    NB. automatically stacked as a 2D matrix... that's insane damn.
    to_grid =: {{ ];._2 y , LF }}
    to_grid each maze_groups
)

get_key =: 3 : '> 0 { y'

push_queue =: 4 : 0
    queue =. x , < y
    child =. # x

    while. child > 0 do.
        parent =. <. (child - 1) % 2
        if. (> get_key (parent { queue)) <: (> get_key (child { queue)) do.
            break.
        end.

        parent_item =. parent { queue
        child_item =. child { queue
        queue =. child_item parent } queue
        queue =. parent_item child } queue
        child =. parent
    end.

    queue
)

pop_queue =: 3 : 0
    root =. 0 {:: y
    last =. ((# y) - 1) { y
    queue =. }: y

    if. 0 = # queue do.
        root ; < queue
        return.
    end.

    queue =. last 0 } queue
    parent =. 0
    count =. # queue

    while. ((2 * parent) + 1) < count do.
        child =. (2 * parent) + 1
        right =. child + 1

        if. right < count do.
            if. (> get_key (right { queue)) < (> get_key (child { queue)) do.
                child =. right
            end.
        end.

        if. (> get_key (parent { queue)) <: (> get_key (child { queue)) do.
            break.
        end.

        parent_item =. parent { queue
        child_item =. child { queue
        queue =. child_item parent } queue
        queue =. parent_item child } queue
        parent =. child
    end.

    root ; < queue
)

set_dict =: 4 : 0
    'k v' =. x
    idx =. ({."1 y) i. <k
    if. idx < #y do.
        (<v) (<idx ; 1) } y
    else.
        y , k ; v
    end.
)

get_dict =: 4 : 0
  idx =. ({."1 y) i. <x
  if. idx < #y do.
    (<idx ; 1) {:: y
  else.
    <999999
  end.
)

a_star =: 3 : 0
    'maze starts ends h' =. y
    h =. h 5!:0
    'height width' =. $ maze

    queue =. 0$a:
    seen =. 0$a:

    NB. Store the estimated cost and estimated cost (f, g, state), where f = g + h
    queue =. queue push_queue (0 ; 0 ; starts)
    dirs =. 4 2 $ _1 0  1 0  0 _1  0 1

    while. 0 < # queue do.
        'item queue' =. pop_queue queue
        'f g state' =. item

        if. state -: ends do.
            g
            return.
        end.

        if. (< state) e. seen do.
            continue.
        end.

        seen =. seen , < state

        for_d. dirs do.
            'dy dx' =. d
            new_state =. 0 2 $ 0

            for_c. state do.
                'y x' =. c
                ny =. y + dy
                nx =. x + dx
                neighbour =. y , x

                if. (ny >: 0) *. (ny < height) *. (nx >: 0) *. (nx < width) do.
                    if. -. (((< ny , nx) { maze) = '#') do.
                        neighbour =. ny , nx
                    end.
                end.

                new_state =. new_state , neighbour
            end.

            if. -. ((< new_state) e. seen) do.
                f =. g + 1 + (h new_state)
                queue =. queue push_queue (f ; (g + 1) ; new_state)
            end.
        end.
    end.

    -1
)

NB. Similar to above but I return distances;
NB. I need this for part 2 where I need to track all distances from end.
dijkstra_distances =: 3 : 0
    'maze start' =. y
    'height width' =. $ maze

    queue =. 0$a:

    queue =. queue push_queue (0 ; start)
    dirs =. 4 2 $ _1 0  1 0  0 _1  0 1

    distances =. 0 2 $ a:
    distances =. (start; 0) set_dict distances
    
    while. 0 < # queue do.
        'item queue' =. pop_queue queue
        'curr_distance curr' =. item

        if. curr_distance > (curr get_dict distances) do.
            continue.
        end.

        for_d. dirs do.
            'dy dx' =. d

            'y x' =. curr
            ny =. y + dy
            nx =. x + dx

            if. -. ((ny >: 0) *. (ny < height) *. (nx >: 0) *. (nx < width)) do.
                continue.
            elseif. ((< ny , nx) { maze) = '#' do.
                continue.
            end.

            neighbour =. ny , nx
            new_distance =. curr_distance + 1

            if. (new_distance < (> (neighbour get_dict distances))) do.
                distances =. (neighbour; new_distance) set_dict distances
                queue =. queue push_queue (new_distance ; neighbour)
            end.

        end.
    end.

    distances
    return.
)

part_one =: 3 : 0
    answer =. 1
    identity =: 0"_   NB. For part 1, we can just use a heuristic of 0.

    for_maze. y do.
        m =. > maze
        starts =. ($ m) #: I. , m = '@'
        ends =. ($ m) #: I. , m = 'S'
        distances =. 0
        for_i. i. # starts do.
            start =. ,: (i { starts)
            end =. ,: (i { ends)
            NB. We have to convert identity into a gerund to pass it.
            length =. a_star (m ; start ; end ; (identity`''))
            distances =. distances + (> length)
        end.
        answer =. answer * distances
    end.

    echo 'Part 1: ', ": answer
)

NB. I'll be frank I just looked this one up and copy-pasted it.
NB. But this does what I want, which is max of dict values over a list of keys.
max_distance =: 4 : 0
  if. 0 < L. y do. d =. y [ pts =. x else. d =. x [ pts =. y end.
  if. 0 = #d do. 999999 return. end.
  keys =. <"1 pts
  idxs =. ({."1 d) i. keys
  vals =. ((1 {"1 d) , <999999) {~ idxs
  >./ , > vals
)

part_two =: 3 : 0
    answer =. 1

    for_maze. y do.
        m =. > maze
        starts =. ($ m) #: I. , m = '@'
        ends =. ($ m) #: I. , m = 'S'

        distances =. 0 2 $ a:

        for_i. i. # ends do.
            end =. (i { ends)
            inner_distances =. dijkstra_distances (m ; end)
            
            for_kv. inner_distances do.
                'key value' =. kv
                distances =. (key ; value) set_dict distances
            end.
        end.

        part_two_heuristic =: distances & max_distance

        length =. a_star (m ; starts ; ends ; (part_two_heuristic`''))
        answer =. answer * length
    end.

    echo 'Part 2: ', ": answer
)

mazes =. get_mazes contents

NB. this just works holy moly
NB. first_maze =: 0 {:: mazes
NB. echo first_maze

part_one mazes
part_two mazes

exit 0