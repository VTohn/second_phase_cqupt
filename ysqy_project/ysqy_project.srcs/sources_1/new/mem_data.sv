`timescale 1ns / 1ps
`include "./defines.vh"
import my_package::*;
// verilog_format: off
//=================================================================
// 模块说明：
// 内存地址的输入输出都是按字节BYTE编排。addr + 4意味着加了32bits
//
// 上层模块应根据是否有访存指令选择输入
//
// 指令说明：
// 32I的访存指令有rs1、rs2和imm。但是alu对rs1和imm进行乘法运算来得到访存地址
// rs2 从regfile中读取出来通过数据通路直接送到mem_data中当作存储数据
//
// load/save都依靠的是状态机逻辑：
// 组合逻辑即状态转移，将需要访问的地址输入通过组合逻辑传递给时序逻辑。
// 时序逻辑在下一个触发沿读入数据，并去BRAM进行对应的操作。
// 这里需要注意的是，输出结果有三种情况：
//      1. 如果mem_read有效，那么输出值即为加载的值
//      2. 如果mem_write有效，那么输出值为`DATA_WIDTH_ZERO。并且regfine的写入
//         会无效，即不会被写入。
//      3. 如果没有load/save操作，那么输出值就是输入值addr_i
// 这个模块实际上在设计的时候就有问题，我在最开始不知道内存地址是按照字节来排
// 序的，导致设计的复杂度极具上升……实际上如果mem是字节大小的话只需要加入简单的
// 陷入就行 
//
//==================================================================
module mem_data #(
    parameter dualwords DEPTH = 32'd256
) (
    input dualwords     addr_i,     // addr_i是输入。如果有读写信号就是地址，如果没有就是一般通过数据
    input dualwords     wdata,      // write_data是rs2
    input signal        mem_read_i,
    input signal        mem_write_i,
    input signal        sl_done,    // save/ load 结束的标志，从外部传来
    input mem_lenth     mem_lenth_i,
    input signal        load_signed,
    input clk,
    input rst,
    output dualwords    data_o,
    output signal       stall_o,
    output data_trap_t  traps_o     // shouldn't be assigned in always bock.
);
// verilog_format: on

    dualwords mem[DEPTH];
    localparam int RAM_INDEX_WIDTH = (DEPTH > 1) ? $clog2(DEPTH) : 1;
    // 这是GPT生成的防御性代码……简单来说就是内存深度，但是加入判断DEPTH有没有大于零
    initial mem = '{default: '0};

    dualwords next_state;
    dualwords current_state;
    dualwords rdata;  // read_data
    logic [31:0] word_index;  // 这里是32位的索引，对应需要读的mem[i]
    logic [RAM_INDEX_WIDTH-1:0] ram_index;
    logic access_active;  // 此指令是访存指令时有效
    logic access_misaligned;  // 未对齐访存
    logic access_out_of_range;  // 越界访存
    logic crosses_word;  // 跨字访存
    logic [31:0] shifted_word;
    logic [31:0] write_mask;  // 非32位写入时的保护掩码
    logic [31:0] shifted_wdata;

    assign word_index = addr_i[31:2];
    // Range checking gates the transaction, not the RAM's address input.
    assign ram_index = word_index[RAM_INDEX_WIDTH-1:0];
    assign access_active = (mem_read_i || mem_write_i);

    align_checker u_align_checker (
        .addr_low_i (addr_i[1:0]),
        .mem_lenth_i(mem_lenth_i),
        .unaligned_o(access_misaligned)
    );

    // Only a halfword at byte 3 or a word at a nonzero byte offset can cross
    // a word boundary. Keep the range trap even when alignment also fails.
    assign crosses_word = ((mem_lenth_i == `LS_WORD) && (addr_i[1:0] == 2'b11)) ||
                          ((mem_lenth_i == `LS_DUALWORDS) && (addr_i[1:0] != 2'b00));
    assign access_out_of_range = (word_index >= DEPTH) ||
                                 ((word_index == DEPTH - 32'd1) && crosses_word);

    assign traps_o.unaligned_trap = access_active && access_misaligned;
    assign traps_o.accessing_trap = access_active && access_out_of_range;

    always_comb begin
        shifted_word  = mem[ram_index] >> (addr_i[1:0] * 8);
        shifted_wdata = wdata << (addr_i[1:0] * 8);  // 见对应的访存逻辑
        write_mask    = 32'b0;

        case (mem_lenth_i)
            `LS_BYTE:      write_mask = 32'h0000_00ff << (addr_i[1:0] * 8);  // 需要的移位
            `LS_WORD:      write_mask = 32'h0000_ffff << (addr_i[1:0] * 8);
            `LS_DUALWORDS: write_mask = 32'hffff_ffff;
            default:       write_mask = 32'b0;
        endcase

    end

    always_comb begin
        next_state = current_state;
        stall_o = `FALSE;
        case (current_state)
            `S_IDLE: begin
                if (access_active) begin
                    next_state = `S_PROCESS;
                    stall_o = `TRUE;
                end
            end
            `S_PROCESS: begin
                stall_o = `TRUE;
                if (sl_done == `TRUE) begin
                    stall_o = `FALSE;
                    next_state = `S_IDLE;
                end
            end
            default: begin
                next_state = `S_IDLE;
                stall_o = `FALSE;
            end
        endcase
    end

    always @(posedge clk) begin
        if (rst == `RST_ENABLE) begin
            current_state <= `S_IDLE;
            rdata <= `DATA_WIDTH_ZERO;
        end else begin
            current_state <= next_state;

            // The caller holds the request through completion; accept it only in IDLE.
            if (current_state == `S_IDLE && access_active && !access_misaligned && !access_out_of_range) begin
                if (mem_read_i) begin  // 访问
                    case (mem_lenth_i)
                        `LS_BYTE: begin
                            rdata <= load_signed ? {{24{shifted_word[7]}}, shifted_word[7:0]} :
                                                    {24'b0, shifted_word[7:0]};
                        end
                        `LS_WORD: begin
                            rdata <= load_signed ? {{16{shifted_word[15]}}, shifted_word[15:0]} :
                                                    {16'b0, shifted_word[15:0]};
                        end
                        `LS_DUALWORDS: rdata <= mem[ram_index];
                        default: rdata <= `DATA_WIDTH_ZERO;
                    endcase

                end else if (mem_write_i) begin  // 存储,逻辑是要写的部分清零，shifted_wdata写要写的位置
                    mem[ram_index] <= (mem[ram_index] & ~write_mask) | (shifted_wdata & write_mask);
                    rdata <= `DATA_WIDTH_ZERO;
                end

            end else if (current_state == `S_IDLE && access_active) begin
                rdata <= `DATA_WIDTH_ZERO;
            end
        end
    end

    //======================================================
    //
    // output  
    // 如果有读信号，那么输出read_data；
    // 如果有写信号，那么输出`DATA_WIDTH_ZERO
    // 如果不进行访存操作，那么由上层mux选择输入（mem_to_reg）
    //
    //======================================================
    assign data_o = rdata;

endmodule
