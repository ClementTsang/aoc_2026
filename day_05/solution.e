class
    SOLUTION

create
    make


feature -- Main
    make
        local
            l_args: ARGUMENTS_32
            l_file: PLAIN_TEXT_FILE
            l_file_name: STRING
            l_buttons: LIST [STRING]
            l_value_1: INTEGER
            l_value_2: INTEGER
            l_value_3: INTEGER
            l_seen: HASH_TABLE [BOOLEAN, INTEGER]
            l_answer: INTEGER
        do
            create l_args
            create l_file_name.make_empty
            create l_seen.make(10)

            if l_args.argument_count >= 1 then
                l_file_name := l_args.argument (1).to_string_8
            else
                l_file_name := "input.txt"
            end

            create l_file.make_with_name (l_file_name)
            l_file.open_read
            l_file.read_line
            if not l_file.exhausted then
                l_buttons := l_file.last_string.twin.split (' ')
            end
            l_file.close

            ---------------- Part 1 (brute force) ----------------
            if attached l_buttons as l_attached_buttons then
                across l_attached_buttons as b1 loop
                    l_value_1 := handle_button(b1, 0)
                    across l_attached_buttons as b2 loop
                        l_value_2 := handle_button(b2, l_value_1)
                        across l_attached_buttons as b3 loop
                            l_value_3 := handle_button(b3, l_value_2)
                            l_seen.put(True, l_value_3)
                        end
                    end
                end
            end

            l_answer := 0
            if attached l_seen as l_attached_seen then
                across l_attached_seen.current_keys as s loop
                    l_answer := l_answer + s.item
                end
            end

            print ("Part 1: " + l_answer.out + "%N")

            ---------------- Part 2 (recursive) ----------------
            l_seen.wipe_out
            l_answer := 0

            if attached l_buttons as l_attached_buttons then
                if attached l_seen as l_attached_seen then
                    part_two_helper(0, l_attached_buttons, l_attached_seen)
                    across l_attached_seen.current_keys as s loop
                        l_answer := l_answer + s.item
                    end
                end
            end

            print ("Part 2: " + l_answer.out + "%N")
        end


feature -- Part Two Helper
    part_two_helper (value: INTEGER; buttons: LIST [STRING]; seen: HASH_TABLE [BOOLEAN, INTEGER])
        local
            l_new_value: INTEGER
        do
            if not seen.has(value) then
                seen.put(True, value)

                if attached buttons as attached_buttons then
                    across attached_buttons as b loop
                        l_new_value := handle_button(b, value)
                        if l_new_value <= 9999 then
                            part_two_helper(l_new_value, buttons, seen)
                        end
                    end
                end
            end
        end


feature -- To Octal
    to_octal (a_value: INTEGER): INTEGER
        local
            l_n, l_place: INTEGER
        do
            from
                l_n := a_value.abs
                l_place := 1
            until
                l_n = 0
            loop
                Result := Result + (l_n \\ 8) * l_place
                l_place := l_place * 10
                l_n := l_n // 8
            end
            if a_value < 0 then
                Result := -Result
            end
        end

feature -- Handle Button
    handle_button (button: STRING; current_value: INTEGER): INTEGER
        local
            l_tmp: STRING
        do
            -- This is kind of cheating but my input only has 1-digit numbers so...
            if button.count ~ 3 then
                Result := current_value * 10 + button.substring(2, 2).to_integer
            elseif button.starts_with("[*") then
                Result := current_value * button.substring(3, 3).to_integer
            elseif button.starts_with("[/") then
                Result := current_value // button.substring(3, 3).to_integer
            elseif button.has_substring("->") then
                l_tmp := current_value.out
                l_tmp.replace_substring_all(button.substring(2, 2), button.substring(5, 5))
                Result := l_tmp.to_integer
            elseif button ~ "[oct]" then
                Result := to_octal(current_value)
            elseif button ~ "[bksp]" then
                Result := current_value.out.substring(1, current_value.out.count - 1).to_integer
            else
                Result := current_value
            end
        end

end