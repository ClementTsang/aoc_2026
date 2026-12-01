#!/usr/bin/env dyalogscript

input←2⊃2⎕NQ '.' 'GetCommandLineArgs'

⎕←'Input file: ',input

⍝ Print out as debug
⍝ ⎕←↑⊃⎕NGET input 1

⍝ applies the "verify and fix input" to each element (¨) of the input; the ⊃ is just used with the NGET to read the file;
⍝ VFI isn't technically needed but eh it was neat to learn about. We also have to strip the left-most column as VFI
⍝ returns a "valid" bool column.
nums←2∘⊃¨⎕VFI¨⊃⎕NGET input 1

⍝ Now count occurrences via key operator (⌸)
occurrences←{⍺ (≢⍵)}⌸nums

⍝ Now get top AND bottom 3 in one go, to be fancy. To explain what the hell is going on:
⍝ ⍵[;2] - select column 2 (which is the counts) from the occurrences list
⍝ g←⍒ - "grade down", sorts from high to low and store the list of indices in g
⍝ (3↑g),¯3↑g - get top three and bottom three indices from g
⍝ 2 3⍴ - convert the 6 row indices to 2x3
⍝ ⍵[ ... ;1] - given those indices, pull column 1 values from the occurrences list
topBottomThree←{⍵[2 3⍴(3↑g),¯3↑g←⍒⍵[;2];1]}occurrences

⍝ Multiply the top 3 now
partOne←⊃×/topBottomThree
⎕←'Part One:', partOne

⍝ Let's repeat for part 2.
partTwo←⊃×/2⌷topBottomThree
⎕←'Part Two:', partTwo

⍝ I have no clue but apparently it will only run the last line with this dummy instruction here...? dyalogscript things I guess.
⎕←''