package ghostty

import "core:c"

foreign import lib "./ghostty-vt.lib"

// ##########
// # Global #
// ##########

Allocator :: struct {
	ctx:    rawptr,
	vtable: ^AllocatorVtable,
}

AllocatorVtable :: struct {
	alloc:  proc "c" (ctx: rawptr, len: c.size_t, alignment: u8, ret_addr: uintptr) -> rawptr,
	resize: proc "c" (
		ctx: rawptr,
		memory: rawptr,
		memory_len: c.size_t,
		alignment: u8,
		new_len: c.size_t,
		ret_addr: uintptr,
	) -> bool,
	remap:  proc "c" (
		ctx: rawptr,
		memory: rawptr,
		memory_len: c.size_t,
		alignment: u8,
		new_len: c.size_t,
		ret_addr: uintptr,
	) -> rawptr,
	free:   proc "c" (
		ctx: rawptr,
		memory: rawptr,
		memory_len: c.size_t,
		alignment: u8,
		ret_addr: uintptr,
	),
}

Result :: enum {
	Success,
	Out_Of_Memory,
	Invalid_Value,
	Out_Of_Space,
	No_Value,
	Io_Error,
	Limit_Exceeded,
	Rejected,
	Unsupported,
}

@(link_prefix = "ghostty_")
foreign lib {
	free :: proc(allocator: ^Allocator, ptr: [^]u8, len: c.size_t) ---
}

// ############
// # Terminal #
// ############

Terminal :: distinct rawptr

@(link_prefix = "ghostty_")
foreign lib {
	terminal_new :: proc(allocator: ^Allocator, terminal: ^Terminal, cols: u16, rows: u16) -> Result ---
	terminal_vt_write :: proc(terminal: Terminal, text: [^]u8, len: c.size_t) ---
}

// #############
// # Formatter #
// #############

Formatter :: distinct rawptr

FormatterFormat :: enum {
	Plain,
	Vt,
	Html,
}

FormatterOption :: enum {
	Invalid,
	Emit,
	Unwrap,
	Trim,
	Selection,
	Extras,
}

@(link_prefix = "ghostty_")
foreign lib {
	formatter_terminal_new :: proc(allocator: ^Allocator, formatter: ^Formatter, terminal: Terminal) -> Result ---
	formatter_set :: proc(formatter: Formatter, option: FormatterOption, value: rawptr) -> Result ---
	formatter_format_alloc :: proc(formatter: Formatter, allocator: ^Allocator, out_ptr: ^^u8, out_len: ^c.size_t) -> Result ---
	formatter_free :: proc(formatter: Formatter) ---
}
