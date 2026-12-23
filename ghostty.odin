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

// ###############
// # RenderState #
// ###############

RenderState :: distinct rawptr

RenderStateRowIterator :: distinct rawptr

RenderStateRowCells :: distinct rawptr

RenderStateData :: enum {
	Invalid,
	Cols,
	Rows,
	Dirty,
	Row_Iterator,
	Color_Background,
	Color_Foreground,
	Color_Cursor,
	Color_Cursor_Has_Value,
	Color_Palette,
	Cursor_Visual_Style,
	Cursor_Visible,
	Cursor_Blinking,
	Cursor_Password_Input,
	Cursor_Viewport_Has_Value,
	Cursor_Viewport_X,
	Cursor_Viewport_Y,
	Cursor_Viewport_Wide_Tail,
	Cursor,
	Colors,
	Overscan,
	Overscan_Request,
	Image_Iterator,
	Image_Placements_Generation,
}

RenderStateRowData :: enum {
	Invalid,
	Dirty,
	Raw,
	Cells,
	Selection,
	Cells_Raw,
	Viewport_Y,
	Id,
}

RenderStateRowCellsData :: enum {
	Invalid,
	Raw,
	Style,
	Graphemes_Len,
	Graphemes_Buf,
	Bg_Color,
	Fg_Color,
	Selected,
	Has_Styling,
	Graphemes_Utf8,
}

@(link_prefix = "ghostty_")
foreign lib {
	render_state_new :: proc(allocator: ^Allocator, state: ^RenderState) -> Result ---
	render_state_row_iterator_new :: proc(allocator: ^Allocator, row_iter: ^RenderStateRowIterator) -> Result ---
	render_state_row_cells_new :: proc(allocator: ^Allocator, row_cells: ^RenderStateRowCells) -> Result ---
	render_state_update :: proc(state: RenderState, terminal: Terminal) -> Result ---
	render_state_get :: proc(state: RenderState, data: RenderStateData, out: rawptr) -> Result ---
	render_state_row_iterator_next_dirty :: proc(iterator: RenderStateRowIterator, out: ^u16) -> bool ---
	render_state_row_get :: proc(iterator: RenderStateRowIterator, data: RenderStateRowData, out: rawptr) -> Result ---
	render_state_row_cells_next :: proc(cells: RenderStateRowCells) -> bool ---
	render_state_row_cells_get :: proc(cells: RenderStateRowCells, data: RenderStateRowCellsData, out: rawptr) -> Result ---
	render_state_clean :: proc(state: RenderState) -> Result ---
}

// #########
// # Style #
// #########

Style :: struct {
	fg_color:        StyleColor,
	bg_color:        StyleColor,
	underline_color: StyleColor,
	flags:           StyleFlags,
	reserved:        u16,
}

StyleColor :: struct {
	tag:   u8,
	value: StyleColorValue,
}

StyleColorValue :: union {
	ColorPaletteIndex,
	ColorRgb,
}

ColorPaletteIndex :: distinct u8

ColorRgb :: struct {
	r: u8,
	g: u8,
	b: u8,
}

StyleFlags :: distinct u16

STYLE_FLAG_BOLD: StyleFlags : 1 << 0
STYLE_FLAG_ITALIC: StyleFlags : 1 << 1
STYLE_FLAG_FAINT: StyleFlags : 1 << 2
STYLE_FLAG_BLINK: StyleFlags : 1 << 3
STYLE_FLAG_INVERSE: StyleFlags : 1 << 4
STYLE_FLAG_INVISIBLE: StyleFlags : 1 << 5
STYLE_FLAG_STRIKETHROUGH: StyleFlags : 1 << 6
STYLE_FLAG_OVERLINE: StyleFlags : 1 << 7

// ##########
// # Buffer #
// ##########

Buffer :: struct {
	ptr: [^]u8,
	cap: c.size_t,
	len: c.size_t,
}
