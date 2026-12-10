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
    NB. Handle CRLF lol
    text =. y -. CR
    maze_groups =. (LF,LF) splitstring text
    
    NB. Adds a newline, ;._2 cuts with the last character (LF),
    NB. and then ] returns unboxed substrings, which are then 
    NB. automatically stacked as a 2D matrix... that's insane damn.
    to_grid =: {{ ];._2 y , LF }}
    to_grid each maze_groups
)

a_star =: {{

}}

part_one =: {{
    maze =. y
    answer =: 1

    for_m. maze do.
    end.

    echo 'Part 1: ', ": answer
}}

part_two =: 3 : 0
    answer =: 1

    for_m. y do.
        starts =. ($ m) #: I. , m = '@'
        ends =. ($ m) #: I. , m = 'S'
        for_se. starts ,. ends do.
            a_star m se
        end.
    end.

    echo 'Part 2: ', ": answer
)

mazes =: get_mazes contents

NB. this just works holy moly
NB. first_maze =: 0 {:: mazes
NB. echo first_maze

part_one mazes
part_two mazes

exit 0