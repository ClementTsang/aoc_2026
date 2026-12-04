# Day 03

Today's day is C... and I can't do C, C++, C#, etc., so today is Ceylon! I was
going to do Carbon but it was such a pain to set up and use that I just gave up
and looked for another language :/

This one was kinda weird - it's... an abandoned language apparently? Seems like it
died in 2020, and was officially "terminated" a few years later -
[the wording is honestly kinda sad](https://projects.eclipse.org/projects/technology.ceylon/reviews/termination-review):

> The EMO is scheduling a termination review on behalf of the project team, the project lead who has declared that in his opinion the project failed its transition to Eclipse and the community gave up.

Er, well then. Still has [good documentation](https://web.mit.edu/ceylon_v1.3.3/ceylon-1.3.3/doc/en/spec/html_single/) and [tooling](https://hub.docker.com/u/ceylon/) though at the very least.

As for the problem itself, it wasn't too hard today. I say that despite me flailing
around part two for a while because my head can't do geometry when it comes to translating
`dx` and `dy` to the other corners. I would blame it being like 1 AM but to be
perfectly honest I would probably still flail around for a while trying various
combinations even at more normal hours so ¯\\(°\_o)/¯

...it was also after I did today that I realized I could have done something
like Closure or (technically) Common Lisp. Oh well. For next time I guess.

---

I've also included Python solutions - one was my initial stab at it, and
the other is me finally learning how the heck to use complex numbers to
do rotations.

## Running

As usual:

```bash
# Automatically uses `input.txt` in the same directory.
./run.sh

# Use a different input file in the same directory.
./run.sh test.txt
```

This will use the Ceylon Docker image (I'm surprised this exists still) to compile and
run the `solution.ceylon` file.
