# Day 01

Today's language of choice is [(Dyalog) APL](https://www.dyalog.com/)! Oh man this is... interesting.
Thankfully the problem of the day is really simple, so I could focus on the real difficult parts of
getting APL to work and wrapping my head around it.

Shoutout to <https://tryapl.org/> by the way, really useful website to grab symbols.

For fun, I've also included an "unreadable" variant of this if you like reading horrendous oneliners. The main
`solution.apls` is commented for my own understanding as well as anyone else's.

## Running

To run the solution, do:

```bash
./run.sh
```

To pass a specific file, do:

```bash
./run.sh test.txt
```

This requires Docker/Podman, since it uses the [Dyalog](https://hub.docker.com/r/dyalog/dyalog) container to run `dyalogscript`.

I've also included a Dyalog devcontainer as that may be more useful to work with for some people. Within it,
you can just do:

```bash
dyalogscript solution.apls

# Or for a specific file:
dyalogscript solution.apls test.txt
```
