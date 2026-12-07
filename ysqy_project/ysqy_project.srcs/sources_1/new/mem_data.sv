`timescale 1ns / 1ps
`include "./defines.vh"
import my_package::*;
//=================================================================
// 模块说明：
// load/save都依靠的是状态机逻辑：
// 组合逻辑即状态转移，将需要访问的地址输入通过组合逻辑传递给时序逻辑。
// 时序逻辑在下一个触发沿读入数据，并去BRAM进行对应的操作。
// 这里需要注意的是，输出结果有三种情况：
//      1. 如果mem_read有效，那么输出值即为加载的值
//      2. 如果mem_write有效，那么输出值为`DATA_WIDTH_ZERO。并且regfine的写入
//         会无效，即不会被写入。
//      3. 如果没有load/save操作，那么输出值就是输入值addr_i
// TODO: 关于存储/加载的字长，还没有实现。
//==================================================================
module mem_data #(
    parameter DEPTH = 32'd256
) (
    input  dualwords   addr_i,
    input  dualwords   wdata,
    input  signal      mem_read_i,
    input  signal      mem_write_i,
    input  signal      sl_done,
    input  mem_lenth   mem_lenth_i,
    input              clk,
    input              rst,
    output dualwords   data_o,
    output signal      stall_o,
    output data_trap_t traps_o       // shouldn't be assigned in always bock.
);

    dualwords mem[256];
    initial $readmemh("./data.mem", mem);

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

    always @(posedge clk) begin

        current_state <= next_state;

        if (rst == `RST_ENABLE) current_state <= `S_IDLE;
        else current_state <= next_state;

        if (mem_read_i == `TRUE) begin
            rdata <= mem[addr_i];
        end else begin

        end
        if (mem_write_i == `TRUE) begin
            mem[addr_i] <= wdata;
            rdata <= `DATA_WIDTH_ZERO;
        end else begin
        end

    end

    //=====================================================
    //output 
    //======================================================
    assign data_o = (mem_read_i || mem_write_i) ? rdata : addr_i;

endmodule
