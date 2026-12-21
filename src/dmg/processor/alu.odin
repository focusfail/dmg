package processor

ALU_Op :: enum u8 {
	ADD,
	ADC,
	SUB,
	SBC,
	AND,
	XOR,
	OR,
	CP,
}


add8 :: proc(cpu: ^CPU, a, b, carry: u8) -> u8 {
	sum := u16(a) + u16(b) + u16(carry)
	result := u8(sum)

	cpu.f = {}

	if result == 0 {
		cpu.f |= {.Zero}
	}

	if (a & 0xF) + (b & 0xF) + carry > 0xF {
		cpu.f |= {.Half_Carry}
	}

	if sum > 0xFF {
		cpu.f |= {.Carry}
	}

	return result
}

sub8 :: proc(cpu: ^CPU, a, b, carry: u8) -> u8 {
	rhs := u16(b) + u16(carry)
	result := u8(u16(a) - rhs)

	cpu.f = {.Subtract}

	if result == 0 {
		cpu.f |= {.Zero}
	}

	if (a & 0xF) < (b & 0xF) + carry {
		cpu.f |= {.Half_Carry}
	}

	if u16(a) < rhs {
		cpu.f |= {.Carry}
	}

	return result
}

alu_execute :: proc(cpu: ^CPU, op: ALU_Op, val: u8) {
	carry: u8 = 1 if .Carry in cpu.f else 0

	switch op {
	case .ADD:
		cpu.a = add8(cpu, cpu.a, val, 0)
	case .ADC:
		cpu.a = add8(cpu, cpu.a, val, carry)
	case .SUB:
		cpu.a = sub8(cpu, cpu.a, val, 0)
	case .SBC:
		cpu.a = sub8(cpu, cpu.a, val, carry)
	case .AND:
		cpu.a &= val
		cpu.f = {.Half_Carry}
		if cpu.a == 0 do cpu.f |= {.Zero}
	case .XOR:
		cpu.a ~= val
		cpu.f = {}
		if cpu.a == 0 do cpu.f |= {.Zero}
	case .OR:
		cpu.a |= val
		cpu.f = {}
		if cpu.a == 0 do cpu.f |= {.Zero}
	case .CP:
		_ = sub8(cpu, cpu.a, val, 0)
	}
}

add_sp_offset :: proc(cpu: ^CPU, offset: u8) -> u16 {
	sp := cpu.sp
	n := u16(offset)

	cpu.f = {}

	if (sp & 0xF) + (n & 0xF) > 0xF {
		cpu.f |= {.Half_Carry}
	}

	if (sp & 0xFF) + n > 0xFF {
		cpu.f |= {.Carry}
	}

	return u16(i32(sp) + i32(i8(offset)))
}

