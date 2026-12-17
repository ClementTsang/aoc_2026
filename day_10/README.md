# Day 10

The 10th letter of the alphabet is J, so today's language is... well,
[J](https://www.jsoftware.com/#/). What else? And this is... a language of all time, alright.
Kinda like day 1/day 2, this is yet another array-based language, and well... it was a bit
of a pain to convert my Python solution to this. The _general_ solution that worked for the
test inputs was actually not too bad - Dijkstra/A\* aren't that complicated to write in it,
and was actually pretty satisfying. However, there are no sets or queues, so I had to initially
implement them myself - and those were _so_ slow that part 2 would not finish reasonably fast for the
actual inputs, which sucked (it wasn't blowing up in memory either, it was just slow). It ended
up taking me a while to figure that out (and even then it's still slow as heck).

J was also really interesting in how it treats data. Parsing the maze was awesome, it literally
just works and just gives you a matrix easily. The concepts of boxing weren't too weird to me either.
I think barring the syntax (which _kinda_ makes sense now to me), the rest of the language is really
cool. Not sure if I would use it ever again, but... yeah. I think this is a trend with most of the
terse array-based languages this year, now that I think about it.

As for the problem itself. Not too bad, part 1 was easy (I originally did BFS), and then part 2
was not _that_ bad, though I slammed my head against a wall originally for a while because I couldn't
figure out the heuristics. First, I didn't have a correct one, then I had a bug in it... fun times.

## Running

The provided `run.sh` will automatically build and run a J 9.7 Dockerfile if necessary:

```bash
# Automatically uses `input.txt` in the same directory.
./run.sh

# Use a different input file in the same directory.
./run.sh test.txt
```
