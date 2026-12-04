function [it_cond_next, it_count_next, it_active_next] = ...
    IT_Next(rst_n, stall, instr, instr_valid, opcode, ...
            it_cond_reg, it_count_reg, it_active_reg)
% =========================================================
% IT 状态机的 next-state 计算（纯组合，无 persistent）
% =========================================================
%#codegen

    % ---------- 类型断言 ----------
    assert(isa(rst_n, 'logical'));
    assert(isa(stall, 'logical'));
    assert(isa(instr, 'uint32'));
    assert(isa(instr_valid, 'logical'));
    assert(isa(opcode, 'uint8'));
    assert(isa(it_cond_reg, 'uint8'));
    assert(isa(it_count_reg, 'uint8'));
    assert(isa(it_active_reg, 'logical'));

    % ---------- 常量 ----------
    OP_IT = uint8(67);

    % ---------- 默认：保持 ----------
    it_cond_next   = it_cond_reg;
    it_count_next  = it_count_reg;
    it_active_next = it_active_reg;

    % ---------- 优先级逻辑 ----------
    if ~rst_n
        % 复位
        it_cond_next   = uint8(14);   % AL
        it_count_next  = uint8(0);
        it_active_next = false;
    elseif ~stall && instr_valid
        if opcode == OP_IT
            % 进入 IT：加载条件码和计数
            it_cond_next   = uint8(bitand(bitshift(instr, -4), uint32(15)));
            it_count_next  = it_count_of_mask(bitand(instr, uint32(15)));
            it_active_next = true;
        elseif it_active_reg
            % 退出或递减
            if it_count_reg <= 1
                it_active_next = false;
                it_count_next  = uint8(0);
            else
                it_count_next  = it_count_reg - uint8(1);
            end
        end
    end
end