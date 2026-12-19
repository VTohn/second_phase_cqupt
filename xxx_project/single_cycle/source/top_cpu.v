module top_cpu (input wire clk , input wire rst);
//取址阶段的导线
wire [31:0] pc;
wire [31:0] pc_next;
wire [31:0] pc_out;
wire [31:0] instr;
wire [31:0] pc_plus4;
//译码阶段的导线
wire [4:0] rs1_addr;
wire [4:0] rs2_addr;
wire [4:0] rd_addr;
wire [31:0] imm;
wire [6:0] opcode;
//寄存器堆的导线
wire [31:0] reg_data1;
wire [31:0] reg_data2;
//ALU的导线
wire [31:0] ALU_input;
wire [31:0] ALU_output;
wire [5:0] alu_ctrl;
wire [31:0] alu_result;//这个用来区分auipc信号
//控制模块的导线
wire alu_src;
wire reg_write;
wire mem_to_reg;
wire mem_read;
wire mem_write;
wire branch;
wire jump;
wire jump_reg;
wire [1:0] alu_op;
//存储的导线
wire [31:0] mem_read_data;
//分支的导线
wire branch_taken;
wire [31:0]branch_addr;
//xie回的导线
wire [31:0] write_back_data;
//确认auipc指令的标志
wire is_auipc = (opcode == 7'b0010111) ? 1'b1 : 1'b0;
//auipc旁路
assign alu_result = is_auipc ? (pc + imm) : ALU_output;
assign pc_plus4 = pc + 4;

//例化


//quzhi
//pc模块
pc pc_inst (
    .clk(clk),
    .rst(rst),
    .pc_next(pc_next),
    .pc_out(pc)
);

//instr_memory模块
instr_memory instr_mem_inst (
    .addr(pc),
    .instr(instr)
); 


//译码 
//decoder模块
decoder decoder_inst (
    .instr(instr),
    .rs1(rs1_addr),
    .rs2(rs2_addr),
    .rd(rd_addr),
    .imm(imm),
    .opcode(opcode)
);

//control模块
control control_inst (
    .opcode(opcode),
    .alu_op(alu_op),
    .alu_src(alu_src),
    .reg_write(reg_write),
    .mem_to_reg(mem_to_reg),
    .mem_read(mem_read),
    .mem_write(mem_write),
    .branch(branch),
    .jump(jump),
    .jump_reg(jump_reg)
);

//寄存器模块
regfile regfile_inst (
    .clk(clk),
    .rst(rst),
    .reg_write(reg_write),
    .rs1_addr(rs1_addr),
    .rs2_addr(rs2_addr),
    .rd_addr(rd_addr),
    .rd_data(write_back_data),
    .rs1_data(reg_data1),
    .rs2_data(reg_data2)
);

//alu的第二操作数
mux_register_alu mux_reg_alu_inst (
    .reg_data(reg_data2),
    .imm_data(imm),
    .alu_src(alu_src),
    .ALU_input(ALU_input)
);

//alu控制模块
alu_control alu_control_inst (
    .alu_op(alu_op),
    .funct3(instr[14:12]),
    .funct7(instr[31:25]),
    .alu_ctrl(alu_ctrl)
);

//alu模块
alu alu_inst (
    .alu_ctrl(alu_ctrl),
    .rs1_data(reg_data1),
    .alu_input(ALU_input),
    .alu_output(ALU_output),
    .zero()
);

//分支模块
branch_addr branch_addr_inst (
    .branch(branch),
    .funct3(instr[14:12]),
    .rs1_data(reg_data1),
    .rs2_data(reg_data2),
    .pc(pc),
    .imm(imm),
    .branch_addr(branch_addr),
    .branch_taken(branch_taken)
);

//data memory模块
data_memory data_memory_inst (
    .clk(clk),
    .addr(ALU_output),
    .data_in(reg_data2),
    .mem_read(mem_read),
    .mem_write(mem_write),
    .funct3(instr[14:12]),
    .data_out(mem_read_data)
);

//写回模块
mux_data_memory u_mux_wb (
    .data_from_alu(alu_result),
    .data_from_memory(mem_read_data),
    .pc_plus4(pc_plus4),
    .mem_to_reg(mem_to_reg),
    .jump(jump),
    .data_to_regfile(write_back_data)
);

//
pc_src u_pc_src (
    .pc(pc),
    .imm(imm),
    .alu_output(ALU_output),
    .jump(jump),
    .jump_reg(jump_reg),
    .branch_taken(branch_taken),
    .next_pc(pc_next)
);

endmodule