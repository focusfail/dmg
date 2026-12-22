package processor

import "dmg:memory"

// Condition table
CC :: enum u8 {
	NZ,
	Z,
	NC,
	C,
}

// 8bit register table
R :: enum u8 {
	B,
	C,
	D,
	E,
	H,
	L,
	HL, // hl as address
	A,
}

// 16bit register table
RR :: enum u8 {
	BC,
	DE,
	HL,
	SP,
}

// 16bit register table
RR2 :: enum u8 {
	BC,
	DE,
	HL,
	AF,
}

RR_Indirect :: enum u8 {
	BC,
	DE,
	HLI,
	HLD,
}

read_r :: proc(cpu: ^CPU, bus: ^memory.Bus, reg: R) -> u8 {
	switch reg {
	case .B:
		return cpu.b
	case .C:
		return cpu.c
	case .D:
		return cpu.d
	case .E:
		return cpu.e
	case .H:
		return cpu.h
	case .L:
		return cpu.l
	case .HL:
		return memory.read(bus, cpu.hl)
	case .A:
		return cpu.a
	}

	unreachable()
}

write_r :: proc(cpu: ^CPU, bus: ^memory.Bus, reg: R, val: u8) {
	switch reg {
	case .B:
		cpu.b = val
	case .C:
		cpu.c = val
	case .D:
		cpu.d = val
	case .E:
		cpu.e = val
	case .H:
		cpu.h = val
	case .L:
		cpu.l = val
	case .HL:
		memory.write(bus, cpu.hl, val)
	case .A:
		cpu.a = val
	}

}

read_rr :: proc(cpu: ^CPU, reg: RR) -> u16 {
	switch reg {
	case .BC:
		return cpu.bc
	case .DE:
		return cpu.de
	case .HL:
		return cpu.hl
	case .SP:
		return cpu.sp
	}

	unreachable()
}

write_rr :: proc(cpu: ^CPU, reg: RR, val: u16) {
	switch reg {
	case .BC:
		cpu.bc = val
	case .DE:
		cpu.de = val
	case .HL:
		cpu.hl = val
	case .SP:
		cpu.sp = val
	}
}

read_rr2 :: proc(cpu: ^CPU, reg: RR2) -> u16 {
	switch reg {
	case .BC:
		return cpu.bc
	case .DE:
		return cpu.de
	case .HL:
		return cpu.hl
	case .AF:
		return cpu.af
	}

	unreachable()
}

write_rr2 :: proc(cpu: ^CPU, reg: RR2, val: u16) {
	switch reg {
	case .BC:
		cpu.bc = val
	case .DE:
		cpu.de = val
	case .HL:
		cpu.hl = val
	case .AF:
		cpu.af = val & 0xFFF0
	}
}

indirect_addr :: proc(cpu: ^CPU, reg: RR_Indirect) -> u16 {
	switch reg {
	case .BC:
		return cpu.bc
	case .DE:
		return cpu.de
	case .HLI:
		return cpu.hl
	case .HLD:
		return cpu.hl
	}

	unreachable()
}

indirect_finish :: proc(cpu: ^CPU, reg: RR_Indirect) {
	switch reg {
	case .HLI:
		cpu.hl += 1
	case .HLD:
		cpu.hl -= 1
	case .BC, .DE:
	// No modification
	}
}

test_cc :: proc(cpu: ^CPU, cc: CC) -> bool {
	switch cc {
	case .NZ:
		return .Zero not_in cpu.f
	case .Z:
		return .Zero in cpu.f
	case .NC:
		return .Carry not_in cpu.f
	case .C:
		return .Carry in cpu.f
	}

	unreachable()
}

