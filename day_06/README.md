# Day 06

Today's language of choice is F, for [Futhark](https://futhark-lang.org/)!

Let's first talk about the problem though - the problem was _hard_, dang.
I guess it was a weekend problem but the one before didn't seem that bad...

My first solution ([`testing.py`](./testing.py)) kinda cheated and just used
networkx + matplotlib to figure it out. This does get the right answer but it
obviously wasn't satisfying, nor could I exactly replicate it in Futhark. You can
see my second attempt without any dependencies in [`testing_2.py`](./testing_2.py);
while part 1 was actually pretty easy, I spent a _long_ time in part 2.

And well, I'm also glad I figured out the solutions first before writing the Futhark
solutions, because that was also a challenge in of itself. Futhark is, by design,
pretty simple and also not _really_ meant for stuff like AoC... so this was pretty
rough ( ；∀；). I had to reimplement a lot of very basic things like file reading,
parsing, etc. from essentially scratch (and I gave up implementing sorting and just
pulled a library lol).

It certainly made for an interesting challenge, but that on its own on an easier day
would already be tricky, but on a tough day like today it was pretty painful.
Just to be clear - I'm not slagging Futhark at all, I'm using it for a use case that
it was _very_ much not designed to do (at least like this), so it's definitely on me
for trying to fit a square peg into a round hole. I'm also completely new to this
language so... yeah, I'm sure what I wrote is awful too.

I will at the very least say, the tooling and documentation around the language
are pretty good! I didn't have much issue around figuring out how to run it or
looking up language specs, which is always awesome to see when doing challenges like
this.

Also shoutout to [this post from the creator of Futhark on doing AoC 2022 in the language](https://futhark-lang.org/blog/2022-12-25-reflections-on-advent-of-code.html),
as it was really useful for figuring out stuff like "how the hell do I even read
inputs", because fun fact, you cannot pass raw strings to Futhark. It's also a good read if you want to see someone who actually knows how to use the language (；´∀｀)

## Running

The provided `run.sh` will automatically build and run a Futhark
Dockerfile if necessary:

```bash
# Automatically uses `input.txt` in the same directory.
./run.sh

# Use a different input file in the same directory.
./run.sh test.txt
```
