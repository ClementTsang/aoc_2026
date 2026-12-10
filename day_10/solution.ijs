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
    if. 0 = # x do. , < y return. end.

    NB. Extract keys for all current items
    keys =. get_key"0 x

    NB. Extract key for the new item
    k =. get_key y

    NB. Binary search where 'k' fits
    idx =. keys I. k
    (idx {. x) , (< y) , (idx }. x)
)

NB. Pop the smallest item (returns: popped_item ; remaining_queue)
pop_queue =: 3 : 0
    (> 0 { y) ; (1 }. y)
)

a_star =: 3 : 0
    'maze start end h' =. y
    'height width' =. $ maze

    queue =. 0 $ a:
    seen =. ''

    NB. Store the estimated cost and estimated cost (f, g, state), where f = g + h
    queue =. queue push_queue (0 ; 0 ; start)
    dirs =. 4 2 $ _1 0  1 0  0 _1  0 1

    while. 0 < # queue do.
        'item queue' =. pop_queue queue
        'f g curr' =. item

        if. curr = end do.
            g return.
        end.

        if. curr e. seen do.
            continue.
        end.

        seen =. seen , curr
        'y x' =. curr

        for_d. dirs do.
            'dy dx' =. d
            ny =. y + dy
            nx =. x + dx
            neighbour = y , x

            if (ny >= 0) *. (ny < height) *. (nx >= 0) *. (nx < width) do.
                if ((< ny nx) { maze) = '#' do.
                    neighbour = ny , nx
                end.
            end.
        end.

    end.
)

part_one =: 3 : 0
    answer =. 1
    identity =. 0"_ y   NB. For part 1, we can just use a heuristic of 0.

    for_maze. y do.
        m =. > maze
        starts =. ($ m) #: I. , m = '@'
        ends =. ($ m) #: I. , m = 'S'
        for_i. i. # starts do.
            start =. i { starts
            end =. i { ends
            a_star m ; start ; end ; identity
        end.
    end.

    echo 'Part 1: ', ": answer
)

part_two =: 3 : 0
    answer =. 1

    for_m. y do.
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