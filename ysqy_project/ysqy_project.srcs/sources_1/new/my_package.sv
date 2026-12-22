// verilog_format: off
package my_package;
    typedef logic [31:0] dualwords;
    typedef logic signal;
    typedef logic [4:0] mem_lenth;
    typedef logic [4:0] reg_addr;

    typedef struct packed {
        dualwords res_logic;
        dualwords res_shamt;
        dualwords res_count;
    } result_t;

    typedef struct packed {
        signal cmp;         // 输出比较结果，由pc_branch判断是否跳转
        signal zero;        // 输出比较结果，由pc_branch判断是否跳转
        signal pass;        // deocder 会输出ALU_OP_PASS，可以认为死的，但是我并不想删掉它。在顶层连线我会用这个
        signal error;       // 顶层停机信号
    } signal_t;

    typedef struct packed {
        signal alusc_imm;
        signal mem_to_reg;
        signal reg_write;
        signal mem_read;
        signal mem_write;
        signal pc_branch;
        signal sign_flag;
        signal cmp_flag;
        signal rs1sr_pc;
        signal rs1_zero;
        signal link;          // JAL/JALR: write PC+4 back to rd
        signal load_signed;
        signal [2:0] jump_type;
        mem_lenth mem_l;
    } decode_signal_t;

    typedef struct packed {
        signal unaligned_trap;
        signal accessing_trap;
    } data_trap_t;

endpackage
// verilog_format: on
