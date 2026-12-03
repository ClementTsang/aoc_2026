import java.nio.file { Files, Paths }
import java.lang { JString = String }
import java.util { JavaSet = HashSet }

"Reads from either a passed CLI argument or the default of `app/input.txt`."
Character[][] toGrid() {
    String filename = process.arguments.first else "app/input.txt";
    value bytes = Files.readAllBytes(Paths.get(filename));
    String content = JString(bytes, "UTF-8").string;
    value lines = content.lines.sequence().filter((line) => !line.trimmed.empty);

    return lines.collect((line) => line.sequence());
}

void partOne() {
    value grid = toGrid();
    value height = grid.size;
    value width = grid[0]?.size else 0;
    variable Integer answer = 0;

    // Fairly boring solution - find a corner, find the opposing corner
    // in the same row, use the delta of x coords to find the other two corners
    // and see if they exist (since it's a square). Voila.
    for (i in 0..(height - 1)) {
        for (j in 0..(width - 1)) {
            assert(exists curr = grid.get(i)?.get(j));

            if (curr == '.') {
                continue;
            }

            for (k in (i + 1)..(height - 1)) {
                if (k >= height) {
                    break;
                }

                value diff = k - i;
                value a = grid.get(k)?.get(j);
                value b = grid.get(k)?.get(j + diff);
                value c = grid.get(i)?.get(j + diff);
                
                if (
                    exists a,
                    exists b,
                    exists c,
                    a == '#',
                    b == '#',
                    c == '#'
                ) {
                    answer += 1;
                }
            }
        }
    }

    print("Part 1: ``answer``");
}

void partTwo() {
    value grid = toGrid();
    value height = grid.size;
    value width = grid[0]?.size else 0;
    variable Integer answer = 0;
    variable JavaSet<List<[Integer, Integer]>> seen = JavaSet<List<[Integer, Integer]>>();

    // Given a corner, find a candidate top-right corner if it exists.
    // Then translate the dx and dy to the theoretical candidate other
    // corners and see if _those_ exist.
    for (i in 0..(height - 1)) {
        for (j in 0..(width - 1)) {
            assert(exists curr = grid.get(i)?.get(j));

            if (curr == '.') {
                continue;
            }

            for (k in (i + 1)..(height - 1)) {
                if (k >= height) {
                    break;
                }

                for (l in 0..(width - 1)) {
                    value urc = grid.get(k)?.get(l);
                    if ((urc else "") != '#') {
                        continue;
                    }

                    value dy = k - i;
                    value dx = l - j;

                    value cornerAY = k + dx;
                    value cornerAX = l - dy;

                    value cornerBY = i + dx;
                    value cornerBX = j - dy;

                    value cornerA = grid.get(cornerAY)?.get(cornerAX);
                    value cornerB = grid.get(cornerBY)?.get(cornerBX);

                    if (
                        exists cornerA,
                        exists cornerB,
                        cornerA == '#',
                        cornerB == '#'
                    ) {
                        value corners = [
                            [i, j],
                            [k, l],
                            [cornerAY, cornerAX],
                            [cornerBY, cornerBX]
                        ].sort(
                            ([Integer, Integer] a, [Integer, Integer] b) {
                                Comparison first = a[0] <=> b[0];
                                return (first != equal) then first else (a[1] <=> b[1]);
                            }
                        );

                        if (!seen.contains(corners)) {
                            answer += 1;
                            seen.add(corners);
                        }
                    }
                }
            }
        }
    }

    print("Part 2: ``answer``");
}

shared void run() {
    partOne();
    partTwo();
}