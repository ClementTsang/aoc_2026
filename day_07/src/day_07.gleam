import argv
import gleam/dict.{type Dict}
import gleam/float
import gleam/int
import gleam/io
import gleam/list.{Continue, Stop}
import gleam/option.{type Option, None, Some}
import gleam/result
import gleam/set
import gleam/string
import simplifile

type Instruction {
  Absolute(x: Int, y: Int)
  Relative(dx: Int, dy: Int, where: String)
  Between(a: String, b: String)
}

fn read_lines(file_path: String) -> Result(List(String), simplifile.FileError) {
  use content <- result.try(simplifile.read(from: file_path))

  let lines =
    content
    |> string.trim_end
    |> string.split("\n")

  Ok(lines)
}

fn parse_instructions(
  lines: List(String),
) -> Result(Dict(String, List(Instruction)), Nil) {
  let instructions =
    list.fold(lines, Ok(dict.new()), fn(current_instructions, line) {
      let res = case
        line
        |> string.split(on: " ")
        |> list.flat_map(string.split(_, on: ","))
      {
        [name, "is", "at", x, y] -> {
          use x <- result.try(x |> int.parse)
          use y <- result.try(y |> int.parse)
          Ok(#(name, Absolute(x, y)))
        }
        [name, "is", dx, dy, "from", where] -> {
          use dx <- result.try(dx |> int.parse)
          use dy <- result.try(dy |> int.parse)
          Ok(#(name, Relative(dx, dy, where: where)))
        }
        [name, "is", "between", a, "and", b] -> {
          Ok(#(name, Between(a, b)))
        }
        _ -> Error(Nil)
      }

      case res, current_instructions {
        Ok(#(name, to_add)), Ok(current_instructions) -> {
          Ok(
            dict.upsert(current_instructions, name, fn(existing) {
              case existing {
                Some(items) -> [to_add, ..items]
                None -> [to_add]
              }
            }),
          )
        }
        _, _ -> Error(Nil)
      }
    })

  instructions
}

fn search(
  current: String,
  instructions: Dict(String, List(Instruction)),
) -> Option(#(Int, Int)) {
  case dict.get(instructions, current) {
    Error(_) -> None
    Ok(current_entry) -> {
      current_entry
      |> list.fold_until(None, fn(_, inst) {
        case inst {
          Absolute(x, y) -> {
            Stop(Some(#(x, y)))
          }
          Relative(dx, dy, where) -> {
            case search(where, instructions) {
              None -> Continue(None)
              Some(#(x, y)) -> Stop(Some(#(x + dx, y + dy)))
            }
          }
          Between(a, b) -> {
            case search(a, instructions), search(b, instructions) {
              Some(#(ax, ay)), Some(#(bx, by)) -> {
                let x = { ax + bx } / 2
                let y = { ay + by } / 2
                Stop(Some(#(x, y)))
              }
              _, _ -> Continue(None)
            }
          }
        }
      })
    }
  }
}

fn swap_at(items: List(a), i: Int, j: Int) -> List(a) {
  let elem_i = get_at(items, i)
  let elem_j = get_at(items, j)

  case elem_i, elem_j {
    Ok(val_i), Ok(val_j) ->
      list.index_map(items, fn(item, idx) {
        case idx {
          _ if idx == i -> val_j
          _ if idx == j -> val_i
          _ -> item
        }
      })
    _, _ -> items
  }
}

fn get_at(items: List(a), index: Int) -> Result(a, Nil) {
  items
  |> list.drop(index)
  |> list.first
}

fn gaussian_elimination(
  a_matrix: List(List(Int)),
  b: List(Int),
) -> List(Float) {
  let rows = list.length(b)
  let cols = list.length(list.first(a_matrix) |> result.unwrap([]))

  // Convert matrices to floats
  let a_matrix =
    a_matrix
    |> list.map(fn(row) {
      row
      |> list.map(fn(cell) { int.to_float(cell) })
    })

  let b = b |> list.map(fn(cell) { int.to_float(cell) })

  let initial_m_matrix: List(List(Float)) =
    list.map2(a_matrix, b, fn(i, j) { list.append(i, [j]) })

  let #(_, pivots, m_matrix) =
    list.fold_until(
      int.range(from: cols, to: -1, with: [], run: list.prepend),
      #(0, [], initial_m_matrix),
      fn(acc, col) {
        let #(pivot_row, pivots, m_matrix) = acc
        // There's no if statements... :/
        case pivot_row {
          pivot_row if pivot_row >= rows -> Stop(#(pivot_row, pivots, m_matrix))
          _ -> {
            let #(best_offset, _) =
              list.index_fold(
                m_matrix |> list.drop(pivot_row),
                #(0, 0.0),
                fn(acc, row, offset) {
                  let val = get_at(row, col) |> result.unwrap(-1.0)
                  let abs_val = float.absolute_value(val)
                  case abs_val >. acc.1 {
                    True -> #(offset, abs_val)
                    False -> acc
                  }
                },
              )
            let best_index = pivot_row + best_offset

            let to_check =
              get_at(m_matrix, best_index)
              |> result.unwrap([])
              |> get_at(col)
              |> result.unwrap(-1.0)
            let abs = float.absolute_value(to_check)
            case abs {
              abs if abs <=. 0.0 -> Continue(#(pivot_row, pivots, m_matrix))
              _ -> {
                let swapped_m_matrix = swap_at(m_matrix, pivot_row, best_index)
                let new_pivots = list.append(pivots, [#(pivot_row, col)])

                let new_m_matrix =
                  list.index_map(swapped_m_matrix, fn(m_row, i) {
                    case i >= pivot_row + 1 && i < rows {
                      True -> {
                        let a =
                          get_at(swapped_m_matrix, i)
                          |> result.unwrap([])
                          |> get_at(col)
                          |> result.unwrap(-1.0)
                        let b =
                          get_at(swapped_m_matrix, pivot_row)
                          |> result.unwrap([])
                          |> get_at(col)
                          |> result.unwrap(-1.0)

                        let factor = {
                          a /. b
                        }

                        let pivot_row_data =
                          get_at(swapped_m_matrix, pivot_row)
                          |> result.unwrap([])

                        list.index_map(m_row, fn(m_cell, j) {
                          case j >= col && j <= cols {
                            True -> {
                              let j_cell =
                                pivot_row_data
                                |> get_at(j)
                                |> result.unwrap(-1.0)
                              m_cell -. factor *. j_cell
                            }
                            _ -> {
                              m_cell
                            }
                          }
                        })
                      }
                      _ -> {
                        m_row
                      }
                    }
                  })

                Continue(#(pivot_row + 1, new_pivots, new_m_matrix))
              }
            }
          }
        }
      },
    )

  let x =
    pivots
    |> list.fold_right(list.repeat(0.0, cols), fn(acc, pivot) {
      let #(r, c) = pivot
      let m_matrix_r =
        m_matrix
        |> get_at(r)
        |> result.unwrap([])

      let sum_ax =
        m_matrix_r
        |> list.index_map(fn(cell, j) {
          case j >= c + 1 && j < cols {
            True -> {
              cell *. { get_at(acc, j) |> result.unwrap(0.0) }
            }
            False -> 0.0
          }
        })
        |> list.fold(from: 0.0, with: fn(acc, x) { acc +. x })

      let m_r_cols =
        m_matrix_r
        |> get_at(cols)
        |> result.unwrap(0.0)
      let m_r_c =
        m_matrix_r
        |> get_at(c)
        |> result.unwrap(0.0)

      acc
      |> list.index_map(fn(curr_x, i) {
        case i == c {
          True -> { m_r_cols -. sum_ax } /. m_r_c
          _ -> curr_x
        }
      })
    })

  x
}

fn find_tricky_target(
  target: String,
  instructions: Dict(String, List(Instruction)),
) -> #(Int, Int) {
  // We just do Gaussian elimination to solve this :/
  //
  // Oh jeez how do I do this in gleam with no mutations ugh

  let variable_set =
    instructions
    |> dict.fold(set.new(), fn(acc, val, inst_list) {
      let with_val = set.insert(acc, val)
      inst_list
      |> list.fold(with_val, fn(acc, inst) {
        case inst {
          Absolute(_, _) -> acc
          Relative(_, _, where) -> set.insert(acc, where)
          Between(a, b) -> acc |> set.insert(a) |> set.insert(b)
        }
      })
    })

  let variables = set.to_list(variable_set)
  let num_rows = list.length(variables)

  // We want to map the variable names -> index for easy lookup
  // when we initialize our matrix.
  let var_indices =
    variables
    |> list.index_map(fn(item, index) { #(item, index) })
    |> dict.from_list

  let #(a_matrix, b_x, b_y) =
    dict.fold(instructions, #([], [], []), fn(acc, val, instruction_list) {
      let #(a_matrix, b_x, b_y) = acc

      let #(a_matrix_tmp, b_x_tmp, b_y_tmp) =
        list.fold(instruction_list, #([], [], []), fn(inner_acc, instruction) {
          let #(a_matrix_tmp, b_x_tmp, b_y_tmp) = inner_acc
          case instruction {
            Absolute(x, y) -> {
              let val_index = var_indices |> dict.get(val) |> result.unwrap(-1)
              let row =
                list.repeat(0, num_rows)
                |> list.index_map(fn(item, i) {
                  case i {
                    _ if i == val_index -> 1
                    _ -> item
                  }
                })

              #(
                list.append(a_matrix_tmp, [row]),
                list.append(b_x_tmp, [x]),
                list.append(b_y_tmp, [y]),
              )
            }
            Relative(dx, dy, where) -> {
              let val_index = var_indices |> dict.get(val) |> result.unwrap(-1)
              let where_index =
                var_indices |> dict.get(where) |> result.unwrap(-1)
              let row =
                list.repeat(0, num_rows)
                |> list.index_map(fn(item, i) {
                  case i {
                    _ if i == val_index -> 1
                    _ if i == where_index -> -1
                    _ -> item
                  }
                })

              #(
                list.append(a_matrix_tmp, [row]),
                list.append(b_x_tmp, [dx]),
                list.append(b_y_tmp, [dy]),
              )
            }
            Between(a, b) -> {
              let val_index = var_indices |> dict.get(val) |> result.unwrap(-1)
              let a_index = var_indices |> dict.get(a) |> result.unwrap(-1)
              let b_index = var_indices |> dict.get(b) |> result.unwrap(-1)
              let row =
                list.repeat(0, num_rows)
                |> list.index_map(fn(item, i) {
                  case i {
                    _ if i == val_index -> 2
                    _ if i == a_index -> -1
                    _ if i == b_index -> -1
                    _ -> item
                  }
                })

              #(
                list.append(a_matrix_tmp, [row]),
                list.append(b_x_tmp, [0]),
                list.append(b_y_tmp, [0]),
              )
            }
          }
        })

      #(
        list.append(a_matrix, a_matrix_tmp),
        list.append(b_x, b_x_tmp),
        list.append(b_y, b_y_tmp),
      )
    })

  let solved_x = gaussian_elimination(a_matrix, b_x)
  let solved_y = gaussian_elimination(a_matrix, b_y)

  let target_index = var_indices |> dict.get(target) |> result.unwrap(-1)

  let x =
    solved_x |> get_at(target_index) |> result.unwrap(-1.0) |> float.truncate
  let y =
    solved_y |> get_at(target_index) |> result.unwrap(-1.0) |> float.truncate

  #(x, y)
}

fn part_one(instructions: Dict(String, List(Instruction))) {
  case search("SHOVEL", instructions) {
    Some(#(x, y)) ->
      io.println("Part 1: " <> int.to_string(x) <> "," <> int.to_string(y))
    _ -> Nil
  }
}

fn part_two(instructions: Dict(String, List(Instruction))) {
  let #(x, y) = find_tricky_target("X", instructions)
  io.println("Part 2: " <> int.to_string(x) <> "," <> int.to_string(y))
}

pub fn main() {
  let file_path = case argv.load().arguments {
    [file_path] -> file_path
    _ -> "input.txt"
  }

  case read_lines(file_path) {
    Ok(lines) -> {
      case parse_instructions(lines) {
        Ok(instructions) -> {
          part_one(instructions)
          part_two(instructions)
        }
        Error(_) -> io.println_error("Error parsing instructions")
      }
    }
    Error(err) -> io.println_error("Error: " <> simplifile.describe_error(err))
  }
}
