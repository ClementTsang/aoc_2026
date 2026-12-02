file ← 0 ⊑ •args
program ← ⊑ •file.Lines file
pattern ← "roygbv"

# Part 1
# My approach for this is going to involve folding right
# iterating over the line characters.

# What the heck is going on? Well:
# - ⌽ reverses the list, since we want to go from left to right
# - ´ is the fold operation, where we're applying the function (the thing in braces) with an initial value of 1
# - Within the function, we have our accumulated value 𝕩, and or current value 𝕨.
#   - 6 | 𝕩 is equivalent to 𝕩 modulo 6.
#   - ↓ means drop the first n characters from a string. Thus, (6 | 𝕩) ↓ "roygbvroygbv" is taking the modulo
#     of our current position, and dropping that many characters to get a substring!
#   - ⊐ then means to find the first index that matches the right value - this is 𝕨, the current instruction
#     from the input.
# - ⊑ gets the first element of the final result, since the current result is a table
# - Finally, we also have to subtract one from the final result. Too lazy to fix this :/
doublePattern ← pattern ∾ pattern
patternLen ← ≠ pattern
partOne ← (⊑ 1 { 𝕩 + (((patternLen | 𝕩) ↓ doublePattern) ⊐ 𝕨) + 1 } ´ ⌽ program) - 1
•Out "Part 1: " ∾ •Fmt partOne

# Part 2
# This is pretty easy actually - we ALWAYS start on red, and we know that repeating
# the same colour over and over is actually the best. So we can just kinda pre-calculate
# the order greedily - we would see that the order is, well, r -> v -> b -> g -> y -> o.
#
# I think you can actually just figure out the values by just multiplying by 6 and subtracting
# your "loss" between switching colours... but we can also just "sort" our program in the right
# order and toss it into the earlier solution so let's do that.

order ← "rvbgyo"
sortedProgram ← (⍋ order ⊐ program) ⊏ program
partTwo ← (⊑ 1 { 𝕩 + (((patternLen | 𝕩) ↓ doublePattern) ⊐ 𝕨) + 1 } ´ ⌽ sortedProgram) - 1
•Out "Part 2: " ∾ •Fmt ⊑ partTwo
