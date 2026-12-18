package cartridge

Cartridge :: struct {
	rom: [1024 * 1024]u8,
}

read :: proc(cart: ^Cartridge, address: u16) -> u8 {
	return cart.rom[address]
}

