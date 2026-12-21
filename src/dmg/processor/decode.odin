package processor

import "dmg:memory"

decode :: proc(cpu: ^CPU, bus: ^memory.Bus, op: u8) -> int {
	x := op >> 6
	y := (op >> 3) & 7
	z := op & 7
	p := y >> 1
	q := y & 1

	switch x {
	case 0:
		switch z {
		case 0:
			switch y {
			case 0:
				return nop()
			case 1:
				return ld_nn_sp(cpu, bus)
			case 2:
				return 0 // STOP
			case 3:
				return jr_d(cpu, bus)
			case 4 ..= 7:
				return jr_cc_d(cpu, bus, CC(y - 4))
			}
		case 1:
			if q == 0 do return ld_rr_nn(cpu, bus, RR(p))
			if q == 1 do return add_hl_rr(cpu, bus, RR(p))
		case 2:
			if q == 0 do return ld_indirect_a(cpu, bus, RR_Indirect(p))
			if q == 1 do return ld_a_indirect(cpu, bus, RR_Indirect(p))
		case 3:
			if q == 0 do return inc_rr(cpu, bus, RR(p))
			if q == 1 do return dec_rr(cpu, bus, RR(p))
		case 4:
			return inc_r(cpu, bus, R(y))
		case 5:
			return dec_r(cpu, bus, R(y))
		case 6:
			return ld_r_n(cpu, bus, R(y))
		case 7:
			if y == 0 do return rlca(cpu)
			if y == 1 do return rrca(cpu)
			if y == 2 do return rla(cpu)
			if y == 3 do return rra(cpu)
			if y == 4 do return daa(cpu)
			if y == 5 do return cpl(cpu)
			if y == 6 do return scf(cpu)
			if y == 7 do return ccf(cpu)
		} // switch z

	case 1:
		if y == 6 && z == 6 {
			return halt(cpu)
		} else {
			return ld_r_r(cpu, bus, R(y), R(z))
		}
	case 2:
		return alu_r(cpu, bus, ALU_Op(y), R(z))
	case 3:
		switch z {
		case 0:
			switch y {
			case 0 ..= 3:
				return ret_cc(cpu, bus, CC(y))
			case 4:
				return ldh_nn_a(cpu, bus)
			case 5:
				return add_sp_n(cpu, bus)
			case 6:
				return ldh_a_nn(cpu, bus)
			case 7:
				return ld_hl_sp_d(cpu, bus)
			} // switch y
		case 1:
			if q == 0 do return pop_rr2(cpu, bus, RR2(p))
			else {
				if p == 0 do return ret(cpu, bus)
				if p == 1 do return reti(cpu, bus)
				if p == 2 do return jp_hl(cpu)
				if p == 3 do return ld_sp_hl(cpu)
			}
		case 2:
			switch y {
			case 0 ..= 3:
				return jp_cc_nn(cpu, bus, CC(y))
			case 4:
				return ldh_c_a(cpu, bus)
			case 5:
				return ld_nn_a(cpu, bus)
			case 6:
				return ldh_a_c(cpu, bus)
			case 7:
				return ld_a_nn(cpu, bus)
			} // switch y
		case 3:
			if y == 0 do return jp_nn(cpu, bus)
			if y == 1 {
				cb := fetch8(cpu, bus)
				cbx := cb >> 6
				cby := (cb >> 3) & 7
				cbz := cb & 7

				if cbx == 0 do return rot(cpu, bus, ROT(cby), R(cbz))
				if cbx == 1 do return bit(cpu, bus, cby, R(cbz))
				if cbx == 2 do return set(cpu, bus, cby, R(cbz))
				if cbx == 3 do return res(cpu, bus, cby, R(cbz))
			}
			if y == 6 do return di(cpu)
			if y == 7 do return ei(cpu)
		case 4:
			if y <= 3 do return call_cc(cpu, bus, CC(y))
		case 5:
			if q == 0 do return push_rr2(cpu, bus, RR2(p))
			if q == 1 && p == 0 do return call_nn(cpu, bus)
		case 6:
			return alu_n(cpu, bus, ALU_Op(y))
		case 7:
			return rst(cpu, bus, u16(y) * 8)
		} // switch z
	} // switch x

	cpu.error = .Unimplemented_Instruction
	return 0
}

