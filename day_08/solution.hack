use namespace HH\Lib\{File, IO, Vec};
use namespace HH\Lib\Str;
use namespace HH\Lib\C;
use namespace HH\Lib\Math;

final class PasswordSettings {
  public string $seed;
  public int $start;
  public int $length;

  public function __construct(string $seed, int $start, int $length) {
    $this->seed = $seed;
    $this->start = $start;
    $this->length = $length;
  }
}

function find_char(int $index, string $seed): string {
  // My first thought was there was some cycle, since it almost
  // felt like there was a slow/fast pattern somewhere... but no lol.
  // I also stared at the test inputs for some pattern but nope.
  //
  // TL;DR use triangular numbers, we're growing by 1, 2, 3... etc.
  // The nth triangular number is equal to n(n+1) / 2. We can
  // also get the step something is added using the triangular root.
  // More info: https://en.wikipedia.org/wiki/Triangular_number
  //
  // To better illustrate what's happening (when accounting for 0-index):
  // step 0: take 1 character from 0..1, store it in seed_len + 1..seed_len + 2
  // step 1: take 2 characters from 1..3, store it in seed_len + 2..seed_len + 4
  // step 2: take 3 characters from 2..5, store it in seed_len + 4..seed_len + 7
  // step 3: take 4 characters from 3..7, store it in seed_len + 7..seed_len + 11
  // ...
  // So, the mapping for step `n` is [n..(2n + 1)] -> [(seed_len + (n * (n + 1)) / 2 + 1)..(seed_len + (n * (n + 1)) / 2 + 1 + n)]
  // But wait! This doesn't account for the reverse step! Since the _entire_ string is reversed,
  // that means it's more like:
  // [2n..(n - 1)] -> [(seed_len + (n * (n + 1)) / 2 + 1)..(seed_len + (n * (n + 1)) / 2 + 1 + n)]
  //
  // So:
  // [2n..(n - 1)] -> [(seed_len + (n * (n + 1)) / 2 + 1)..(seed_len + (n * (n + 1)) / 2 + 1 + n)]
  // for step `n`, `n` is zero-indexed. Or in other words,
  // for some index, offset in row `n` by `o`, then:
  // index = seed_len + (n * (n + 1)) / 2 + 1 + o = 2n - o

  $seed_len = Str\length($seed);
  if ($index < $seed_len) {
    return Str\slice($seed, $index, 1);
  }

  // The index we have is offset by the seed! This
  // also affects all of the computed results going forward,
  // so when going backward we have to subtract it each time.
  $curr = $index - $seed_len;

  // Get the triangular root, which inverts n(n+1) / 2,
  // solving for n - or in other words, this is our "step"
  // when going forward.
  $triangular_root = Math\int_div(((int)Math\sqrt(8 * $curr + 1) - 1), 2);

  // Now that we know the row, using the fact that n(n+1) / 2,
  // we need to figure out how far we're offset from that row
  // for our current number (since we rounded down).
  //
  // For example, if we were finding 50, the triangular root
  // is ~9.51 -> 9. 9 * 10 / 2 = 45; that means we're the 5th
  // value on the _10th_ row.
  $row_start = Math\int_div($triangular_root * ($triangular_root + 1), 2);
  $offset = $curr - $row_start;

  // We have to handle that things are reversed here, as well
  // as determine what our next index to explore is. From above,
  // we determined that it's therefore just `2n - o`!
  $next_val = 2 * $triangular_root - $offset;

  return find_char($next_val, $seed);
}

async function part_one(PasswordSettings $settings): Awaitable<void> {
  $curr = $settings->seed;
  $step = 0;
  $step_size = 1;

  while (Str\length($curr) < $settings->start) {
    $curr = $curr.Str\reverse(Str\slice($curr, $step, $step_size));
    $step += 1;
    $step_size += 1;
  }

  $curr = $curr.Str\reverse(Str\slice($curr, $step, $step_size));
  $password = Str\slice($curr, $settings->start - 1, $settings->length);

  await IO\request_output()->writeAllAsync("Part 1: ".$password."\n");
}

async function part_two(PasswordSettings $settings): Awaitable<void> {
  $security_iterations = 100000000000000;
  $password = "";

  for ($i = 0; $i < $settings->length; $i++) {
    $password = $password.
      find_char(
        $security_iterations + $i + $settings->start - 1,
        $settings->seed,
      );
  }
  await IO\request_output()->writeAllAsync("Part 2: ".$password."\n");
}

<<__EntryPoint>>
async function main(): Awaitable<void> {
  $argv = vec(\HH\global_get('argv') as Container<_>);
  $file_path = $argv[1] ?? "input.txt";

  $file = File\open_read_only((string)$file_path);
  $contents = Str\strip_suffix(await $file->readAllAsync(), "\n");
  $file->close();

  $lines = Str\split($contents, "\n");

  $seed = C\lastx(Str\split($lines[0], " "));
  $start = Str\to_int(C\lastx(Str\split($lines[1], " ")));
  $length = Str\to_int(C\lastx(Str\split($lines[2], " ")));

  $password_settings = new PasswordSettings($seed, $start, $length);

  await part_one($password_settings);
  await part_two($password_settings);
}
