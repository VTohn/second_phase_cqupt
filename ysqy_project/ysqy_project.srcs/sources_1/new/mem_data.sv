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
// load/save都依靠的是状态机逻辑：
// 组合逻辑即状态转移，将需要访问的地址输入通过组合逻辑传递给时序逻辑。
// 时序逻辑在下一个触发沿读入数据，并去BRAM进行对应的操作。
// 这里需要注意的是，输出结果有三种情况：
//      1. 如果mem_read有效，那么输出值即为加载的值
//      2. 如果mem_write有效，那么输出值为`DATA_WIDTH_ZERO。并且regfine的写入
//         会无效，即不会被写入。
//      3. 如果没有load/save操作，那么输出值就是输入值addr_i
// TODO: 关于存储/加载的字长，还没有实现。
//       已实现，但是字长有问题>
//==================================================================
module mem_data #(
    parameter dualwords DEPTH = 32'd256
) (
    input dualwords     addr_i,     // addr_i是输入。如果有读写信号就是地址，如果没有就是一般通过数据
    input dualwords     wdata,      // write_data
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
    initial mem = '{default: '0};

    //===========================================
    //trap assignment
    //===========================================
    wire unaligned;
    align_checker align_checker (
        .rs       (addr_i),
        .unaligned(unaligned)
    );
    assign traps_o.unaligned_trap = unaligned;

    assign traps_o.accessing_trap = (addr_i > DEPTH) ? `TRUE : `FALSE;

    //=============================================
    // states machine comb表示的是状态在那一刻的转移
    //=============================================
    dualwords next_state;
    dualwords current_state;
    dualwords rdata;

    always_comb begin  // state transient logic
        next_state = current_state;
        stall_o = `FALSE;

        case (current_state)
            `S_IDLE: begin  // not in any operation, when there's operation, transient
                if (mem_read_i || mem_write_i) begin
                    next_state = `S_PROCESS;
                    stall_o = `TRUE;
                end
            end

            `S_PROCESS: begin  // waiting the sl_done, once its done, transient
                if (sl_done == `TRUE) begin
                    stall_o = `FALSE;
                    next_state = `S_IDLE;
                end
            end

            default: stall_o = `FALSE;
        endcase
    end

    always @(posedge clk) begin  // 读写应该读addr_i对其后[x:2]

        current_state <= next_state;

        if (rst == `RST_ENABLE) current_state <= `S_IDLE;
        else current_state <= next_state;

        if (mem_read_i == `TRUE) begin

            case (mem_lenth_i)  // 这里的语法：选择枝为长度。三目运算符选择是否有符号。

                `LS_BYTE:
                rdata <= ( load_signed == `TRUE ) ?
                    { { 24{ mem[ addr_i[31:2] ][7] } } , mem[ addr_i[31:2] ][ 7 : 0 ] } :
                    { 24'h0000 , mem[addr_i][7 : 0] } ;

                `LS_WORD:
                rdata <= ( load_signed == `TRUE ) ?
                    { { 16{ mem[ addr_i[31:2] ][7] } } , mem[ addr_i[31:2] ][ 15 : 0 ] } :
                    { 16'h0000 , mem[addr_i][15 : 0] } ;

                `LS_DUALWORDS: rdata <= mem[addr_i[31:2]];
                default: rdata = `DATA_WIDTH_ZERO;
            endcase

        end

        if (mem_write_i == `TRUE) begin

            case (mem_lenth_i)

                `LS_BYTE: mem[addr_i[31:2]][`LS_BYTE : 0] = wdata[`LS_BYTE : 0];

                `LS_WORD: mem[addr_i[31:2]][`LS_WORD : 0] = wdata[`LS_WORD : 0];

                `LS_DUALWORDS: mem[addr_i[31:2]][`LS_DUALWORDS : 0] = wdata[`LS_DUALWORDS : 0];
                default: mem[addr_i[31:2]] = `DATA_WIDTH_ZERO;
            endcase

            rdata <= `DATA_WIDTH_ZERO;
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
