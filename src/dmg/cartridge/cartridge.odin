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
	// TODO: more types...
}

Header :: struct {
	title:        string,
	manufacturer: string,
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

@(private = "file")
ram_sizes := []u32{0, 0, 8 * 1024, 32 * 1024, 128 * 1024, 64 * 1024}

@(private = "file")
parse_header :: proc(data: []u8) -> (hdr: Header) {
	hdr.title = string(data[0x0134:0x0143])
	hdr.manufacturer = string(data[0x013f:0x0142])
	hdr.licensee = data[0x0144]
	hdr.type = Type(data[0x0147])
	hdr.rom_size = 32768 * (1 << data[0x0147])
	hdr.ram_size = ram_sizes[data[0x0148]]
	return hdr
}

load :: proc(filename: string) -> (Cartridge, bool) {
	cart: Cartridge

	data, err := os.read_entire_file(filename, context.allocator)
	if err == nil {
		cart.rom = data
		cart.hdr = parse_header(cart.rom)
		cart.ram = make([]u8, cart.hdr.ram_size) if cart.hdr.ram_size > 0 else nil
		return {}, true
	}

	return {}, false
}

unload :: proc(cart: ^Cartridge) {
	delete(cart.rom)
	delete(cart.ram)
}

