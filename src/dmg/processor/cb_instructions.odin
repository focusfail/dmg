package processor

import "dmg:memory"

ROT :: enum {
	RLC,
	RRC,
	RL,
	RR,
	SLA,
	SRA,
	SWAP,
	SRL,
}

rot :: proc(cpu: ^CPU, bus: ^memory.Bus, rot: ROT, reg: R) -> int {
	switch rot {
	case .RLC:
		val := read_r(cpu, bus, reg)
		c := val >> 7
		val <<= 1
		val |= c

		cpu.f = {}
		if c == 1 do cpu.f |= {.Carry}
		if val == 0 do cpu.f |= {.Zero}
		write_r(cpu, bus, reg, val)
	case .RRC:
		val := read_r(cpu, bus, reg)
		c := val & 0x01
		val >>= 1
		val |= (c << 7)

		cpu.f = {}
		if c == 1 do cpu.f |= {.Carry}
		if val == 0 do cpu.f |= {.Zero}
		write_r(cpu, bus, reg, val)
	case .RL:
		val := read_r(cpu, bus, reg)
		c := val >> 7
		old_c: u8 = 1 if .Carry in cpu.f else 0
		val <<= 1
		val |= old_c

		cpu.f = {}
		if c == 1 do cpu.f |= {.Carry}
		if val == 0 do cpu.f |= {.Zero}
		write_r(cpu, bus, reg, val)
	case .RR:
		val := read_r(cpu, bus, reg)
		c := val & 0x01
		old_c: u8 = 1 if .Carry in cpu.f else 0
		val >>= 1
		val |= (old_c << 7)

		cpu.f = {}
		if c == 1 do cpu.f |= {.Carry}
		if val == 0 do cpu.f |= {.Zero}
		write_r(cpu, bus, reg, val)
	case .SLA:
		val := read_r(cpu, bus, reg)
		c := val >> 7
		val <<= 1

		cpu.f = {}
		if c == 1 do cpu.f |= {.Carry}
		if val == 0 do cpu.f |= {.Zero}
		write_r(cpu, bus, reg, val)
	case .SRA:
		val := read_r(cpu, bus, reg)
		c := val & 0x01

		cpu.f = {}
		if c == 1 do cpu.f |= {.Carry}
		if val == 0 do cpu.f |= {.Zero}
		write_r(cpu, bus, reg, val)
	case .SWAP:
		val := read_r(cpu, bus, reg)
		hi := val >> 4
		lo := val & 0x0f
		val = (lo << 4) | hi

		cpu.f = {}
		if val == 0 do cpu.f |= {.Zero}
		write_r(cpu, bus, reg, val)
	case .SRL:
		val := read_r(cpu, bus, reg)
		c := val & 0x01
		val >>= 1

		cpu.f = {}
		if c == 1 do cpu.f |= {.Carry}
		if val == 0 do cpu.f |= {.Zero}
		write_r(cpu, bus, reg, val)
	}

	return 16 if reg == .HL else 8
}

bit :: proc(cpu: ^CPU, bus: ^memory.Bus, i: u8, reg: R) -> int {
	val := read_r(cpu, bus, reg)
	val = (val >> i) & 0x01

	cpu.f &= {.Carry}
	cpu.f |= {.Half_Carry}
	if val == 0 do cpu.f |= {.Zero}
	return 16 if reg == .HL else 8
}

set :: proc(cpu: ^CPU, bus: ^memory.Bus, i: u8, reg: R) -> int {
	val := read_r(cpu, bus, reg)
	val |= 1 << i
	write_r(cpu, bus, reg, val)

	return 16 if reg == .HL else 8
}

res :: proc(cpu: ^CPU, bus: ^memory.Bus, i: u8, reg: R) -> int {
	val := read_r(cpu, bus, reg)
	val &= ~(1 << i)
	write_r(cpu, bus, reg, val)

	return 16 if reg == .HL else 8
}

