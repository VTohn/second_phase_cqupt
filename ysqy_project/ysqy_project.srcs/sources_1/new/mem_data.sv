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
// =================================================================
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
    output dualwords   rdata,
    output signal      stall,
    output data_trap_t traps         // shouldn't be assigned in always bock.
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
    assign traps.unaligned_trap = unaligned;

    assign traps.accessing_trap = (addr_i > DEPTH) ? `TRUE : `FALSE;

    //=============================================
    // states machine comb表示的是状态在那一刻的转移
    //=============================================
    dualwords next_state;
    dualwords current_state;

    always_comb begin   // state transient logic
        next_state = current_state;

        case (current_state)
            `S_IDLE: begin      // 检测到有ls指令，立刻stall
                
            end

            `S_PROCESS: begin   // 这个状态即是没有stall了，正常启动流水线
            end
            default : 
        endcase
    end

    always @(posedge clk) begin

        stall <= (sl_done == `TRUE) ? `FALSE : `TRUE; 

        if (rst == `RST_ENABLE) current_state <= `S_IDLE;
        else                    current_state <= next_state;

        if (mem_read_i == `TRUE) begin
            rdata <= mem[addr_i];
            stall <= `TRUE;
        end else begin

        end if (mem_write_i == `TRUE) begin
            mem[addr_i] <= wdata;
            stall <= `TRUE;
        end else begin
        end 

    end

endmodule
