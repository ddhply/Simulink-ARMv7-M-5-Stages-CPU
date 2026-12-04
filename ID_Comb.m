function [opcode, s, cond, valid, rd, rn, rm, imm24, imm32, ...
          read_addr_1, read_en_1, read_addr_2, read_en_2, ...
          write_en, alu_op, alu_src_b, alu_use_carry, alu_shamt, ...
          alu_shift_type, reg_list] = ...
    ID_Comb(instr, instr_width, instr_valid, ...
            it_cond_reg, it_active_reg)
% =========================================================
% ID 阶段纯组合译码（不含 IT 状态机，无 persistent）
% =========================================================
%#codegen

    % ---------- 输入类型断言 ----------
    assert(isa(instr, 'uint32'));
    assert(isa(instr_width, 'logical'));
    assert(isa(instr_valid, 'logical'));
    assert(isa(it_cond_reg, 'uint8'));
    assert(isa(it_active_reg, 'logical'));

    % ---------- 常量 ----------
    OP_INV   = uint8(127);
    ALU_PASS = uint8(12);
    SH_LSL   = uint8(0);
    OP_IT    = uint8(67);

    % ---------- 默认输出 ----------
    opcode = OP_INV;
    s = false; cond = uint8(14); valid = true;
    rd = uint8(0); rn = uint8(0); rm = uint8(0);
    imm24 = uint32(0); imm32 = uint32(0);
    read_addr_1 = uint8(0); read_en_1 = false;
    read_addr_2 = uint8(0); read_en_2 = false;
    alu_op = ALU_PASS; alu_src_b = false; alu_use_carry = false;
    alu_shamt = uint8(0); alu_shift_type = SH_LSL;
    reg_list = uint16(0);
    write_en = false;

    % ---------- 组合译码 ----------
    if instr_valid
        if instr_width == 0
            [opcode, s, cond, valid, rd, rn, rm, imm24, imm32, ...
             read_addr_1, read_en_1, read_addr_2, read_en_2, ...
             alu_op, alu_src_b, alu_use_carry, alu_shamt, ...
             alu_shift_type, reg_list] = decode_16bit(instr);
        else
            [opcode, s, cond, valid, rd, rn, rm, imm24, imm32, ...
             read_addr_1, read_en_1, read_addr_2, read_en_2, ...
             alu_op, alu_src_b, alu_use_carry, alu_shamt, ...
             alu_shift_type, reg_list] = decode_32bit(instr);
        end
    else
        valid = false;
        opcode = OP_INV;
    end

    % ---------- IT 条件覆盖（用 it_* 输入，不更新状态）----------
    if it_active_reg && opcode ~= OP_IT && opcode ~= OP_INV
        cond = it_cond_reg;
    end
    if opcode == OP_IT
        cond = uint8(bitand(bitshift(instr, -4), uint32(15)));
    end

    % ---------- write_en 判定 ----------
    if valid
        write_opcodes = uint8([0 1 2 3 4 5 6 7 8 9 10 18 19 20 32 ...
                               15 49 58 77 80 81 16 30 21 29 55 ...
                               53 28 42 31 45 54 46 47 70 88 83 72 ...
                               43 60 44 84 86 61]);
        if any(opcode == write_opcodes)
            write_en = true;
        end
    end
end