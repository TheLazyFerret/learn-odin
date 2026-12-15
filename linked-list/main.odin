//! Main point.

package linked_list

import "core:fmt"

// Represents each single node of the linked list.
Node :: struct($T: typeid) {
	next: ^Node(T),
	prev: ^Node(T),
	data: T,
}

// Create a node in dynamic memory.
create_node :: proc(val: $T) -> ^Node(T) {
	node := new(Node(T))
	node.data = val
	return node
}

// Represents the linked list itself. The proprety of each node is by next, being prev only a 'viewer'.
DoubleLinkedList :: struct($T: typeid) {
	head: ^Node(T),
	tail: ^Node(T),
}

// Create and insert a new node from the back.
insert_back :: proc(list: ^DoubleLinkedList($T), val: T) {
	// Allocate the new node.
	new_node := create_node(val)
	if list.head == nil && list.tail == nil {
		list.head = new_node
		list.tail = new_node
		return
	}
	last_node := list.tail
	new_node.prev = last_node
	last_node.next = new_node
	list.tail = new_node
}

insert_front :: proc(list: ^DoubleLinkedList($T), val: T) {
	new_node := create_node(val)
	if list.head == nil && list.tail == nil {
		list.head = new_node
		list.tail = new_node
	}
	first_node := list.head
	new_node.next = first_node
	first_node.prev = new_node
	list.head = new_node
}

/// Free all nodes in the list.
delete_list :: proc(list: ^DoubleLinkedList($T)) {
	for list.head != nil {
		aux := list.head
		list.head = list.head.next
		free(aux)
	}
}

main :: proc() {
	list := DoubleLinkedList(i32){}
	insert_back(&list, 0)
	insert_back(&list, 1)
	insert_back(&list, 2)
	insert_back(&list, 3)
	insert_front(&list, 67)

	viewer := list.tail
	for viewer != nil {
		fmt.println(viewer.data)
		viewer = viewer.prev
	}

	delete_list(&list)
}
