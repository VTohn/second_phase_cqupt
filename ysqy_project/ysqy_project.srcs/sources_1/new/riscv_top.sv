`timescale 1ns / 1ps
`include "./defines.vh"
import my_package::*;

module riscv_top #(
    parameter bit ENABLE_CACHED_FETCH = 1'b0,
    parameter bit CACHED_TRAIN_PIPELINE = 1'b0,
    parameter bit CACHED_BALANCED_SUM = 1'b0,
    parameter bit CACHED_PREHASH = 1'b0
) (
    input                        rst,
    input                        clk,
    output dualwords             write_data_wb_v,
    output dualwords             pc_output_v,
    output dualwords             inst_data_if_v,
    output logic           [4:0] rs1_addr_id_v,
    output logic           [4:0] rs2_addr_id_v,
    output dualwords             rs1_data_id_v,
    output dualwords             rs2_data_id_v,
    output dualwords             imm_data_id_v,
    output decode_signal_t       decode_signal_id_v,

    output dualwords       rs1_data_ex_v,
    output dualwords       rs2_data_ex_v,
    output dualwords       imm_data_ex_v,
    output dualwords       alu_res_ex_v,
    output dualwords       forward_rs1_data_v,
    output dualwords       forward_rs2_data_v,
    output signal          forward_rs1_flag_v,
    output signal          forward_rs2_flag_v,
    output decode_signal_t decode_signal_ex_v,

    output reg_addr        rd_addr_wb_v,
    output decode_signal_t decode_signal_mem_v
);
    signal mem_stall;  // 内存导致的stall
    signal operand_wait, front_stall, redirect;
    assign front_stall = mem_stall || (operand_wait && !redirect);

    dualwords pc_jump_i;
    dualwords pc_output;
    signal    pc_jump_sign_i;

    pc_counter u_pc_counter (
        .pc_jump_i     (pc_jump_i),
        .pc_jump_sign_i(pc_jump_sign_i),  // 这里的jump 和flag都已经在后面赋值
        .stall_flag_i  (front_stall),
        .clk           (clk),
        .rst           (rst),
        .pc_output     (pc_output)        // the addr of the instruction, AKA pc
    );

    dualwords inst_data_if;
    dualwords inst_addr_if;
    assign inst_addr_if = pc_output;

    mem_inst mem_inst (
        .addr(pc_output),
        .inst(inst_data_if)
    );

    dualwords inst_data_id;
    dualwords inst_addr_id;

    //====================================================================================
    //
    //  ID period: 
    //      这里有两个模块：decoder 和 regile(read)。
    //      输入为inst_data和inst_addr(pc)
    //      
    //      输出：  decode_signal   （由后面所有阶段消费，需要一路透穿）            INFO:
    //              rd_addr         （由regfile(write)写回阶段消费，需要一路透传）  INFO:
    //              aluop           （由alu消费）
    //              rs1_data        （由alu计算阶段消费）
    //              rs2_data        （由alu计算和mem存储数据消费）
    //              imm_data        （由alu计算阶段消费，根据控制信号选择rs2/imm）
    //
    //====================================================================================

    if_id_reg u_if_id_reg (
        .clk        (clk),
        .rst        (rst),
        .flush      (redirect),
        .stall      (front_stall),
        .inst_data_i(inst_data_if),
        .inst_addr_i(inst_addr_if),
        .inst_data_o(inst_data_id),
        .inst_addr_o(inst_addr_id)
    );

    logic [4:0] rs1_addr_id;
    logic [4:0] rs2_addr_id;
    logic [4:0] rd_addr_id;
    logic [3:0] aluop_id;
    dualwords imm_data_id;
    decode_signal_t decode_signal_id;
    signal uses_rs1_id, uses_rs2_id;

    // Raw instruction fields can be immediates, not register operands.
    // 对于这些指令才有rs1 / rs2 作为寄存器
    assign uses_rs2_id = (inst_data_id[6:0] == `OP_COMMON_R) ||
                         decode_signal_id.mem_write ||
                         (decode_signal_id.pc_branch && inst_data_id[6:0] == `OP_BRCH_B);
    assign uses_rs1_id = uses_rs2_id || decode_signal_id.mem_read ||
                         (inst_data_id[6:0] == `OP_COMMON_I) ||
                         (decode_signal_id.pc_branch && inst_data_id[6:0] == `OP_JALR_I);

    decoder u_decoder (
        .inst_I        (inst_data_id),
        .rst           (rst),
        .aluop_O       (aluop_id),
        .imm_O         (imm_data_id),
        .rs1_O         (rs1_addr_id),
        .rs2_O         (rs2_addr_id),
        .rd_O          (rd_addr_id),
        .decode_sig_t_O(decode_signal_id)
    );

    dualwords rs1_data_id;
    dualwords rs2_data_id;

    logic [4:0] rd_addr_wb;
    dualwords write_data_wb;

    //===========================================================================================
    //
    //  EX period: 
    //      这里有两个模块：alu和异步的pc_branch
    //      
    //      输入：  decode_signal   （由后面所有阶段消费，需要一路透穿）            INFO:
    //              rd_addr         （由regfile(write)写回阶段消费，需要一路透传）  INFO:
    //              rs2_data        （由alu计算和mem存储数据消费，需要一路透传到mem）   INFO:
    //              aluop           （由alu消费）
    //              rs1_data        （由alu计算阶段消费）
    //              imm_data        （由alu计算阶段消费，根据控制信号选择rs2/imm）
    //
    //      输出：  alu_result      （alu的输出计算结果。如果有访存，在mem阶段是偏移地址）
    //              signal_t        （alu输出的跳转控制信号，配合decode_signal异步进入pc_branch
    //                                  pc_branch输出是否跳转和跳转地址）
    //              ddecode_signal
    //
    //===========================================================================================

    signal [3:0] aluop_ex;
    dualwords imm_data_ex;
    dualwords rs1_data_ex;
    dualwords rs2_data_ex;
    dualwords inst_addr_ex;
    dualwords rs1_data_forwarded;  // assigned in forwards_detecting
    dualwords rs2_data_forwarded;  // assigned in forwards_detecting
    logic [4:0] rd_addr_ex;
    decode_signal_t decode_signal_ex;

    id_ex_reg u_id_ex_reg (
        .clk           (clk),
        .rst           (rst),
        .flush         (redirect || (operand_wait && !mem_stall)),
        .stall         (mem_stall),
        .aluop_i       (aluop_id),
        .imm_i         (imm_data_id),
        .rs1_i         (rs1_data_forwarded),
        .rs2_i         (rs2_data_forwarded),
        .pc_i          (inst_addr_id),
        .rd_i          (rd_addr_id),
        .decode_sig_t_i(decode_signal_id),
        .aluop_o       (aluop_ex),
        .imm_o         (imm_data_ex),
        .rs1_o         (rs1_data_ex),
        .rs2_o         (rs2_data_ex),
        .pc_o          (inst_addr_ex),
        .rd_o          (rd_addr_ex),
        .decode_sig_t_o(decode_signal_ex)
    );

    dualwords alu_res_ex;

    alu u_alu (
        .aluop_I    (aluop_ex),
        .sign_flag_I(decode_signal_ex.sign_flag),
        .cpm_flag_I (decode_signal_ex.cmp_flag),
        .alurs_imm_I(decode_signal_ex.alusc_imm),
        .rs1_I      (rs1_data_ex),
        .rs2_I      (rs2_data_ex),
        .imm_I      (imm_data_ex),
        .alu_O      (alu_res_ex),
        .alu_sig_t_O()
    );

    signal pc_branch_flag_o;
    dualwords pc_branch_data_o;
    signal branch_eq_ex, branch_lt_ex;

    // Shadow prediction: ID scores, EX trains; PC redirect stays unchanged.
    signal branch_prediction_id, branch_train_ex;
    logic [3:0] pred_history_id, pred_history_ex;
    logic signed [10:0] pred_score_id, pred_score_ex;

    assign branch_train_ex = !mem_stall && decode_signal_ex.pc_branch && // 分支指令最好在ID阶段就分出来。
        ((decode_signal_ex.jump_type == `JP_BEQ) ||
         (decode_signal_ex.jump_type == `JP_BNE) ||
         (decode_signal_ex.jump_type == `JP_BLT_BLTU) ||
         (decode_signal_ex.jump_type == `JP_BGE_BGEU));

    // Match ID/EX flush/stall so training uses the original prediction context.
    always_ff @(posedge clk) begin
        if (rst || redirect || (operand_wait && !mem_stall)) begin
            pred_history_ex <= '0;
            pred_score_ex   <= '0;
        end else if (!mem_stall) begin
            pred_history_ex <= pred_history_id;
            pred_score_ex   <= pred_score_id;
        end
    end

    branch_predictor u_branch_predictor (
        .clk(clk),
        .rst(rst),
        .predict_pc_i(inst_addr_id),
        .predict_result_o(branch_prediction_id),
        .predict_history_o(pred_history_id),
        .predict_score_o(pred_score_id),
        .update_valid_i(branch_train_ex),
        .update_pc_i(inst_addr_ex),
        .update_taken_i(pc_branch_flag_o),
        .update_history_i(pred_history_ex),
        .update_score_i(pred_score_ex)
    );

    // Branch comparisons use the forwarded register values, not ALU operand B.
    // Flipping bit 31 maps signed order to unsigned order for one comparator.
    assign branch_eq_ex = (rs1_data_ex == rs2_data_ex);
    assign branch_lt_ex = ({rs1_data_ex[31] ^ decode_signal_ex.sign_flag, rs1_data_ex[30:0]} <
                           {rs2_data_ex[31] ^ decode_signal_ex.sign_flag, rs2_data_ex[30:0]});

    pc_branch u_pc_branch (
        .decode_signal_i (decode_signal_ex),
        .pc_i            (inst_addr_ex),
        .imm_i           (imm_data_ex),
        .alu_result_i    (alu_res_ex),
        .zero_i          (branch_eq_ex),
        .cmp_i           (branch_lt_ex),
        .pc_branch_flag_o(pc_branch_flag_o),
        .pc_addr_o       (pc_branch_data_o)
    );

    // Baseline and active fetch share the same EX resolution and flush signals.
    dualwords actual_next_ex;
    logic branch_next_miss_ex, direction_miss_ex;
    assign actual_next_ex = pc_branch_flag_o ? pc_branch_data_o : inst_addr_ex + 32'd4;

    generate if (ENABLE_CACHED_FETCH) begin : g_cached_fetch
        logic [7:0] context_if, context_id, context_ex;
        logic conditional_if, taken_if, taken_id, taken_ex;
        logic same_target_if, same_target_id, same_target_ex;
        dualwords offset_if, target_if;
        dualwords training_pc_ex;

        if (CACHED_PREHASH) begin : g_prehash
            logic [4:0] row_id, row_ex;
            assign row_id = inst_addr_id[6:2] ^ inst_addr_id[11:7] ^ inst_addr_id[16:12] ^
                            inst_addr_id[21:17] ^ inst_addr_id[26:22] ^ inst_addr_id[31:27];
            // Only valid EX branches use this row. The same stall as ID/EX
            // holds it; a flush injects a bubble, so no data clear is needed.
            always_ff @(posedge clk) if (!mem_stall) row_ex <= row_id;
            // Hashing a PC with only bits [6:2] populated is the identity.
            assign training_pc_ex = {25'b0, row_ex, 2'b0};
        end else begin : g_ex_hash
            assign training_pc_ex = inst_addr_ex;
        end

        // The direction and B-immediate are both available in IF. JAL/JALR
        // retain the baseline EX redirect; reserved B funct3 values are ignored.
        assign conditional_if = (inst_data_if[6:0] == `OP_BRCH_B) &&
                                (inst_data_if[14:13] != 2'b01);
        assign offset_if = {{19{inst_data_if[31]}}, inst_data_if[31],
                            inst_data_if[7], inst_data_if[30:25], inst_data_if[11:8], 1'b0};
        assign target_if = inst_addr_if + offset_if;
        assign taken_if = conditional_if && context_if[1];
        assign same_target_if = (offset_if == 32'd4);

        hybrid_branch_predictor #(.PIPELINED_TRAIN(CACHED_TRAIN_PIPELINE),
            .BALANCED_CACHE_SUM(CACHED_BALANCED_SUM)) u_cached_global (
            .clk(clk), .rst(rst), .predict_pc_i(inst_addr_if),
            .predict_taken_o(), .predict_use_local_o(), .predict_context_o(context_if),
            .update_valid_i(branch_train_ex), .update_pc_i(training_pc_ex),
            .update_taken_i(pc_branch_flag_o), .update_context_i(context_ex)
        );

        // Mirror the actual instruction registers: hold on stall and discard
        // the context of a squashed instruction, not of the resolver.
        always_ff @(posedge clk) begin
            if (rst || redirect)
                {context_id, taken_id, same_target_id} <= '0;
            else if (!front_stall)
                {context_id, taken_id, same_target_id} <= {context_if, taken_if, same_target_if};

            if (rst || redirect || (operand_wait && !mem_stall))
                {context_ex, taken_ex, same_target_ex} <= '0;
            else if (!mem_stall)
                {context_ex, taken_ex, same_target_ex} <= {context_id, taken_id, same_target_id};
        end

        assign direction_miss_ex = branch_train_ex && (taken_ex != pc_branch_flag_o);
        // A direct B target is deterministic; only a direction miss with
        // distinct target/fall-through addresses can change the next PC.
        assign branch_next_miss_ex = direction_miss_ex && !same_target_ex;
        assign redirect = branch_next_miss_ex ||
                          (!mem_stall && !branch_train_ex && pc_branch_flag_o);
        assign pc_jump_i = redirect ? actual_next_ex : target_if;
        assign pc_jump_sign_i = redirect || taken_if;
    end else begin : g_baseline_fetch
        assign branch_next_miss_ex = branch_train_ex && pc_branch_flag_o && (imm_data_ex != 32'd4);
        assign direction_miss_ex = branch_train_ex && pc_branch_flag_o;
        assign redirect = pc_branch_flag_o && !mem_stall;
        assign pc_jump_i = pc_branch_data_o;
        assign pc_jump_sign_i = redirect;
    end endgenerate

    //===========================================================================================
    //
    //  MEM period:
    //      这里就只有一个模块：mem_data
    //
    //  需要注意的是：这里需要根据decode_signal来判断这条指令是否是访存指令。
    //          如果是，那么alu_result会被输入进mem_data作为偏移后的访存地址；
    //          如果不是，那么这个上层模块应该将alu_result原样输进regfiles的写端口。
    //
    //      输入：  decode_signal   （由后面所有阶段消费，需要一路透穿）            INFO:
    //              rd_addr         （由regfile(write)写回阶段消费，需要一路透传）  INFO:
    //              rs2_data        （作为write_data被消费）                        INFO:
    //              alu_result
    //
    //      输出：  write_back_data
    //              rd_addr
    //              ddecode_signal
    //
    //===========================================================================================

    // dualwords addr_mem;      INFO: I don't know what is it used for. I think I'll maybe just comment it.
    dualwords alu_res_mem;
    dualwords link_pc_mem;
    decode_signal_t decode_signal_mem;
    dualwords rs2_data_mem;

    ex_mem_reg u_ex_mem_reg (
        .clk            (clk),
        .rst            (rst),
        .stall          (mem_stall),
        .alu_i          (alu_res_ex),
        .rs2_i          (rs2_data_ex),
        .rd_addr_i      (rd_addr_ex),
        .decode_signal_i(decode_signal_ex),
        .addr_o         (alu_res_mem),
        .rd_addr_o      (rd_addr_wb),
        .wdata          (rs2_data_mem),
        .decode_signal_o(decode_signal_mem)
    );

    // Carry the link instruction's PC alongside EX/MEM without changing its ports.
    always_ff @(posedge clk) begin
        if (rst) link_pc_mem <= '0;
        else if (!mem_stall) link_pc_mem <= inst_addr_ex;
    end

    signal sl_done;
    assign sl_done = `TRUE;
    dualwords   mem_read_data_o;
    data_trap_t mem_trap;
    signal mem_result_ready, mem_reg_write;

    assign mem_result_ready = !mem_stall;
    assign mem_reg_write = decode_signal_mem.reg_write &&
                           !(mem_trap.unaligned_trap || mem_trap.accessing_trap);

    mem_data u_mem_data (
        .addr_i     (alu_res_mem),
        .wdata      (rs2_data_mem),
        .mem_read_i (decode_signal_mem.mem_read),
        .mem_write_i(decode_signal_mem.mem_write),
        .sl_done    (sl_done),
        .mem_lenth_i(decode_signal_mem.mem_l),
        .load_signed(decode_signal_mem.load_signed),
        .clk        (clk),
        .rst        (rst),
        .data_o     (mem_read_data_o),
        .stall_o    (mem_stall),
        .traps_o    (mem_trap)
    );

    //===========================================================================================
    //  
    //  WB period:
    //      我们需要搞清楚regfiles的端口到底都是干啥的。首先：
    //          读端口（在id阶段产生）：
    //                  rs1_addr rs1_data
    //                  rs2_addr rs2_data
    //          写端口：
    //              这里需要注明的是mem_wb到底有没有这个流水线寄存器呢？实际上
    //              是有的，就是regfiles的写端口本身自带的ff触发器。问题在于我
    //              们要怎么理解它的时序？
    //              well  实际上，在mem 阶段的数据准备好了之后，当数据已经放到
    //              写端口之后就已经算是准备好了……所有的控制信号就是mem 阶段放
    //              出来的
    //
    //===========================================================================================

    // pc_data_i 是U型指令需要的pc数据，即在ex之前的。
    regfiles u_regfiles (
        .rst         (rst),
        .clk         (clk),
        .rs1rs_pc    (decode_signal_id.rs1sr_pc),
        .rs1_zero    (decode_signal_id.rs1_zero),
        .reg_write   (mem_reg_write && mem_result_ready),
        .addr1_i     (rs1_addr_id),
        .addr2_i     (rs2_addr_id),
        .write_addr_i(rd_addr_wb),
        .write_data_i(write_data_wb),
        .pc_data_i   (inst_addr_id),
        .rs1_o       (rs1_data_id),
        .rs2_o       (rs2_data_id)
    );

    //=========================
    //forward_detecting 
    //=========================
    signal forward_rs1_flag;
    signal forward_rs2_flag;
    dualwords forward_rs1_data;
    dualwords forward_rs2_data;
    signal alu_forward_rs1, alu_forward_rs2;
    dualwords alu_forward_data_rs1, alu_forward_data_rs2;
    signal ex_rs1, ex_rs2, mem_rs1, mem_rs2;  // 
    signal ex_alu_writer, mem_alu_writer;

    // 特么确实不应该来让GPT来做这个……完全没有good taste
    // 这里是判断是否ex_rs1可以写回
    assign ex_rs1 = uses_rs1_id && decode_signal_ex.reg_write 
                                && rd_addr_ex != '0 && rs1_addr_id == rd_addr_ex;
    assign ex_rs2 = uses_rs2_id && decode_signal_ex.reg_write 
                                && rd_addr_ex != '0 && rs2_addr_id == rd_addr_ex;

    // 这里判断是否mem阶段可以被写回
    assign mem_rs1 = uses_rs1_id && mem_reg_write && rd_addr_wb != '0 && rs1_addr_id == rd_addr_wb;
    assign mem_rs2 = uses_rs2_id && mem_reg_write && rd_addr_wb != '0 && rs2_addr_id == rd_addr_wb;

    // 依赖指令有写回并且不是跳转，并且不是访存
    // WARNING: BAAAAAD TASTEEEEE
    assign ex_alu_writer = decode_signal_ex.reg_write && !decode_signal_ex.mem_read && !decode_signal_ex.link;
    assign mem_alu_writer = mem_reg_write && !decode_signal_mem.link;

    // 如果访问操作还没有读出来，就继续等着
    assign operand_wait = decode_signal_ex.mem_read && (ex_rs1 || ex_rs2);

    forwards_detecting u_forwards_detecting (
        .rd_addr_ex      (ex_alu_writer ? rd_addr_ex : 5'd0),
        .rd_addr_mem     (mem_alu_writer ? rd_addr_wb : 5'd0),
        .rs1_addr_id     (uses_rs1_id ? rs1_addr_id : 5'd0),
        .rs2_addr_id     (uses_rs2_id ? rs2_addr_id : 5'd0),
        .alu_res_ex      (alu_res_ex),
        .alu_res_mem     (alu_res_mem),
        .mem_read_mem    (decode_signal_mem.mem_read),
        .mem_write_mem   (decode_signal_mem.mem_write),
        .forward_rs1_flag(alu_forward_rs1),
        .forward_rs2_flag(alu_forward_rs2),
        .forward_rs1_data(alu_forward_data_rs1),
        .forward_rs2_data(alu_forward_data_rs2)
    );

    // EX shadows MEM even for an unready load. Never select the older value.
    // 是否是零？
    assign forward_rs1_flag = ex_rs1 ? !decode_signal_ex.mem_read : (mem_rs1 && mem_result_ready);
    assign forward_rs2_flag = ex_rs2 ? !decode_signal_ex.mem_read : (mem_rs2 && mem_result_ready);

    assign forward_rs1_data = !forward_rs1_flag ? '0 :
                              (ex_rs1 && decode_signal_ex.link) ? inst_addr_ex + 32'd4 :
                              alu_forward_rs1 ? alu_forward_data_rs1 : write_data_wb;
    assign forward_rs2_data = !forward_rs2_flag ? '0 :
                              (ex_rs2 && decode_signal_ex.link) ? inst_addr_ex + 32'd4 :
                              alu_forward_rs2 ? alu_forward_data_rs2 : write_data_wb;

    assign rs1_data_forwarded = forward_rs1_flag ? forward_rs1_data : rs1_data_id;
    assign rs2_data_forwarded = forward_rs2_flag ? forward_rs2_data : rs2_data_id;

    assign write_data_wb = decode_signal_mem.link     ? link_pc_mem + 32'd4 :
                           decode_signal_mem.mem_read ? mem_read_data_o : alu_res_mem;

    // verilog_format: off

    // 这里需要注意的是，每一个变量名的后缀都应该是经过了哪一个阶段。但是wb后
    // 面已经没有阶段了，输入进reg(wb阶段)的信号，按照这个命名方法实际上应该是 _mem
    // assign write_data_wb    = (decode_signal_mem.mem_read == `TRUE) ? mem_read_data_o : alu_res_mem;
    //assign write_data_wb = alu_res_mem;

    assign write_data_wb_v  = write_data_wb;
    assign rd_addr_wb_v     = rd_addr_wb;

    assign pc_output_v      = pc_output;
    assign inst_data_if_v   = inst_data_if;

    assign rs1_addr_id_v    = rs1_addr_id;
    assign rs2_addr_id_v    = rs2_addr_id;
    assign rs1_data_id_v    = rs1_data_id;
    assign rs2_data_id_v    = rs2_data_id;
    assign imm_data_id_v    = imm_data_id;

    assign decode_signal_id_v = decode_signal_id;

    assign rs1_data_ex_v    = rs1_data_ex;
    assign rs2_data_ex_v    = rs2_data_ex;
    assign alu_res_ex_v     = alu_res_ex;
    assign imm_data_ex_v    = imm_data_ex;
    assign forward_rs1_flag_v = forward_rs1_flag;
    assign forward_rs2_flag_v = forward_rs2_flag;
    assign forward_rs1_data_v = forward_rs1_data;
    assign forward_rs2_data_v = forward_rs2_data;


    assign decode_signal_ex_v = decode_signal_ex;

    assign decode_signal_mem_v = decode_signal_mem;

    // verilog_format: on

endmodule
