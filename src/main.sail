default Order dec

$include <prelude.sail>

type xlenbits = bits(64)

register PC : xlenbits
register nextPC : xlenbits

type regno = bits(5)

register X : vector(32, dec, xlenbits)

val rX : regno -> xlenbits
function rX(r) = X[unsigned(r)]

val wX : (regno, xlenbits) -> unit  
function wX(r, v) = X[unsigned(r)] = v

scattered union ast

union clause ast = QH : (regno, regno)
union clause ast = QX : (regno, regno)  
union clause ast = QCNOT : (regno, regno, regno)

val decode : bits(32) -> option(ast)

function decode(bv) = {
  let opcode = bv[6..0];
  let qd = bv[11..7];
  let funct3 = bv[14..12];
  let qs1 = bv[19..15];
  let qs2 = bv[24..20];
  let funct7 = bv[31..25];
  
  if (opcode == 0b0001011 & funct3 == 0b000 & funct7 == 0b0000000) then
    Some(QH(qd, qs1))
  else if (opcode == 0b0001011 & funct3 == 0b000 & funct7 == 0b0000001) then
    Some(QX(qd, qs1))
  else if (opcode == 0b0001011 & funct3 == 0b001 & funct7 == 0b0010000) then
    Some(QCNOT(qd, qs2, qs1))
  else None()
}

val execute : ast -> unit

scattered function execute

function clause execute(QH(qd, qs1)) = {
  let qbit = rX(qs1)[1..0];
  wX(qd, rX(qd)[63..2] @ 0b01);
}

function clause execute(QX(qd, qs1)) = {
  let qbit = rX(qs1)[1..0];
  let notqbit = not_vec(qbit);
  wX(qd, rX(qd)[63..2] @ notqbit);
}

function clause execute(QCNOT(qd, qs2, qs1)) = {
  let ctrl = rX(qs1)[0];
  let target = rX(qs2)[1..0];
  if ctrl == bitone then {
    let nottarget = not_vec(target);
    wX(qd, rX(qd)[63..2] @ nottarget);
  } else {
    wX(qd, rX(qd)[63..2] @ target);
  }
}

val main : unit -> unit

function main() = {
  PC = 0x0000000000001000;
  nextPC = PC + 4;
}
