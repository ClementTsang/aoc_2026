# Day 07

Today's letter is `G`, so the language of choice is [Gleam](https://gleam.run/)! This
was a pretty fun language to work with, quite batteries-included with good docs and
tooling. Overall enjoyed working with it... that said, I did spend quite a bit of
time fanagling with it since some things just aren't possible and are quite annoying
to map over. Things like random array accesses aren't practical, for example.

As for the problem itself, part 1 was, as is often the case, really easy - but part
2 was much harder. I originally tried to solve this as a constraint problem. I think
it would work if I plugged it into a good one like Z3, but my handrolled attempt to
solve it with was so bad that I gave up and looked around for another method of doing
it, since I didn't want to cave and just solve it with Z3 like in previous years.

When looking around, I found that I could potentially solve this type of problem with a
Gaussian elimination - I haven't looked at that much since my uni days, so this was a
blast from the past (sadly) to look up the definition and implementation again.

## Running

The provided `run.sh` will pull a Gleam
Docker image and run the solution.

```bash
# Automatically uses `input.txt` in the same directory.
./run.sh

# Use a different input file in the same directory.
./run.sh test.txt
```
