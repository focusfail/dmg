package cpu

import "dmg:mmu"

step :: proc(cpu: ^CPU, bus: ^mmu.MMU) -> int {
	if cpu.halt do return 4
	if cpu.ime_next {
		cpu.ime = true
		cpu.ime_next = false
	}

	opcode := fetch8(cpu, bus)

	return decode(cpu, bus, opcode)
}

