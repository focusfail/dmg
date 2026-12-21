package processor

import "dmg:memory"

nop :: proc() -> int {
	return 4
}

halt :: proc(cpu: ^CPU) -> int {
	// TODO: not fully implemented
	cpu.halt = true
	return 4
}

ld_r_n :: proc(cpu: ^CPU, bus: ^memory.Bus, dst: R) -> int {
	val := fetch8(cpu, bus)
	write_r(cpu, bus, dst, val)

	return 12 if dst == .HL else 8
}

ld_r_r :: proc(cpu: ^CPU, bus: ^memory.Bus, dst, src: R) -> int {
	val := read_r(cpu, bus, src)
	write_r(cpu, bus, dst, val)

	return 8 if dst == .HL || src == .HL else 4
}

ld_rr_nn :: proc(cpu: ^CPU, bus: ^memory.Bus, dst: RR) -> int {
	val := fetch16(cpu, bus)
	write_rr(cpu, dst, val)
	return 12
}

inc_rr :: proc(cpu: ^CPU, bus: ^memory.Bus, dst: RR) -> int {
	val := read_rr(cpu, dst)
	write_rr(cpu, dst, val + 1)
	return 8
}

dec_rr :: proc(cpu: ^CPU, bus: ^memory.Bus, dst: RR) -> int {
	val := read_rr(cpu, dst)
	write_rr(cpu, dst, val - 1)
	return 8
}

inc_r :: proc(cpu: ^CPU, bus: ^memory.Bus, dst: R) -> int {
	val := read_r(cpu, bus, dst)
	result := val + 1

	cpu.f &= {.Carry}

	if result == 0 do cpu.f |= {.Zero}
	if (val & 0xF) == 0xF do cpu.f |= {.Half_Carry}

	write_r(cpu, bus, dst, result)

	return 12 if dst == .HL else 4
}

dec_r :: proc(cpu: ^CPU, bus: ^memory.Bus, dst: R) -> int {
	val := read_r(cpu, bus, dst)
	result := val - 1

	cpu.f &= {.Carry}
	cpu.f |= {.Subtract}

	if result == 0 do cpu.f |= {.Zero}
	if (val & 0xF) == 0 do cpu.f |= {.Half_Carry}

	write_r(cpu, bus, dst, result)

	return 12 if dst == .HL else 4
}

ld_indirect_a :: proc(cpu: ^CPU, bus: ^memory.Bus, dst: RR_Indirect) -> int {
	memory.write(bus, indirect_addr(cpu, dst), cpu.a)
	indirect_finish(cpu, dst)

	return 8
}

ld_a_indirect :: proc(cpu: ^CPU, bus: ^memory.Bus, src: RR_Indirect) -> int {
	cpu.a = memory.read(bus, indirect_addr(cpu, src))
	indirect_finish(cpu, src)

	return 8
}

ld_nn_sp :: proc(cpu: ^CPU, bus: ^memory.Bus) -> int {
	addr := fetch16(cpu, bus)
	memory.write(bus, addr + 0, u8(cpu.sp & 0xff)) // lo bits 
	memory.write(bus, addr + 1, u8(cpu.sp >> 8)) // hi bits
	return 20
}

add_hl_rr :: proc(cpu: ^CPU, bus: ^memory.Bus, src: RR) -> int {
	a := u32(cpu.hl)
	b := u32(read_rr(cpu, src))
	result := a + b

	cpu.f &= {.Zero}

	if (a & 0xFFF) + (b & 0xFFF) > 0xFFF {
		cpu.f |= {.Half_Carry}
	}

	if result > 0xFFFF {
		cpu.f |= {.Carry}
	}

	cpu.hl = u16(result)

	return 8
}

add_sp_n :: proc(cpu: ^CPU, bus: ^memory.Bus) -> int {
	cpu.sp = add_sp_offset(cpu, fetch8(cpu, bus))
	return 16
}

jr_d :: proc(cpu: ^CPU, bus: ^memory.Bus) -> int {
	d := i8(fetch8(cpu, bus))
	cpu.pc = u16(i32(cpu.pc) + i32(d))

	return 12
}

jr_cc_d :: proc(cpu: ^CPU, bus: ^memory.Bus, cc: CC) -> int {
	d := i8(fetch8(cpu, bus))

	if !test_cc(cpu, cc) do return 8

	cpu.pc = u16(i32(cpu.pc) + i32(d))

	return 12
}

rlca :: proc(cpu: ^CPU) -> int {
	b7 := cpu.a >> 7

	cpu.a = (cpu.a << 1) | b7

	cpu.f = {}
	if b7 != 0 do cpu.f |= {.Carry}

	return 4
}

rrca :: proc(cpu: ^CPU) -> int {
	b0 := cpu.a & 1

	cpu.a = (cpu.a >> 1) | (b0 << 7)

	cpu.f = {}
	if b0 != 0 do cpu.f |= {.Carry}

	return 4
}

rla :: proc(cpu: ^CPU) -> int {
	b7 := cpu.a >> 7
	c: u8 = 1 if .Carry in cpu.f else 0

	cpu.a = (cpu.a << 1) | c

	cpu.f = {}
	if b7 != 0 do cpu.f |= {.Carry}

	return 4
}

rra :: proc(cpu: ^CPU) -> int {
	b0 := cpu.a & 1
	c: u8 = 1 if .Carry in cpu.f else 0

	cpu.a = (cpu.a >> 1) | (c << 7)

	cpu.f = {}
	if b0 != 0 do cpu.f |= {.Carry}

	return 4
}

daa :: proc(cpu: ^CPU) -> int {
	adjustment: u8 = 0

	if .Subtract in cpu.f {
		if .Half_Carry in cpu.f {
			adjustment += 0x6
		}

		if .Carry in cpu.f {
			adjustment += 0x60
		}

		cpu.a -= adjustment
	} else {
		if .Half_Carry in cpu.f || (cpu.a & 0xf) > 0x9 {
			adjustment += 0x6
		}
		if .Carry in cpu.f || cpu.a > 0x99 {
			adjustment += 0x60
			cpu.f |= {.Carry}
		}

		cpu.a += adjustment
	}

	cpu.f -= {.Half_Carry, .Zero}
	if cpu.a == 0 do cpu.f |= {.Zero}

	return 4
}

cpl :: proc(cpu: ^CPU) -> int {
	cpu.f |= {.Half_Carry, .Subtract}
	cpu.a = ~cpu.a
	return 4
}

scf :: proc(cpu: ^CPU) -> int {
	cpu.f |= {.Carry}
	cpu.f -= {.Half_Carry, .Subtract}
	return 4
}

ccf :: proc(cpu: ^CPU) -> int {
	carry := .Carry not_in cpu.f

	cpu.f &= {.Zero}

	if carry do cpu.f |= {.Carry}

	return 4
}

alu_r :: proc(cpu: ^CPU, bus: ^memory.Bus, op: ALU_Op, reg: R) -> int {
	val := read_r(cpu, bus, reg)
	alu_execute(cpu, op, val)

	return 8 if reg == .HL else 4
}

alu_n :: proc(cpu: ^CPU, bus: ^memory.Bus, op: ALU_Op) -> int {
	val := fetch8(cpu, bus)
	alu_execute(cpu, op, val)

	return 8
}

ret :: proc(cpu: ^CPU, bus: ^memory.Bus) -> int {
	val := stack_pop16(cpu, bus)
	cpu.pc = val
	return 16
}

ret_cc :: proc(cpu: ^CPU, bus: ^memory.Bus, cc: CC) -> int {
	if !test_cc(cpu, cc) do return 8

	val := stack_pop16(cpu, bus)
	cpu.pc = val

	return 20
}

reti :: proc(cpu: ^CPU, bus: ^memory.Bus) -> int {
	cpu.ime = true

	val := stack_pop16(cpu, bus)
	cpu.pc = val
	return 16
}

push_rr2 :: proc(cpu: ^CPU, bus: ^memory.Bus, reg: RR2) -> int {
	val := read_rr2(cpu, reg)
	stack_push16(cpu, bus, val)
	return 16
}

pop_rr2 :: proc(cpu: ^CPU, bus: ^memory.Bus, reg: RR2) -> int {
	val := stack_pop16(cpu, bus)
	write_rr2(cpu, reg, val)
	return 12
}

ei :: proc(cpu: ^CPU) -> int {
	cpu.ime_next = true
	return 4
}

di :: proc(cpu: ^CPU) -> int {
	cpu.ime = false
	return 4
}

jp_hl :: proc(cpu: ^CPU) -> int {
	cpu.pc = cpu.hl
	return 4
}

jp_nn :: proc(cpu: ^CPU, bus: ^memory.Bus) -> int {
	val := fetch16(cpu, bus)
	cpu.pc = val
	return 16
}

jp_cc_nn :: proc(cpu: ^CPU, bus: ^memory.Bus, cc: CC) -> int {
	val := fetch16(cpu, bus)
	if !test_cc(cpu, cc) do return 12
	cpu.pc = val
	return 16
}

ld_sp_hl :: proc(cpu: ^CPU) -> int {
	cpu.sp = cpu.hl
	return 8
}

ldh_a_c :: proc(cpu: ^CPU, bus: ^memory.Bus) -> int {
	val := memory.read(bus, 0xff00 + u16(cpu.c))
	cpu.a = val
	return 8
}

ldh_c_a :: proc(cpu: ^CPU, bus: ^memory.Bus) -> int {
	memory.write(bus, 0xff00 + u16(cpu.c), cpu.a)
	return 8
}

ldh_nn_a :: proc(cpu: ^CPU, bus: ^memory.Bus) -> int {
	addr := 0xFF00 + u16(fetch8(cpu, bus))
	memory.write(bus, addr, cpu.a)
	return 12
}

ldh_a_nn :: proc(cpu: ^CPU, bus: ^memory.Bus) -> int {
	addr := 0xFF00 + u16(fetch8(cpu, bus))
	cpu.a = memory.read(bus, addr)
	return 12
}

ld_hl_sp_d :: proc(cpu: ^CPU, bus: ^memory.Bus) -> int {
	cpu.hl = add_sp_offset(cpu, fetch8(cpu, bus))
	return 12
}

ld_a_nn :: proc(cpu: ^CPU, bus: ^memory.Bus) -> int {
	addr := fetch16(cpu, bus)
	cpu.a = memory.read(bus, addr)

	return 16
}

ld_nn_a :: proc(cpu: ^CPU, bus: ^memory.Bus) -> int {
	addr := fetch16(cpu, bus)
	memory.write(bus, addr, cpu.a)

	return 16
}
call_nn :: proc(cpu: ^CPU, bus: ^memory.Bus) -> int {
	addr := fetch16(cpu, bus)
	stack_push16(cpu, bus, cpu.pc)
	cpu.pc = addr

	return 24
}

call_cc :: proc(cpu: ^CPU, bus: ^memory.Bus, cc: CC) -> int {
	addr := fetch16(cpu, bus)
	if !test_cc(cpu, cc) do return 12
	stack_push16(cpu, bus, cpu.pc)
	cpu.pc = addr

	return 24
}


rst :: proc(cpu: ^CPU, bus: ^memory.Bus, vec: u16) -> int {
	stack_push16(cpu, bus, cpu.pc)
	cpu.pc = vec
	return 16
}

