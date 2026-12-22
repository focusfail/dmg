package cartridge

import "core:os"

Type :: enum u8 {
	Rom_Only = 0x0,
	MBC1,
	MBC1_RAM,
	MBC1_RAM_Battery,
	MBC2,
	MBC2_Battery,
	ROM_RAM,
	ROM_RAM_Battery,
}

Header :: struct {
	title:        string,
	manufacturer: u8,
	licensee:     u8,
	type:         Type,
	rom_size:     u32,
	ram_size:     u32,
}

Cartridge :: struct {
	rom: []u8,
	ram: []u8,
	hdr: Header,
}

load :: proc(filename: string) -> Cartridge {
	cart: Cartridge

	data, err := os.read_entire_file(filename, context.allocator)
	if err != nil {

	}

	return cart
}

unload :: proc()

