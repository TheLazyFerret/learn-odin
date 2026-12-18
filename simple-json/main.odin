//! A small and very limited not efficient json parser in odin.

package main

import "core:fmt"
import "core:os"

main :: proc() {
	bytes, open_err := os.read_entire_file("./example.json", context.allocator)
	if open_err != nil {
		fmt.printfln("Error reading file: {}", open_err)
	}
	defer delete(bytes)

	object, pos, err := parse_object(bytes, 0)

	print_object(object)

	delete_json_data(object)
}
