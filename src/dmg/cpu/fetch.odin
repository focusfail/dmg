package cpu

import "dmg:mmu"

fetch8 :: proc(cpu: ^CPU, bus: ^mmu.MMU) -> u8 {
	v := mmu.read(bus, cpu.pc)
	cpu.pc += 1
	return v
}

fetch16 :: proc(cpu: ^CPU, bus: ^mmu.MMU) -> u16 {
	lo := u16(fetch8(cpu, bus))
	hi := u16(fetch8(cpu, bus))
	return lo | (hi << 8)
}

