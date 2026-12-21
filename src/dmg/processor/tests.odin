#+test
package processor

import "dmg:memory"

import "core:testing"

@(test)
test_cpu_register_layout :: proc(t: ^testing.T) {
	cpu: CPU

	cpu.bc = 0x1234
	testing.expect(t, cpu.b == 0x12)
	testing.expect(t, cpu.c == 0x34)

	cpu.h = 0xAB
	cpu.l = 0xCD
	testing.expect(t, cpu.hl == 0xABCD)

	cpu.af = 0x01B0
	testing.expect(t, cpu.a == 0x01)
	testing.expect(t, .Zero in cpu.f)
	testing.expect(t, .Subtract not_in cpu.f)
	testing.expect(t, .Half_Carry in cpu.f)
	testing.expect(t, .Carry in cpu.f)

	cpu.f = {.Zero, .Carry}
	testing.expect(t, cpu.af == 0x0190)
}

@(test)
test_jr_as_nop :: proc(t: ^testing.T) {
	cpu: CPU
	bus: memory.Bus
	bus.rom[0] = 0x18 // jr
	bus.rom[1] = transmute(u8)i8(-2) // d

	step(&cpu, &bus)

	testing.expect(t, cpu.pc == 0x0)
}

@(test)
test_add_half_carry :: proc(t: ^testing.T) {
	cpu: CPU
	bus: memory.Bus
	bus.rom[0] = 0x80
	cpu.af = 0xFF0
	cpu.b = 0x01

	// ADD A, B
	testing.expect(t, step(&cpu, &bus) == 4)
	testing.expect(t, cpu.error == .None)
	testing.expect(t, cpu.pc == 0x0001)
	testing.expect(t, cpu.af == 0x1020)
	testing.expect(t, cpu.b == 0x01)
}

@(test)
test_adc_wrap :: proc(t: ^testing.T) {
	cpu: CPU
	bus: memory.Bus
	bus.rom[0] = 0x88
	cpu.af = 0xFF10
	cpu.b = 0x00

	// ADC A, B
	testing.expect(t, step(&cpu, &bus) == 4)
	testing.expect(t, cpu.error == .None)
	testing.expect(t, cpu.pc == 0x0001)
	testing.expect(t, cpu.af == 0xB0)
	testing.expect(t, cpu.b == 0x00)
}

@(test)
test_sub_half_borrow :: proc(t: ^testing.T) {
	cpu: CPU
	bus: memory.Bus
	bus.rom[0] = 0x90
	cpu.af = 0x1000
	cpu.b = 0x01

	// SUB A, B
	testing.expect(t, step(&cpu, &bus) == 4)
	testing.expect(t, cpu.error == .None)
	testing.expect(t, cpu.pc == 0x0001)
	testing.expect(t, cpu.af == 0xF60)
	testing.expect(t, cpu.b == 0x01)
}

@(test)
test_sbc_full_borrow :: proc(t: ^testing.T) {
	cpu: CPU
	bus: memory.Bus
	bus.rom[0] = 0x98
	cpu.af = 0x10
	cpu.b = 0xFF

	// SBC A, B
	testing.expect(t, step(&cpu, &bus) == 4)
	testing.expect(t, cpu.error == .None)
	testing.expect(t, cpu.pc == 0x0001)
	testing.expect(t, cpu.af == 0xF0)
	testing.expect(t, cpu.b == 0xFF)
}

@(test)
test_and_zero :: proc(t: ^testing.T) {
	cpu: CPU
	bus: memory.Bus
	bus.rom[0] = 0xA0
	cpu.af = 0xF050
	cpu.b = 0x0F

	// AND A, B
	testing.expect(t, step(&cpu, &bus) == 4)
	testing.expect(t, cpu.error == .None)
	testing.expect(t, cpu.pc == 0x0001)
	testing.expect(t, cpu.af == 0xA0)
	testing.expect(t, cpu.b == 0x0F)
}

@(test)
test_xor_equal :: proc(t: ^testing.T) {
	cpu: CPU
	bus: memory.Bus
	bus.rom[0] = 0xA8
	cpu.af = 0x4270
	cpu.b = 0x42

	// XOR A, B
	testing.expect(t, step(&cpu, &bus) == 4)
	testing.expect(t, cpu.error == .None)
	testing.expect(t, cpu.pc == 0x0001)
	testing.expect(t, cpu.af == 0x80)
	testing.expect(t, cpu.b == 0x42)
}

@(test)
test_or_clears_flags :: proc(t: ^testing.T) {
	cpu: CPU
	bus: memory.Bus
	bus.rom[0] = 0xB0
	cpu.af = 0x80F0
	cpu.b = 0x01

	// OR A, B
	testing.expect(t, step(&cpu, &bus) == 4)
	testing.expect(t, cpu.error == .None)
	testing.expect(t, cpu.pc == 0x0001)
	testing.expect(t, cpu.af == 0x8100)
	testing.expect(t, cpu.b == 0x01)
}

@(test)
test_cp_preserves_a :: proc(t: ^testing.T) {
	cpu: CPU
	bus: memory.Bus
	bus.rom[0] = 0xB8
	cpu.af = 0x1000
	cpu.b = 0x21

	// CP A, B
	testing.expect(t, step(&cpu, &bus) == 4)
	testing.expect(t, cpu.error == .None)
	testing.expect(t, cpu.pc == 0x0001)
	testing.expect(t, cpu.af == 0x1070)
	testing.expect(t, cpu.b == 0x21)
}

@(test)
test_immediate_and_indirect_alu :: proc(t: ^testing.T) {
	cpu: CPU
	bus: memory.Bus
	bus.rom[0] = 0xC6
	bus.rom[1] = 0x01
	bus.rom[2] = 0x86
	cpu.a = 0xFF
	cpu.hl = 0xC000
	bus.wram[0] = 0x05

	// ADD A, 1
	testing.expect(t, step(&cpu, &bus) == 8)
	testing.expect(t, cpu.error == .None)
	testing.expect(t, cpu.pc == 0x0002)
	testing.expect(t, cpu.af == 0xB0)

	// ADD A, (HL)
	testing.expect(t, step(&cpu, &bus) == 8)
	testing.expect(t, cpu.error == .None)
	testing.expect(t, cpu.pc == 0x0003)
	testing.expect(t, cpu.af == 0x500)
	testing.expect(t, cpu.hl == 0xC000)
}

@(test)
test_inc_dec_preserve_carry :: proc(t: ^testing.T) {
	cpu: CPU
	bus: memory.Bus
	bus.rom[0] = 0x04
	bus.rom[1] = 0x05
	cpu.b = 0xFF
	cpu.af = 0x10

	// INC B
	testing.expect(t, step(&cpu, &bus) == 4)
	testing.expect(t, cpu.error == .None)
	testing.expect(t, cpu.pc == 0x0001)
	testing.expect(t, cpu.b == 0x00)
	testing.expect(t, cpu.af == 0xB0)

	// DEC B
	testing.expect(t, step(&cpu, &bus) == 4)
	testing.expect(t, cpu.error == .None)
	testing.expect(t, cpu.pc == 0x0002)
	testing.expect(t, cpu.b == 0xFF)
	testing.expect(t, cpu.af == 0x70)
}

@(test)
test_rotate_through_carry :: proc(t: ^testing.T) {
	cpu: CPU
	bus: memory.Bus
	bus.rom[0] = 0x07
	bus.rom[1] = 0x1F
	cpu.af = 0x80F0

	// RLCA
	testing.expect(t, step(&cpu, &bus) == 4)
	testing.expect(t, cpu.error == .None)
	testing.expect(t, cpu.pc == 0x0001)
	testing.expect(t, cpu.af == 0x110)

	// RRA
	testing.expect(t, step(&cpu, &bus) == 4)
	testing.expect(t, cpu.error == .None)
	testing.expect(t, cpu.pc == 0x0002)
	testing.expect(t, cpu.af == 0x8010)
}

@(test)
test_carry_toggle :: proc(t: ^testing.T) {
	cpu: CPU
	bus: memory.Bus
	bus.rom[0] = 0x37
	bus.rom[1] = 0x3F
	bus.rom[2] = 0x3F
	cpu.af = 0x42E0

	// SCF
	testing.expect(t, step(&cpu, &bus) == 4)
	testing.expect(t, cpu.error == .None)
	testing.expect(t, cpu.pc == 0x0001)
	testing.expect(t, cpu.af == 0x4290)

	// CCF
	testing.expect(t, step(&cpu, &bus) == 4)
	testing.expect(t, cpu.error == .None)
	testing.expect(t, cpu.pc == 0x0002)
	testing.expect(t, cpu.af == 0x4280)

	// CCF
	testing.expect(t, step(&cpu, &bus) == 4)
	testing.expect(t, cpu.error == .None)
	testing.expect(t, cpu.pc == 0x0003)
	testing.expect(t, cpu.af == 0x4290)
}

@(test)
test_signed_sp_offsets :: proc(t: ^testing.T) {
	cpu: CPU
	bus: memory.Bus
	bus.rom[0] = 0xE8
	bus.rom[1] = 0xFF
	bus.rom[2] = 0xF8
	bus.rom[3] = 0xFF
	cpu.sp = 0x100
	cpu.af = 0xF0

	// ADD SP, -1
	testing.expect(t, step(&cpu, &bus) == 16)
	testing.expect(t, cpu.error == .None)
	testing.expect(t, cpu.pc == 0x0002)
	testing.expect(t, cpu.sp == 0xFF)
	testing.expect(t, cpu.af == 0x00)

	// LD HL, SP-1
	testing.expect(t, step(&cpu, &bus) == 12)
	testing.expect(t, cpu.error == .None)
	testing.expect(t, cpu.pc == 0x0004)
	testing.expect(t, cpu.hl == 0xFE)
	testing.expect(t, cpu.sp == 0xFF)
	testing.expect(t, cpu.af == 0x30)
}

@(test)
test_add_hl_preserves_zero :: proc(t: ^testing.T) {
	cpu: CPU
	bus: memory.Bus
	bus.rom[0] = 0x09
	cpu.hl = 0xFFF
	cpu.bc = 0x01
	cpu.af = 0xD0

	// ADD HL, BC
	testing.expect(t, step(&cpu, &bus) == 8)
	testing.expect(t, cpu.error == .None)
	testing.expect(t, cpu.pc == 0x0001)
	testing.expect(t, cpu.hl == 0x1000)
	testing.expect(t, cpu.af == 0xA0)
}

@(test)
test_little_endian_load :: proc(t: ^testing.T) {
	cpu: CPU
	bus: memory.Bus
	bus.rom[0] = 0x21
	bus.rom[1] = 0x34
	bus.rom[2] = 0x12

	// LD HL, $1234
	testing.expect(t, step(&cpu, &bus) == 12)
	testing.expect(t, cpu.error == .None)
	testing.expect(t, cpu.pc == 0x0003)
	testing.expect(t, cpu.hl == 0x1234)
}

@(test)
test_jr_not_taken :: proc(t: ^testing.T) {
	cpu: CPU
	bus: memory.Bus
	bus.rom[0] = 0x20
	bus.rom[1] = 0xFE
	cpu.af = 0x80

	// JR NZ, -2
	testing.expect(t, step(&cpu, &bus) == 8)
	testing.expect(t, cpu.error == .None)
	testing.expect(t, cpu.pc == 0x0002)
	testing.expect(t, cpu.af == 0x80)
}

@(test)
test_jp_taken :: proc(t: ^testing.T) {
	cpu: CPU
	bus: memory.Bus
	bus.rom[0] = 0xDA
	bus.rom[1] = 0x34
	bus.rom[2] = 0x12
	cpu.af = 0x10

	// JP C, $1234
	testing.expect(t, step(&cpu, &bus) == 16)
	testing.expect(t, cpu.error == .None)
	testing.expect(t, cpu.pc == 0x1234)
	testing.expect(t, cpu.af == 0x10)
}

@(test)
test_jp_not_taken :: proc(t: ^testing.T) {
	cpu: CPU
	bus: memory.Bus
	bus.rom[0] = 0xCA
	bus.rom[1] = 0x34
	bus.rom[2] = 0x12

	// JP Z, $1234
	testing.expect(t, step(&cpu, &bus) == 12)
	testing.expect(t, cpu.error == .None)
	testing.expect(t, cpu.pc == 0x0003)
}

@(test)
test_call_not_taken :: proc(t: ^testing.T) {
	cpu: CPU
	bus: memory.Bus
	bus.rom[0] = 0xC4
	bus.rom[1] = 0x34
	bus.rom[2] = 0x12
	cpu.sp = 0xFFFE
	cpu.af = 0x80
	bus.hram[124] = 0x55

	// CALL NZ, $1234
	testing.expect(t, step(&cpu, &bus) == 12)
	testing.expect(t, cpu.error == .None)
	testing.expect(t, cpu.pc == 0x0003)
	testing.expect(t, cpu.sp == 0xFFFE)
	testing.expect(t, bus.hram[124] == 0x55)
}

@(test)
test_ret_c_taken :: proc(t: ^testing.T) {
	cpu: CPU
	bus: memory.Bus
	bus.rom[0] = 0xD8
	cpu.sp = 0xC000
	bus.wram[0] = 0x34
	bus.wram[1] = 0x12
	cpu.af = 0x90

	// RET C
	testing.expect(t, step(&cpu, &bus) == 20)
	testing.expect(t, cpu.error == .None)
	testing.expect(t, cpu.pc == 0x1234)
	testing.expect(t, cpu.sp == 0xC002)
}

@(test)
test_ret_z_not_taken :: proc(t: ^testing.T) {
	cpu: CPU
	bus: memory.Bus
	bus.rom[0] = 0xC8
	cpu.sp = 0xC000

	// RET Z
	testing.expect(t, step(&cpu, &bus) == 8)
	testing.expect(t, cpu.error == .None)
	testing.expect(t, cpu.pc == 0x0001)
	testing.expect(t, cpu.sp == 0xC000)
}

@(test)
test_pop_af_masks_flags :: proc(t: ^testing.T) {
	cpu: CPU
	bus: memory.Bus
	bus.rom[0] = 0xF1
	cpu.sp = 0xC000
	bus.wram[0] = 0xFF
	bus.wram[1] = 0x42

	// POP AF
	testing.expect(t, step(&cpu, &bus) == 12)
	testing.expect(t, cpu.error == .None)
	testing.expect(t, cpu.pc == 0x0001)
	testing.expect(t, cpu.af == 0x42F0)
	testing.expect(t, cpu.sp == 0xC002)
}

@(test)
test_ldh_read :: proc(t: ^testing.T) {
	cpu: CPU
	bus: memory.Bus
	bus.rom[0] = 0xF0
	bus.rom[1] = 0x85
	bus.hram[5] = 0x5A

	// LDH A, ($85)
	testing.expect(t, step(&cpu, &bus) == 12)
	testing.expect(t, cpu.error == .None)
	testing.expect(t, cpu.pc == 0x0002)
	testing.expect(t, cpu.a == 0x5A)
}

@(test)
test_ldh_write :: proc(t: ^testing.T) {
	cpu: CPU
	bus: memory.Bus
	bus.rom[0] = 0xE0
	bus.rom[1] = 0x85
	cpu.a = 0x5A

	// LDH ($85), A
	testing.expect(t, step(&cpu, &bus) == 12)
	testing.expect(t, cpu.error == .None)
	testing.expect(t, cpu.pc == 0x0002)
	testing.expect(t, bus.hram[5] == 0x5A)
}

@(test)
test_indirect_post_update :: proc(t: ^testing.T) {
	cpu: CPU
	bus: memory.Bus
	bus.rom[0] = 0x22
	bus.rom[1] = 0x3A
	cpu.hl = 0xC000
	cpu.a = 0x12
	bus.wram[1] = 0x34

	// LD (HL+), A
	testing.expect(t, step(&cpu, &bus) == 8)
	testing.expect(t, cpu.error == .None)
	testing.expect(t, cpu.pc == 0x0001)
	testing.expect(t, bus.wram[0] == 0x12)
	testing.expect(t, cpu.hl == 0xC001)

	// LD A, (HL-)
	testing.expect(t, step(&cpu, &bus) == 8)
	testing.expect(t, cpu.error == .None)
	testing.expect(t, cpu.pc == 0x0002)
	testing.expect(t, cpu.a == 0x34)
	testing.expect(t, cpu.hl == 0xC000)
}

@(test)
test_absolute_store_load :: proc(t: ^testing.T) {
	cpu: CPU
	bus: memory.Bus
	bus.rom[0] = 0xEA
	bus.rom[1] = 0x34
	bus.rom[2] = 0xC1
	bus.rom[3] = 0xAF
	bus.rom[4] = 0xFA
	bus.rom[5] = 0x34
	bus.rom[6] = 0xC1
	cpu.a = 0xAB

	// LD ($C134), A
	testing.expect(t, step(&cpu, &bus) == 16)
	testing.expect(t, cpu.error == .None)
	testing.expect(t, cpu.pc == 0x0003)
	testing.expect(t, bus.wram[0x134] == 0xAB)

	// XOR A
	testing.expect(t, step(&cpu, &bus) == 4)
	testing.expect(t, cpu.error == .None)
	testing.expect(t, cpu.pc == 0x0004)
	testing.expect(t, cpu.af == 0x80)

	// LD A, ($C134)
	testing.expect(t, step(&cpu, &bus) == 16)
	testing.expect(t, cpu.error == .None)
	testing.expect(t, cpu.pc == 0x0007)
	testing.expect(t, cpu.af == 0xAB80)
}

@(test)
test_push_af_keeps_accumulator :: proc(t: ^testing.T) {
	cpu: CPU
	bus: memory.Bus
	bus.rom[0] = 0xF5
	cpu.sp = 0xFFFE
	cpu.af = 0x42B0

	// PUSH AF
	testing.expect(t, step(&cpu, &bus) == 16)
	testing.expect(t, cpu.error == .None)
	testing.expect(t, cpu.pc == 0x0001)
	testing.expect(t, cpu.sp == 0xFFFC)
	testing.expect(t, bus.hram[124] == 0xB0)
	testing.expect(t, bus.hram[125] == 0x42)
}

@(test)
test_call_and_return :: proc(t: ^testing.T) {
	cpu: CPU
	bus: memory.Bus
	bus.rom[0] = 0xCD
	bus.rom[1] = 0x05
	bus.rom[2] = 0x00
	bus.rom[3] = 0x00
	bus.rom[4] = 0x00
	bus.rom[5] = 0xC9
	cpu.sp = 0xFFFE

	// CALL $0005
	testing.expect(t, step(&cpu, &bus) == 24)
	testing.expect(t, cpu.error == .None)
	testing.expect(t, cpu.pc == 0x0005)
	testing.expect(t, cpu.sp == 0xFFFC)
	testing.expect(t, bus.hram[124] == 0x03)
	testing.expect(t, bus.hram[125] == 0x00)

	// RET
	testing.expect(t, step(&cpu, &bus) == 16)
	testing.expect(t, cpu.error == .None)
	testing.expect(t, cpu.pc == 0x0003)
	testing.expect(t, cpu.sp == 0xFFFE)
}

@(test)
test_call_z_taken :: proc(t: ^testing.T) {
	cpu: CPU
	bus: memory.Bus
	bus.rom[0] = 0xCC
	bus.rom[1] = 0x34
	bus.rom[2] = 0x12
	cpu.af = 0x80
	cpu.sp = 0xC002

	// CALL Z, $1234
	testing.expect(t, step(&cpu, &bus) == 24)
	testing.expect(t, cpu.error == .None)
	testing.expect(t, cpu.pc == 0x1234)
	testing.expect(t, cpu.sp == 0xC000)
	testing.expect(t, bus.wram[0] == 0x03)
	testing.expect(t, bus.wram[1] == 0x00)
}

@(test)
test_daa_add :: proc(t: ^testing.T) {
	cpu: CPU
	bus: memory.Bus
	bus.rom[0] = 0x27
	cpu.af = 0x9A00

	// DAA after $99 + $01
	testing.expect(t, step(&cpu, &bus) == 4)
	testing.expect(t, cpu.error == .None)
	testing.expect(t, cpu.pc == 0x0001)
	testing.expect(t, cpu.af == 0x90)
}

@(test)
test_daa_sub :: proc(t: ^testing.T) {
	cpu: CPU
	bus: memory.Bus
	bus.rom[0] = 0x27
	cpu.af = 0xF60

	// DAA after $10 - $01
	testing.expect(t, step(&cpu, &bus) == 4)
	testing.expect(t, cpu.error == .None)
	testing.expect(t, cpu.pc == 0x0001)
	testing.expect(t, cpu.af == 0x940)
}

@(test)
test_ei_delay :: proc(t: ^testing.T) {
	cpu: CPU
	bus: memory.Bus
	bus.rom[0] = 0xFB
	bus.rom[1] = 0x00

	// EI
	testing.expect(t, step(&cpu, &bus) == 4)
	testing.expect(t, cpu.error == .None)
	testing.expect(t, cpu.pc == 0x0001)
	testing.expect(t, cpu.ime == false)

	// NOP
	testing.expect(t, step(&cpu, &bus) == 4)
	testing.expect(t, cpu.error == .None)
	testing.expect(t, cpu.pc == 0x0002)
	testing.expect(t, cpu.ime == true)
}

@(test)
test_halt_idle :: proc(t: ^testing.T) {
	cpu: CPU
	bus: memory.Bus
	bus.rom[0] = 0x76
	bus.rom[1] = 0x04

	// HALT with no pending interrupts
	testing.expect(t, step(&cpu, &bus) == 4)
	testing.expect(t, cpu.error == .None)
	testing.expect(t, cpu.pc == 0x0001)
	testing.expect(t, cpu.halt == true)

	// One idle machine cycle, INC B must wait
	testing.expect(t, step(&cpu, &bus) == 4)
	testing.expect(t, cpu.error == .None)
	testing.expect(t, cpu.pc == 0x0001)
	testing.expect(t, cpu.b == 0x00)
	testing.expect(t, cpu.halt == true)
}

@(test)
test_rst_38 :: proc(t: ^testing.T) {
	cpu: CPU
	bus: memory.Bus
	bus.rom[0] = 0xFF
	cpu.sp = 0xC002

	// RST $38
	testing.expect(t, step(&cpu, &bus) == 16)
	testing.expect(t, cpu.error == .None)
	testing.expect(t, cpu.pc == 0x0038)
	testing.expect(t, cpu.sp == 0xC000)
	testing.expect(t, bus.wram[0] == 0x01)
	testing.expect(t, bus.wram[1] == 0x00)
}

