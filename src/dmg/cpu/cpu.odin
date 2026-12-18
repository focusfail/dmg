package cpu

Error :: enum {
	None,
	Unimplemented_Instruction,
}

Flag :: enum u8 {
	Reserved   = 0,
	Carry      = 4,
	Half_Carry = 5,
	Subtract   = 6,
	Zero       = 7,
}

Flags :: bit_set[Flag;u8]


CPU :: struct {
	using _:  struct #raw_union {
		using _: struct {
			f: Flags,
			a: u8,
			c: u8,
			b: u8,
			e: u8,
			d: u8,
			l: u8,
			h: u8,
		},
		using _: struct {
			af: u16,
			bc: u16,
			de: u16,
			hl: u16,
		},
	},
	ime_next: bool,
	ime:      bool, // interrupt master enabler
	halt:     bool,
	sp:       u16,
	pc:       u16,
	error:    Error,
}

