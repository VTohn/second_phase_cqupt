module top_cpu (
    input wire clk,
    input wire rst,
    output wire [31:0] pc_o,
    output wire [31:0] alu_result_o,
    output wire [31:0] mem_rdata_o,
    output wire [31:0] wb_data_o,
    output wire [4:0]  wb_rd_o,
    output wire        wb_we_o
);
// IF
wire [31:0] pc;
wire [31:0] pc_plus4;
wire [31:0] pc_next;
wire pc_write;
wire [31:0] if_instr;
// IF/ID
wire if_id_valid;
wire [31:0] if_id_instr;
wire [31:0] if_id_pc;
wire if_id_flush;
wire if_id_hold;
wire [4:0] if_id_rs1;
wire [4:0] if_id_rs2;
// ID
wire [6:0] id_opcode;
wire [4:0] id_rs1;
wire [4:0] id_rs2;
wire [4:0] id_rd;
wire [31:0] id_imm;
wire id_branch;
wire id_mem_read;
wire id_mem_to_reg;
wire id_mem_write;
wire id_jump;
wire id_jump_reg;
wire id_alu_src;
wire id_reg_write;
wire [1:0] id_alu_op;
wire [31:0] rf_rs1_data;
wire [31:0] rf_rs2_data;
wire id_rs1_from_wb;
wire id_rs2_from_wb;
wire [31:0] id_rs1_value;
wire [31:0] id_rs2_value;
wire id_use_ex_a, id_use_ex_b;
wire id_use_mem_a, id_use_mem_b;
wire id_take, id_take_eff, id_branch_taken;
wire [31:0] id_branch_target;
wire [31:0] id_jalr_sum;
wire [31:0] id_next_pc;
wire [31:0] ex_wb_value;
wire [31:0] mem_stage_value;
wire [31:0] exmem_fwd;

// ID/EX
wire id_ex_valid;
wire id_ex_flush;
wire [31:0] id_ex_pc;
wire [31:0] id_ex_pc_plus4;
wire [31:0] id_ex_rs1_data;
wire [31:0] id_ex_rs2_data;
wire [31:0] id_ex_imm;
wire [4:0] id_ex_rs1_addr;
wire [4:0] id_ex_rs2_addr;
wire [4:0] id_ex_rd_addr;
wire [2:0] id_ex_funct3;
wire [6:0] id_ex_funct7;
wire [6:0] id_ex_opcode;
wire id_ex_branch;
wire id_ex_mem_read;
wire id_ex_mem_write;
wire id_ex_mem_to_reg;
wire id_ex_alu_src;
wire id_ex_reg_write;
wire id_ex_jump;
wire id_ex_jump_reg;
wire [1:0] id_ex_alu_op;
// EX
wire [5:0] ex_alu_ctrl;
wire [31:0] ex_alu_input;
wire [31:0] ex_alu_raw;
wire [31:0] ex_alu_result;
wire ex_zero;
wire ex_is_auipc;
wire [31:0] ex_rs1;
wire [31:0] ex_rs2;
wire ex_use_exmem_a;
wire ex_use_memwb_a;
wire ex_use_exmem_b;
wire ex_use_memwb_b;
// EX / MEM
wire ex_mem_valid;
wire [31:0] ex_mem_alu_result;
wire [31:0] ex_mem_rs2_data;
wire [31:0] ex_mem_pc_plus4;
wire [4:0] ex_mem_rd;
wire [2:0] ex_mem_funct3;
wire ex_mem_mem_read;
wire ex_mem_mem_write;
wire ex_mem_mem_to_reg;
wire ex_mem_jump;
wire ex_mem_reg_write;
// MEM
wire [31:0] mem_read_data;
wire [31:0] mem_wb_data_in;
// MEM / WB
wire mem_wb_valid;
wire [31:0] mem_wb_wb_data;
wire [4:0] mem_wb_rd_addr;
wire mem_wb_reg_write;
// 冒险判断
wire load_use;
//=============== IF 取指 ======================
assign pc_plus4 = pc + 32'd4;
pc pc_inst (
    .clk(clk),
    .rst(rst),
    .pc_write(pc_write),
    .pc_next(pc_next),
    .pc_out(pc)
);
instr_memory instr_memory_inst (
    .addr(pc),
    .instr(if_instr)
);
if_id_reg if_id_reg_inst (
    .instr_in(if_instr),
    .pc_in(pc),
    .clk(clk),
    .rst(rst),
    .flush(if_id_flush),
    .hold(if_id_hold),
    .valid(if_id_valid),
    .instr_out(if_id_instr),
    .pc_out(if_id_pc)
);
//============== ID 译码 ===================
assign if_id_rs1 = if_id_instr[19:15];
assign if_id_rs2 = if_id_instr[24:20];
decoder decoder_inst (
    .instr(if_id_instr),
    .opcode(id_opcode),
    .rs1(id_rs1),
    .rs2(id_rs2),
    .rd(id_rd),
    .imm(id_imm)
);
control control_inst(
    .opcode(id_opcode),
    .branch(id_branch),
    .mem_read(id_mem_read),
    .mem_to_reg(id_mem_to_reg),
    .alu_op(id_alu_op),
    .mem_write(id_mem_write),
    .alu_src(id_alu_src),
    .reg_write(id_reg_write),
    .jump(id_jump),
    .jump_reg(id_jump_reg)
);
// WB 到 ID 的桶周期旁路
assign id_rs1_from_wb = if_id_valid && mem_wb_valid && mem_wb_reg_write &&                     // WB 正在写回的值这一拍还没进 reg_file，ID 却已经要读它，就直接取 mem_wb_wb_data
                        (mem_wb_rd_addr != 5'd0) && (mem_wb_rd_addr == id_rs1);                // 条件：ID 有效、WB 有效且会写回、不是 x0、目的寄存器 == ID 的 rs1
assign id_rs2_from_wb = if_id_valid && mem_wb_valid && mem_wb_reg_write &&
                        (mem_wb_rd_addr != 5'd0) && (mem_wb_rd_addr == id_rs2);
//ID 前递：分支 / JALR 在 ID 判定，要先拿到最新操作数 ----
assign id_use_ex_a = id_ex_valid && id_ex_reg_write && !id_ex_mem_read &&
                     (id_ex_rd_addr != 5'd0) && (id_ex_rd_addr == id_rs1);
assign id_use_ex_b = id_ex_valid && id_ex_reg_write && !id_ex_mem_read &&
                     (id_ex_rd_addr != 5'd0) && (id_ex_rd_addr == id_rs2);
assign id_use_mem_a = ex_mem_valid && ex_mem_reg_write &&
                      (ex_mem_rd != 5'd0) && (ex_mem_rd == id_rs1);
assign id_use_mem_b = ex_mem_valid && ex_mem_reg_write &&
                      (ex_mem_rd != 5'd0) && (ex_mem_rd == id_rs2);
assign id_rs1_value = id_use_ex_a ? ex_wb_value :
                      id_use_mem_a ? mem_stage_value :
                      id_rs1_from_wb ? mem_wb_wb_data : rf_rs1_data;
assign id_rs2_value = id_use_ex_b ? ex_wb_value :
                      id_use_mem_b ? mem_stage_value :
                      id_rs2_from_wb ? mem_wb_wb_data : rf_rs2_data;
regfile regfile_inst(
    .clk(clk),
    .rst(rst),
    .reg_write(mem_wb_valid && mem_wb_reg_write),//
    .rs1_addr(id_rs1),
    .rs2_addr(id_rs2),
    .rd_addr(mem_wb_rd_addr),
    .rd_data(mem_wb_wb_data),
    .rs1_data(rf_rs1_data),
    .rs2_data(rf_rs2_data)
);
id_ex_reg id_ex_reg_inst (
    .clk(clk),
    .rst(rst),
    .flush(id_ex_flush),
    .hold(1'b0), 
    .valid_in(if_id_valid),
    .pc_in(if_id_pc),
    .pc_plus4_in(if_id_pc + 32'd4),
    .rs1_data_in(id_rs1_value),
    .rs2_data_in(id_rs2_value),
    .imm_in(id_imm),
    .rs1_addr_in(id_rs1),
    .rs2_addr_in(id_rs2),
    .rd_addr_in(id_rd),
    .funct3_in(if_id_instr[14:12]),
    .funct7_in(if_id_instr[31:25]),
    .opcode_in(id_opcode),
    .branch_in(id_branch),
    .mem_read_in(id_mem_read),
    .mem_write_in(id_mem_write),
    .mem_to_reg_in(id_mem_to_reg),
    .alu_src_in(id_alu_src),
    .reg_write_in(id_reg_write),
    .jump_in(id_jump),
    .jump_reg_in(id_jump_reg),
    .alu_op_in(id_alu_op),
    .valid_out(id_ex_valid),
    .pc_out(id_ex_pc),
    .pc_plus4_out(id_ex_pc_plus4),
    .rs1_data_out(id_ex_rs1_data),
    .rs2_data_out(id_ex_rs2_data),
    .imm_out(id_ex_imm),
    .rs1_addr_out(id_ex_rs1_addr),
    .rs2_addr_out(id_ex_rs2_addr),
    .rd_addr_out(id_ex_rd_addr),
    .funct3_out(id_ex_funct3),
    .funct7_out(id_ex_funct7),
    .opcode_out(id_ex_opcode),
    .branch_out(id_ex_branch),
    .mem_read_out(id_ex_mem_read),
    .mem_write_out(id_ex_mem_write),
    .mem_to_reg_out(id_ex_mem_to_reg),
    .alu_src_out(id_ex_alu_src),
    .reg_write_out(id_ex_reg_write),
    .jump_out(id_ex_jump),
    .jump_reg_out(id_ex_jump_reg),
    .alu_op_out(id_ex_alu_op)
);
// EX 分支判定和前递
assign ex_use_exmem_a = ex_mem_valid && ex_mem_reg_write && !ex_mem_mem_read &&         //ex_mem_valid:EX/MEM 里是有效指令，不是气泡
                        (ex_mem_rd != 5'd0) && (ex_mem_rd == id_ex_rs1_addr);           //ex_mem_reg_write : 它会写回寄存器，那么就有结果可前递
assign ex_use_exmem_b = ex_mem_valid && ex_mem_reg_write && !ex_mem_mem_read &&         //!ex_mem_mem_read : 不是 load那么ex_mem_alu_result 是结果而不是地址
                        (ex_mem_rd != 5'd0) && (ex_mem_rd == id_ex_rs2_addr);           //ex_mem_rd != 5'd0 : x0 恒为 0，不参与前递
                                                                                        //ex_mem_rd == id_ex_rs1_addr : 上一条的目的寄存器 == 当前 EX 指令的 rs1
assign ex_use_memwb_a = mem_wb_valid && mem_wb_reg_write &&                             //mem_wb_valid : MEM/WB 里是有效指令，不是气泡
                        (mem_wb_rd_addr != 5'd0) && (mem_wb_rd_addr == id_ex_rs1_addr); //mem_wb_reg_write : 它会写回寄存器，那么就有数据可前递
assign ex_use_memwb_b = mem_wb_valid && mem_wb_reg_write &&                             //mem_wb_rd_addr != 0 : x0 恒为 0，不参与前递
                        (mem_wb_rd_addr != 5'd0) && (mem_wb_rd_addr == id_ex_rs2_addr); //mem_wb_rd_addr == id_ex_rs1_addr : 写回的目的寄存器 == 当前 EX 指令的 rs1
                                                                                        //这里不用再判断 mem_read 因为能进到 wb_data 的已经是最终写回值
                                                                                        //（load先读出的内存数据；jump 算 pc+4；普通指令 传递到 ALU 结果）

assign exmem_fwd = ex_mem_jump ? ex_mem_pc_plus4 : ex_mem_alu_result;
assign ex_rs1 = ex_use_exmem_a ? exmem_fwd:                            //EX 级 rs1 操作数选择  前递优先级：EX/MEM > MEM/WB > ID 寄存器堆读出的值
                ex_use_memwb_a ? mem_wb_wb_data : id_ex_rs1_data;              //ex_use_exmem_a : EX/MEM 里有能前递的结果  取 ex_mem_alu_result（最新）
assign ex_rs2 = ex_use_exmem_b ? exmem_fwd:                            //ex_use_memwb_a : MEM/WB 里有写回值  取 mem_wb_wb_data
                ex_use_memwb_b ? mem_wb_wb_data : id_ex_rs2_data;              //都不命中的话就用 ID 阶段读出来、随流水线带过来的 id_ex_rs1_data
alu_control alu_control_inst (
    .alu_op(id_ex_alu_op),
    .funct3(id_ex_funct3),
    .funct7(id_ex_funct7),
    .alu_ctrl(ex_alu_ctrl)
);
mux_register_alu mux_register_alu_inst (
    .reg_data(ex_rs2),
    .imm_data(id_ex_imm),
    .alu_src(id_ex_alu_src),
    .ALU_input(ex_alu_input)
);
alu alu_inst (
    .alu_ctrl(ex_alu_ctrl),
    .rs1_data(ex_rs1),
    .alu_input(ex_alu_input),
    .alu_output(ex_alu_raw),
    .zero(ex_zero)
);
// AUIPC 旁路：rd = pc + (imm[31:12] << 12)
assign ex_is_auipc = (id_ex_opcode == 7'b0010111);                                                          //ex_is_auipc : 判断 EX 里这条是不是 AUIPC（opcode = 0010111）
assign ex_alu_result = ex_is_auipc ? (id_ex_pc + id_ex_imm) : ex_alu_raw;                                   //id_ex_pc : 这条指令自己的 PC（随流水线从 IF/ID → ID/EX 带过来的，不是当前取指 PC）
                                                                                                            //id_ex_imm : decoder 对 U 型已拼成 {instr[31:12], 12'b0}，不要再左移 12
//   ALU 没有 pc 输入，按 control 走会算成 0 + imm（和 LUI 一样，pc 丢了），                                    
//   所以这里单独算一次 id_ex_pc + id_ex_imm，把 ALU 的结果 ex_alu_raw 换掉；
//   其余指令照常用 ex_alu_raw。
// 最终写回值 / 前递值：JAL/JALR 的链接地址是 pc+4，load 的数据在 MEM 级才拿到
assign ex_wb_value = id_ex_jump ? id_ex_pc_plus4 : ex_alu_result;
assign mem_stage_value = ex_mem_mem_read ? mem_read_data :
                         ex_mem_jump ? ex_mem_pc_plus4 : ex_mem_alu_result;
branch_addr branch_addr_inst (
    .branch(id_branch),
    .funct3(if_id_instr[14:12]),
    .rs1_data(id_rs1_value),
    .rs2_data(id_rs2_value),
    .pc(if_id_pc),
    .imm(id_imm),
    .branch_addr(id_branch_target),
    .branch_taken(id_branch_taken)
);
assign id_jalr_sum = id_rs1_value + id_imm;
pc_src pc_src_inst (
    .pc(if_id_pc),
    .imm(id_imm),
    .alu_output(id_jalr_sum),
    .jump(id_jump),
    .jump_reg(id_jump_reg),
    .branch_taken(id_branch_taken),
    .next_pc(id_next_pc)
);
assign id_take     = if_id_valid && (id_jump || id_branch_taken);
assign id_take_eff = id_take && !load_use;
// 控制冒险：load-use 停一拍 + 分支/跳转在 EX 解决并清空错误指令
assign load_use = id_ex_valid && id_ex_mem_read && (id_ex_rd_addr != 5'd0) && if_id_valid
                  && ((id_ex_rd_addr == id_rs1) || (id_ex_rd_addr == id_rs2));
// load-use 时：pc_write=0 冻结 PC，IF/ID 保持，ID/EX 清成气泡
// 分支成立时：if_id 和 id_ex 清空，PC 写跳转目标
assign pc_write   = ~load_use;
assign pc_next    = id_take_eff ? id_next_pc : pc_plus4;
assign if_id_flush = id_take_eff;
assign if_id_hold  = load_use;
assign id_ex_flush = load_use;
// EX / MEM 流水线寄存器
ex_mem_reg ex_mem_inst (
    .clk(clk),
    .rst(rst),
    .flush(1'b0),
    .hold(1'b0),
    .valid_in(id_ex_valid),
    .alu_result_in(ex_alu_result),
    .rs2_data_in(ex_rs2),
    .pc_plus4_in(id_ex_pc_plus4),
    .rd_in(id_ex_rd_addr),
    .funct3_in(id_ex_funct3),
    .mem_read_in(id_ex_mem_read),
    .mem_write_in(id_ex_mem_write),
    .mem_to_reg_in(id_ex_mem_to_reg),
    .jump_in(id_ex_jump),
    .reg_write_in(id_ex_reg_write),
    .valid_out(ex_mem_valid),
    .alu_result_out(ex_mem_alu_result),
    .rs2_data_out(ex_mem_rs2_data),
    .pc_plus4_out(ex_mem_pc_plus4),
    .rd_out(ex_mem_rd),
    .funct3_out(ex_mem_funct3),
    .mem_read_out(ex_mem_mem_read),
    .mem_write_out(ex_mem_mem_write),
    .mem_to_reg_out(ex_mem_mem_to_reg),
    .jump_out(ex_mem_jump),
    .reg_write_out(ex_mem_reg_write)
);
// MEM  数据存储器 + 写回数据选择
data_memory data_mem_inst (
    .clk(clk),
    .addr(ex_mem_alu_result),
    .data_in(ex_mem_rs2_data),
    .mem_read(ex_mem_mem_read),
    .mem_write(ex_mem_mem_write && ex_mem_valid),  // 只有有效指令才写，气泡不写
    .funct3(ex_mem_funct3),
    .data_out(mem_read_data)
);
mux_data_memory mux_data_memory_inst (
    .data_from_alu(ex_mem_alu_result),
    .data_from_memory(mem_read_data),
    .pc_plus4(ex_mem_pc_plus4),
    .mem_to_reg(ex_mem_mem_to_reg),
    .jump(ex_mem_jump),
    .data_to_regfile(mem_wb_data_in)
);
// MEM/WB 流水线寄存器
mem_wb_reg mem_wb_reg_inst (
    .clk(clk),
    .rst(rst),
    .flush(1'b0),
    .hold(1'b0),
    .valid_in(ex_mem_valid),
    .wb_data_in(mem_wb_data_in),
    .rd_addr_in(ex_mem_rd),
    .reg_write_in(ex_mem_reg_write),
    .valid_out(mem_wb_valid),
    .wb_data_out(mem_wb_wb_data),
    .rd_addr_out(mem_wb_rd_addr),
    .reg_write_out(mem_wb_reg_write)
);

assign pc_o        = pc;
assign alu_result_o = ex_alu_result;
assign mem_rdata_o  = mem_read_data;
assign wb_data_o    = mem_wb_wb_data;
assign wb_rd_o      = mem_wb_rd_addr;
assign wb_we_o      = mem_wb_valid && mem_wb_reg_write;
endmodule
