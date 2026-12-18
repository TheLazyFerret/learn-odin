//! The json stuff.

package main

import "core:fmt"
import "core:slice"
import "core:strconv"
import "core:strings"

WHITESPACES :: []u8{' ', '\n', '\r', '\t'}

// Type of error returned by the parser.
ParseError :: enum {
	None,
	ErrParsingInt,
	ErrParsingString,
	ErrParsingObject,
}

// Each value of the json. (simplfied.)
Value :: union {
	int,
	string,
	Object,
}

// Object type of the json.
Object :: distinct map[string]Value

// Recursively delete a json value.
delete_json_data :: proc(value: Value) {
	#partial switch v in value {
	case string:
		delete(v)
	case Object:
		for key, value in v {
			delete(key)
			delete_json_data(value)
		}
		delete(v)
	}
}

// Creates an example json value with recursive objects.
example_json_build :: proc() -> Value {
	// Create the last Object son.
	son_last: Object
	map_insert(&son_last, strings.clone("int"), int(384))
	map_insert(&son_last, strings.clone("string"), strings.clone("something"))
	// Create the intermediate child Object.
	son: Object
	map_insert(&son, strings.clone("object"), son_last)
	map_insert(&son, strings.clone("int"), int(283))
	map_insert(&son, strings.clone("string"), strings.clone("something"))
	// Create the root object.
	root: Object
	map_insert(&root, strings.clone("int"), int(3843))
	map_insert(&root, strings.clone("object"), son)
	map_insert(&root, strings.clone("string"), strings.clone("something"))
	return root
}

// Return true if the byte is a ASCII(or UTF-8) digit.
is_digit :: proc(byte: u8) -> bool {
	return ((byte >= 48) && (byte <= 57)) ? true : false
}

is_number_start :: proc(byte: u8) -> bool {
	return byte == '-' || is_digit(byte)
}

// Parse a single int type, returning the position where the int finished.
parse_int :: proc(data: []u8, pos: uint) -> (uint, ParseError) {
	aux := pos
	// Check the first number is between 0-9 or '-'.
	if !is_number_start(data[aux]) {
		return 0, .ErrParsingInt
	}
	if data[aux] == '0' {
		return aux + 1, .None
	}
	// Go to the next position.
	aux += 1
	for aux < len(data) {
		if !is_digit(data[aux]) {
			break
		}
		aux += 1
	}
	return aux, .None
}

// Parse a string. Expect it begins with '"' and ends with '"'.
parse_string :: proc(data: []u8, pos: uint) -> (uint, ParseError) {
	if data[pos] != '"' {
		return 0, .ErrParsingString
	}
	aux := pos + 1
	for aux < len(data) {
		if data[aux] == '"' {
			break
		}
		aux += 1
	}
	// Check if reached the end of the data.
	if (data[pos] != '"') {
		return 0, .ErrParsingString
	}
	return aux, .None
}

// Parse a single object.
parse_object :: proc(data: []u8, pos: uint) -> (res: Object, new_pos: uint, err: ParseError) {
	current_pos := pos
	object := Object{}
	if data[current_pos] != '{' {
		return {}, current_pos, .ErrParsingObject
	}
	current_pos += 1
	for current_pos < len(data) {
		current_pos = skip_whitespaces(data, current_pos)
		// Check if found the '}' that determinates the end of the object.
		if data[current_pos] == '}' {
			break
		}
		// Parse the name (a string).
		if data[current_pos] != '"' {
			return {}, current_pos, .ErrParsingObject
		}
		name_pos, name_err := parse_string(data, current_pos)
		if name_err != .None {
			return {}, current_pos, name_err
		}
		// Get the name of the slice. next to current so skip the initial '"'.
		name_bytes := data[current_pos + 1:name_pos]
		name := strings.clone(string(name_bytes))
		current_pos = name_pos + 1
		current_pos = skip_whitespaces(data, current_pos)
		// Find the separator ':'.
		if data[current_pos] != ':' {
			return {}, current_pos, name_err
		}
		current_pos += 1
		current_pos = skip_whitespaces(data, current_pos)
		if data[current_pos] == '"' {
			// The value is a string.
			value_pos, value_err := parse_string(data, current_pos)
			if value_err != .None {
				return {}, current_pos, value_err
			}
			value_bytes := data[current_pos + 1:value_pos]
			value := strings.clone(string(value_bytes))
			current_pos = value_pos + 1
			// Insert the pair in the object.
			map_insert(&object, name, value)
		} else if is_number_start(data[current_pos]) {
			// The value is a number.
			value_pos, value_err := parse_int(data, current_pos)
			if value_err != .None {
				return {}, current_pos, value_err
			}
			value_bytes := data[current_pos:value_pos]
			value, _ := strconv.parse_int(string(value_bytes))
			current_pos = value_pos
			// Insert the pair in the object.
			map_insert(&object, name, value)
		} else if data[current_pos] == '{' {
			// The value is a object.
			value, value_pos, value_err := parse_object(data, current_pos)
			if value_err != .None {
				return {}, current_pos, value_err
			}
			current_pos = value_pos + 1
			// Insert the pair in the object.
			map_insert(&object, name, value)
		} else {
			return {}, current_pos, .ErrParsingObject
		}
		current_pos = skip_whitespaces(data, current_pos)
		if data[current_pos] == ',' {
			current_pos += 1
			continue
		} else {
			break
		}
	}
	if data[current_pos] != '}' {
		return {}, current_pos, .ErrParsingObject
	}

	return object, current_pos, .None
}

// Return the index where the next character is not a whitespace.
skip_whitespaces :: proc(data: []u8, pos: uint) -> uint {
	aux := pos
	for aux < len(data) {
		if !slice.contains(WHITESPACES, data[aux]) {
			break
		}
		aux += 1
	}
	return aux
}

print_object :: proc(object : Object, indent := uint(0)) {
	fmt.println("{")
	for key, value in object {
		for _ in (0..<indent) {
			fmt.print(" ")
		}
		if _, ok := value.(Object); ok {
			fmt.printf("{} : ", key)
			print_object(value.(Object), indent + 2)
			fmt.println()
		} else {
			fmt.printfln("{} : {}", key, value)
		}
	}
	fmt.println("}")
}
