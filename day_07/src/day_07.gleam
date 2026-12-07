import gleam/io
import gleam/list

type Charlist

@external(erlang, "init", "get_plain_arguments")
fn get_raw_args() -> List(Charlist)

@external(erlang, "unicode", "characters_to_binary")
fn charlist_to_string(chars: Charlist) -> String

fn get_args() -> List(String) {
  get_raw_args()
  |> list.map(charlist_to_string)
}

pub fn main() {
  case get_args() {
    [name, ..] -> io.println("Hello, " <> name <> "!")
    [] -> io.println("Hello, World! (Pass a name as an argument)")
  }
}