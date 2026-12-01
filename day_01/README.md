# Day 01

Today's language of choice is [(Dyalog) APL](https://www.dyalog.com/)! Oh man this is... interesting.
Thankfully the problem of the day is really simple, so I could focus on the real difficult parts of
getting APL to work and wrapping my head around it.

On that note, APL is... really cool actually. It's a pain in the ass to work with as a newbie since,
uh, I have to copy-paste all the syntax, but otherwise it has some really neat features, I love how
everything can pipe together and how easy it seems to transform data.

Shoutout to <https://tryapl.org/> by the way, really useful website to grab symbols.

For fun, I've also included an "unreadable" variant of this if you like reading horrendous oneliners. The main
`solution.apls` is commented for my own understanding as well as anyone else's. Making this awful thing was actually
really informative, getting everything to "flow" together into one line was a fun learning experience.

## Running

To run the solution, do:

```bash
./run.sh
```

To pass a specific file, do:

```bash
./run.sh test.txt
```

This requires Docker/Podman, since it uses the [Dyalog](https://hub.docker.com/r/dyalog/dyalog) container to run
`dyalogscript`. It also requires the input file to be in the same working directory as the script, since we bind
the current working directory as a volume. The `unreadable.apls` file is also not run by default, it's commented
out in the script. If you want to run it, uncomment the line.

I've also included a Dyalog devcontainer as that may be more useful to work with for some people. Within it,
you can just do:

```bash
dyalogscript solution.apls

# Or for a specific file:
dyalogscript solution.apls test.txt
```
