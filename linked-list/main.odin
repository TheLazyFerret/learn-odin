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

// Create and insert a new node and insert it in the back.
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

// Create and insert a new node and insert it in the front.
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

// Remove a node in the position p. Return false if the position is not valid.
remove_node :: proc(list: ^DoubleLinkedList($T), p: uint) -> bool {
	aux := uint(0)
	viewer := list.head
	for aux < p {
		if viewer == nil {
			return false
		}
	aux += 1
	viewer = viewer.next
	}
	if viewer == nil {
		return false
	} else if viewer == list.head {
		next := list.head.next
		next.prev = nil
		list.head = next
		free(viewer)
		return true
	} else if viewer == list.tail {
		prev := list.tail.prev
		prev.next = nil
		list.tail = prev
		free(viewer)
		return true
	}
	prev := viewer.prev
	next := viewer.next
	prev.next = next
	next.prev = prev
	free(viewer)
	return true
}

// Print the link list from head to tail.
print_list :: proc(list: DoubleLinkedList($T)) {
	viewer := list.head
	for viewer != nil {
		fmt.printf("{} ", viewer.data)
		viewer = viewer.next
	}
	fmt.println()
}

// Free all nodes in the list.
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

	fmt.println(remove_node(&list, 2))
	print_list(list)

	fmt.println(remove_node(&list, 0))
	print_list(list)

	fmt.println(remove_node(&list, 3))

	delete_list(&list)
}
