package processor

import "dmg:memory"

step :: proc(cpu: ^CPU, bus: ^memory.Bus) -> int {
	pending := bus.ie & bus.ir

	if cpu.halt {
		if pending == {} do return 4
		cpu.halt = false
	}

	if cpu.ime {
		for i in pending {
			bus.ir &~= {i}
			cpu.ime = false
			cpu.ime_next = false

			stack_push16(cpu, bus, cpu.pc)
			cpu.pc = 0x0040 + u16(i) * 8

			return 20
		}
	}

	if cpu.ime_next {
		cpu.ime = true
		cpu.ime_next = false
	}

	opcode := fetch8(cpu, bus)
	return decode(cpu, bus, opcode)
}

