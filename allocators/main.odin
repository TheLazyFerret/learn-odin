//! Testing allocator stuff.

package main

import "core:fmt"
import "core:mem/virtual"
import "core:strings"

main :: proc() {
	// Creates an arena state. By default it is .Growing (linked-list like).
	arena: virtual.Arena
	// Creates an allocator.
	allocator := virtual.arena_allocator(&arena)

	//defer virtual.arena_free_all(&arena)

	// Use the arena allocator instead of the default normal allocator.
	context.allocator = allocator

	my_map: map[string]uint

	// Two memory reserve (for string and map).
	map_insert(&my_map, strings.clone("perro"), 5843)
	// Only one memory reserve.
	map_insert(&my_map, strings.clone("gato"), 8383)
	// Another one only memory reserve.
	map_insert(&my_map, strings.clone("zorro"), 3838)

	fmt.printfln("Map used: {}", len(my_map))
	fmt.printfln("Map reserved: {}", cap(my_map))

	// There is only one allocation. The arena chunk is big enough for all the reservers.

	fmt.printfln("Arena used: {}", arena.total_used)
	fmt.printfln("Arena reserved: {}", arena.total_reserved)
	fmt.println("Arena type: {}", arena.kind)

	// Actually does not free anything, let operative system to handle the memory at the ned of the program.
	virtual.arena_free_all(&arena)
}
