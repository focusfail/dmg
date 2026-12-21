package processor

import "dmg:memory"

fetch8 :: proc(cpu: ^CPU, bus: ^memory.Bus) -> u8 {
	v := memory.read(bus, cpu.pc)
	cpu.pc += 1
	return v
}

fetch16 :: proc(cpu: ^CPU, bus: ^memory.Bus) -> u16 {
	lo := u16(fetch8(cpu, bus))
	hi := u16(fetch8(cpu, bus))
	return lo | (hi << 8)
}

