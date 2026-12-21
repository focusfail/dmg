package memory

INTERCEPT :: #config(INTERCEPT, true)

import "core:fmt"
import "core:os"

Interrupt :: enum u8 {
	VBlank   = 0,
	LCD_STAT = 1,
	Timer    = 2,
	Serial   = 3,
	Joypad   = 4,
}

Interrupts :: bit_set[Interrupt;u8]

Bus :: struct {
	rom:  [0x8000]u8,
	vram: [0x2000]u8,
	eram: [0x2000]u8,
	wram: [0x2000]u8,
	oam:  [0x00a0]u8,
	io:   [0x0080]u8,
	hram: [0x007f]u8,
	ie:   Interrupts,
	ir:   Interrupts,
	div:  u16,
}

read :: proc(bus: ^Bus, addr: u16) -> u8 {
	switch addr {
	case 0x0000 ..= 0x7fff:
		return bus.rom[addr]

	case 0x8000 ..= 0x9fff:
		return bus.vram[addr - 0x8000]

	case 0xa000 ..= 0xbfff:
		return bus.eram[addr - 0xa000]

	case 0xc000 ..= 0xdfff:
		return bus.wram[addr - 0xc000]

	case 0xe000 ..= 0xfdff:
		return bus.wram[addr - 0xe000]

	case 0xfe00 ..= 0xfe9f:
		return bus.oam[addr - 0xfe00]

	case 0xfea0 ..= 0xfeff:
		return 0xff

	case 0xff00 ..= 0xff7f:
		if addr == 0xff0f do return transmute(u8)bus.ir | 0xe0
		if addr == 0xff04 do return u8(bus.div >> 8)
		return bus.io[addr - 0xff00]

	case 0xff80 ..= 0xfffe:
		return bus.hram[addr - 0xff80]

	case 0xffff:
		return transmute(u8)bus.ie
	}

	unreachable()
}

write :: proc(bus: ^Bus, addr: u16, val: u8) {
	when INTERCEPT {
		if addr == 0xff01 {
			fmt.printf("%c", val)
		}
	}

	switch addr {
	case 0x0000 ..= 0x7fff:
		bus.rom[addr] = val

	case 0x8000 ..= 0x9fff:
		bus.vram[addr - 0x8000] = val

	case 0xa000 ..= 0xbfff:
		bus.eram[addr - 0xa000] = val

	case 0xc000 ..= 0xdfff:
		bus.wram[addr - 0xc000] = val

	case 0xe000 ..= 0xfdff:
		bus.wram[addr - 0xe000] = val

	case 0xfe00 ..= 0xfe9f:
		bus.oam[addr - 0xfe00] = val

	case 0xff00 ..= 0xff7f:
		if addr == 0xff0f do bus.ir = transmute(Interrupts)(val & 0x1f)
		else if addr == 0xff04 {
			bus.div = 0
		} else do bus.io[addr - 0xff00] = val

	case 0xff80 ..= 0xfffe:
		bus.hram[addr - 0xff80] = val

	case 0xf0ff:
	case 0xffff:
		bus.ie = transmute(Interrupts)val
	}
}

bus_init :: proc(bus: ^Bus) {
	bus.io[0xff07 - 0xff00] = 0x05
}

rom_load :: proc(bus: ^Bus, filename: string) {
	bus_init(bus)
	data, err := os.read_entire_file(filename, context.allocator)
	if err != os.General_Error.None do return
	defer delete(data)

	if len(data) > len(bus.rom) do return
	copy(bus.rom[:], data[:])
}

