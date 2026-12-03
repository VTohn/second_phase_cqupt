module ALU_control (input [6:0] opcode, input [2:0] funct3, input [6:0] funct7 , output reg [2:0] ALU_op]);

always @(*) begin//产生ALU操作码
    case (opcode)
        7'b1100011: ALU_op = 2'b01; //B型指令(beq,bne,blt,bge,bltu,bgeu)
        7'b0010011: ALU_op = 2'b11; //I型指令(addi,slti,sltiu,xori,ori,andi,slli,srli,srai)
        7'b0000011,
        7'b0100011: ALU_op = 2'b00; //load/store指令
        7'b0110011: ALU_op = 2'b10; //R型指令(add,sub,sll,slt,sltu,xor,srl,sra,or,and)
        endcase
    end

always @(*)begin
    case (ALU_op)
        2'b00: case (funct3)
            3'b000: alu_control = LB;
            3'b001: alu_control = LH;
            3'b010: alu_control = LW;
            3'b100: alu_control = LBU;
            3'b101: alu_control = LHU;
        