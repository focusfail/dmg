package processor

import "dmg:memory"

timer_tick :: proc(bus: ^memory.Bus, cycles: int) {
	div := memory.read(bus, 0xff04)
	div += 1
	bus.io[0xff04 - 0xff00] = div

	tac := memory.read(bus, 0xff07)
	enabled := tac & 0x04 != 0
	frequency := tac & 0x03
	bits := [4]u8{9, 3, 5, 7}
	bit := bits[tac & 0x03]
	mask := u16(1) << bit

	for _ in 0 ..< cycles {
		old := bus.div
		bus.div += 1

		falling_edge := old & mask != 0 && bus.div & mask == 0

		if enabled && falling_edge {
			tima := memory.read(bus, 0xff05)
			if tima == 0xff {
				tima = memory.read(bus, 0xff06)
				bus.ir |= {.Timer}
			} else {
				tima += 1
			}
			memory.write(bus, 0xff05, tima)
		}
	}

}

