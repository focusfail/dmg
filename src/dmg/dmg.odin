package dmg

import "dmg:memory"
import "dmg:processor"


DMG :: struct {
	cpu: processor.CPU,
	bus: memory.Bus,
}

init :: proc(dmg: ^DMG, filename: string) {
	processor.init(&dmg.cpu)
	memory.rom_load(&dmg.bus, filename)
}

step :: proc(dmg: ^DMG) -> int {
	cycles := processor.step(&dmg.cpu, &dmg.bus)

	processor.timer_tick(&dmg.bus, cycles)

	return cycles
}

run :: proc(dmg: ^DMG) {
	for {
		step(dmg)
	}
}

