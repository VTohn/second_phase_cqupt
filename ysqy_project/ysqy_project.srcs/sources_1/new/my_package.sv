package my_package;
    typedef logic [31:0] dualwords;
    typedef logic signal;
    typedef logic [1:0] mem_lenth;

    typedef struct packed {
        dualwords res_logic;
        dualwords res_shamt;
        dualwords res_count;
    } result_t;

    typedef struct packed {
        signal cmp;
        signal zero;
        signal pass;
        signal error;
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
        mem_lenth mem_l;
    } decode_signal_t;

    typedef struct packed {
        signal unaligned_trap;
        signal accessing_trap;
    } data_trap_t;

endpackage
