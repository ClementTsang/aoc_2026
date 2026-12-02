# Day 02

Today's language is BQN. Because y'know, why not, I've already tried APL. And what comes after A - B, of course!

This was kind of tricky - the problem itself isn't too bad (though I did misunderstand it
on my first reading), but the really obvious solution is, at least for me, a bit trickier
to map to an array-programming solution that BQN encourages. Unsurprisingly, the solution
is probably horrendous to the eyes of anyone familiar with BQN or similar languages...
sorry!

## Running

To run this, you need `bqn`. The included Dockerfile builds and installs [CBQN](https://github.com/dzaima/CBQN);
the provided `run.sh` will automatically build and run the Dockerfile if necessary:

```bash
# Automatically uses `input.txt` in the same directory.
./run.sh

# Use a different input file in the same directory.
./run.sh test.txt
```

Otherwise, if you have `bqn` installed on your own environment, just do:

```bash
bqn solution.bqn input.txt
```

Like yesterday, I also have an unreadable version since it's kinda a neat learning
experience. Like that you can just assign variables in the same line. Cool!

I've also included my initial attempt to approach the problem in Python for
reference. Maybe this is cheating but it did take me a hot minute to
wrap my head around the problem (as mentioned, I totally misunderstood the question),
and needed to verify my understanding without bashing my head against BQN's syntax,
so... eh. The BQN solution is entirely different as well due to the nature of this
type of language (and my Python part 2 is just bad lol) so I think it's still fine.
This is also a dumb self-imposed challenge so who cares.
