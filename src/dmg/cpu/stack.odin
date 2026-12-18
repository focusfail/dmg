package cpu

import "dmg:mmu"

stack_push8 :: proc(cpu: ^CPU, bus: ^mmu.MMU, val: u8) {
	cpu.sp -= 1
	mmu.write(bus, cpu.sp, val)
}

stack_pop8 :: proc(cpu: ^CPU, bus: ^mmu.MMU) -> u8 {
	val := mmu.read(bus, cpu.sp)
	cpu.sp += 1
	return val
}
stack_push16 :: proc(cpu: ^CPU, bus: ^mmu.MMU, val: u16) {
	stack_push8(cpu, bus, u8(val >> 8)) // hi 
	stack_push8(cpu, bus, u8(val & 0xff)) // lo
}

stack_pop16 :: proc(cpu: ^CPU, bus: ^mmu.MMU) -> u16 {
	lo := u16(stack_pop8(cpu, bus))
	hi := u16(stack_pop8(cpu, bus))
	return lo | (hi << 8)
}

