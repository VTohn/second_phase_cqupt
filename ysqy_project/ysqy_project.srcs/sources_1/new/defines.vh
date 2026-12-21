// verilog_format: off

// 全局逻辑     的定义
`define RST_ENABLE      1'b1
`define RST_DISABLE     1'b0
`define TRUE            1'b1
`define FALSE           1'b0
`define INST_VALID      1'b1
`define INST_INVALID    1'b0
// opcode       的定义
`define OP_COMMON_R         7'b0110011
`define OP_COMMON_I         7'b0010011
`define OP_SHAMT_R          7'b0110011
`define OP_SHAMT_I          7'b0010011
`define OP_LUI_U            7'b0110111
`define OP_AUIPC_U          7'b0010111
`define OP_LOAD_I           7'b0000011
`define OP_SAVE_S           7'b0100011
`define OP_BRCH_B           7'b1100011
`define OP_JAL_J            7'b1101111
`define OP_JALR_I           7'b1100111
`define OP_FENCE            7'b0000000
`define OP_ECALL            7'b0000000
`define OP_EBREAK           7'b0000000

// aluop        的定义  aluop[3:2]  logic 11/ count 00/ shamt 10/ pass&error 01
//                      aluop[1:0]  count: add 11/ sub 00
//                                  logic: XOR 11/ OR 00/ AND 10
//                                  shamt: logic 1/ count 0, left 1/ right0
`define ALU_OP_COUNT_ADD            4'b0011
`define ALU_OP_COUNT_SUB            4'b0000 // This includes sub&cmp. 
                                            // Decoder should output the signal.
                                            // okay so there is something that i have to claim.
                                            // ADD instruction is always **unsigned**
                                            // while the SUB **insturtion** is signaled,
                                            // but the SUB operation is not always signaled 
                                            // (like unsigned cmp)
`define ALU_OP_LOGIC_OR             4'b1100
`define ALU_OP_LOGIC_XOR            4'b1111
`define ALU_OP_LOGIC_AND            4'b1110
`define ALU_OP_SHAMT_LL             4'b1011
`define ALU_OP_SHAMT_LR             4'b1010
`define ALU_OP_SHAMT_CR             4'b1000
`define ALU_OP_PASS                 4'b0100
`define ALU_OP_ERROR                4'b0111

// LOAD/ SAVE   长度的定义
// 需要注意的是这里所定义的是LEN - 1，
// 在使用的时候是   mem [LS_BYTE : 0]
`define LS_BYTE                     5'd7    // one byte is 8 bits
`define LS_WORD                     5'd15   // one word is 16 bits
`define LS_DUALWORDS                5'd31

// 分支跳转类型的定义，不对应实际的funct3
`define JP_NOP                      3'b000
`define JP_J                        3'b001
`define JP_JR                       3'b010  // BEQ
`define JP_BEQ                      3'b011  // BNE
`define JP_BNE                      3'b100  // BLT, BLTU
`define JP_BLT_BLTU                 3'b101  // BGE, BGEU 
`define JP_BGE_BGEU                 3'b110







// FSM          状态的定义
`define S_IDLE                      1'b0
`define S_PROCESS                   1'b1

// BUS总线      的定义
`define DATA_WIDTH          32
`define DATA_WIDTH_ZERO     32'h00000000

// verilog_format: on
