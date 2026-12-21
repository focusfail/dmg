package dmg

main :: proc() {
	dmg: DMG
	init(&dmg, "./roms/02-interrupts.gb")
	run(&dmg)
}

