# Day 08

The language for the 'H' day is [Hack](https://hacklang.org/). This is an...
alright language to work with, not the worst but not the best (e.g. having to
do `$` in front of everything is really annoying...). That said, today I didn't
really have to interface much with the language, since the code for this solution is
fairly simple.

Setting this up was a pain in the butt though - the Docker image they provide is
relatively ancient (3 years ago???), and trying to set up my own Dockerfile is
just as annoying (their Debian/Ubuntu repos don't have valid certs and only work
for Jammy-era versions of Linux???). It's also weird, like, I see a bunch of
commits on the main [hhvm](https://github.com/meta/hhvm/commits/master/) repo...
but the vibes are kinda odd.

And on that note, today's problem is interesting! Part one was, as usual, very
easy (relatively) to just naively solve, but part two definitely stumped me for
a while. I really thought there was a cycle (maybe the way it was being added
made me think of slow/fast cycles?), but after spending a while, yeah no there's
no cycles. The answer is to then pay attention to the way it's being added -
1, 2, 3, 4, 5... that's a
[triangular number](https://en.wikipedia.org/wiki/Triangular_number)! Very fun
little problem today, especially after the - IMO - somewhat slog for the past
two days in terms of difficulty/code required.

## Running

The provided `run.sh` will automatically build and run a Hack
Dockerfile if necessary:

```bash
# Automatically uses `input.txt` in the same directory.
./run.sh

# Use a different input file in the same directory.
./run.sh test.txt
```
