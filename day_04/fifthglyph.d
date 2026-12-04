// Fun vrsion for da subrddit's no-fifthglyph challang.

import std.stdio : stdin, printf;
import std.array : array, join, split;
import std.string : chomp;
import std.algorithm : count;

void 答案(string bar, out int total) {
    char[4096] raw;
    auto barLn = 0;
    for (; bar[0 .. barLn] !is bar; barLn++) {}
    
    for (int sqLn = 1; sqLn <= barLn; sqLn++) {
        char[] sq = raw[];
        for (int i = 0; i < sqLn; i++) {
            sq[i] = '!';
        }

        auto barItx = 0;
        auto invalid = 0;
        
        for (; barItx < barLn ;) {
            for (int i = 0; i < sqLn; i++) {
                auto curr = barItx + i;
                if (curr >= barLn) {
                    goto 外;
                }

                if (bar[curr] != '?') {
                    if (sq[i] == '!') {
                        sq[i] = bar[curr];
                        goto ugh;
                    }
                    
                    if (sq[i] != bar[curr]) {
                        invalid = 1;
                        goto 外;
                    }

                    ugh:
                }
            }

            barItx += sqLn;
        }

        外:

        if (invalid == 0) {
            total += sqLn;
            goto 裡;
        }
    }

    裡:
}

void part1(string[] input) {
    auto total = 0;
    for (int i = 0; i < input.count; i++) {
        auto bar = input[i];
        // out params -> init to 0 in func.
        auto t = 0;
        答案(bar, t);
        total += t;
    }
    printf("Part 1: %d\n", total);
}

void part2(string[] input) {
    auto total = 0;
    答案(input.join(), total);
    printf("Part 2: %d\n", total);
}

void main() {
    string[] input = (cast(string) stdin.byChunk(4096).join).chomp.split('\n');
    
    part1(input);
    part2(input);
}