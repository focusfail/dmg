package ppu


PPU :: struct {
	vram: [0x2000]u8,
	oam:  [0x00A0]u8,
	lcdc: u8,
	stat: u8,
	scy:  u8,
	scx:  u8,
	ly:   u8,
	lyc:  u8,
	bgp:  u8,
	obp0: u8,
	obp1: u8,
	wy:   u8,
	wx:   u8,
}

