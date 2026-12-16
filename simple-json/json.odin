//! The json stuff.

package main

// Each value (simplified) the json can have.
Value :: union {
	Object,
	int,
	string
}

// And object in json is a recursive structure.
Object :: struct {
	values: map[string]Value
}