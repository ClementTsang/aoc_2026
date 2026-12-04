# Day 04

Today's alphabet letter is D - so the language of choice is... well...
[D](https://dlang.org/).

I really like this language, honestly. It feels like C but with some
nice built-in features, but not as verbose as something like C++. I guess
it's a bit of a shame this isn't used more.

As for the problem itself, I'll admit my first pass of it for part 1 was
a horrendous brute force attempt... it still finished in the Python
test implementation ([`testing.py`](./testing.py)) I did but once I saw
part 2 I knew I had to redesign it (；´∀｀). But once I figured that out the
problem isn't too bad, I guess.

You may also notice a [`fifthglyph.d`](./fifthglyph.d) file - this was
me taking part in the [Advent of Code subreddit's challenge](https://www.reddit.com/r/adventofcode/comments/1ycflkl/2026_day_4_solutions/) to avoid including
one glyph in the entire program - and the traditional one is apparently to
avoid ['e', AKA the "fifth glyph"](https://old.reddit.com/r/AVoid5/). This was
really fun to try - learned quite a bit about D's features since I had to work around a bunch of syntax containing the dreaded letter.

## Running

As usual:

```bash
# Automatically uses `input.txt` in the same directory.
./run.sh

# Use a different input file in the same directory.
./run.sh test.txt
```

This will use the D Docker image to compile and run the `main.d` file.
The `fifthglyph.d` implementation is commented out by default.
