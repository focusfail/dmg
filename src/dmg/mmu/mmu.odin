package mmu

MMU :: struct {
	rom:  [0x8000]u8,
	vram: [0x2000]u8,
	eram: [0x2000]u8,
	wram: [0x2000]u8,
	oam:  [0x00A0]u8,
	io:   [0x0080]u8,
	hram: [0x007F]u8,
	ie:   u8,
}

read :: proc(bus: ^MMU, addr: u16) -> u8 {
	switch addr {
	case 0x0000 ..= 0x7FFF:
		return bus.rom[addr]

	case 0x8000 ..= 0x9FFF:
		return bus.vram[addr - 0x8000]

	case 0xA000 ..= 0xBFFF:
		return bus.eram[addr - 0xA000]

	case 0xC000 ..= 0xDFFF:
		return bus.wram[addr - 0xC000]

	case 0xE000 ..= 0xFDFF:
		return bus.wram[addr - 0xE000]

	case 0xFE00 ..= 0xFE9F:
		return bus.oam[addr - 0xFE00]

	case 0xFEA0 ..= 0xFEFF:
		return 0xFF

	case 0xFF00 ..= 0xFF7F:
		return bus.io[addr - 0xFF00]

	case 0xFF80 ..= 0xFFFE:
		return bus.hram[addr - 0xFF80]

	case 0xFFFF:
		return bus.ie
	}

	unreachable()
}

write :: proc(bus: ^MMU, addr: u16, val: u8) {

	switch addr {
	case 0x0000 ..= 0x7FFF:
		bus.rom[addr] = val

	case 0x8000 ..= 0x9FFF:
		bus.vram[addr - 0x8000] = val

	case 0xA000 ..= 0xBFFF:
		bus.eram[addr - 0xA000] = val

	case 0xC000 ..= 0xDFFF:
		bus.wram[addr - 0xC000] = val

	case 0xE000 ..= 0xFDFF:
		bus.wram[addr - 0xE000] = val

	case 0xFE00 ..= 0xFE9F:
		bus.oam[addr - 0xFE00] = val

	case 0xFF00 ..= 0xFF7F:
		bus.io[addr - 0xFF00] = val

	case 0xFF80 ..= 0xFFFE:
		bus.hram[addr - 0xFF80] = val

	case 0xFFFF:
		bus.ie = val
	}

}

