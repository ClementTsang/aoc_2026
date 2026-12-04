import std.file : readText;
import std.stdio : File, writeln;
import std.array : array, join;
import std.range : repeat;
import std.algorithm.iteration : map, sum;

string[] readLines(string filename) {
    return File(filename, "r").byLineCopy().array;
}

uint explore(string barcode) {
    for (int seqLen = 1; seqLen <= barcode.length; seqLen++) {
        char[] sequence = '!'.repeat(seqLen).array;

        auto barcodeIndex = 0;
        auto invalid = false;
        
        outer: while (barcodeIndex < barcode.length) {
            for (int i = 0; i < seqLen; i++) {
                auto curr = barcodeIndex + i;
                if (curr >= barcode.length) {
                    break;
                } else if (barcode[curr] != '?') {
                    if (sequence[i] == '!') {
                        sequence[i] = barcode[curr];
                    } else if (sequence[i] != barcode[curr]) {
                        invalid = true;
                        break outer;
                    }
                }
            }

            barcodeIndex += seqLen;
        }

        if (!invalid) {
            return seqLen;
        }
    }

    return 999999;
}

void partOne(string[] lines) {
    auto answer = lines.map!(barcode => explore(barcode)).sum;
    writeln("Part One: ", answer);
}

void partTwo(string[] lines) {
    auto answer = explore(lines.join());
    writeln("Part Two: ", answer);
}

void main(string[] args) {
    string filename = args.length > 1 ? args[1] : "input.txt";
    string[] lines = readLines(filename);
    
    partOne(lines);
    partTwo(lines);
}