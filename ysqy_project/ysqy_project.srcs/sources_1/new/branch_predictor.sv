`timescale 1ns / 1ps

// A small global-history perceptron predictor.
// This first version trains from the resolved EX result.  It does not yet
// change the PC redirect path, so it is safe to integrate incrementally.
module branch_predictor (
    input  logic               clk,
    input  logic               rst,
    input  logic        [31:0] predict_pc_i,
    output logic               predict_result_o,
    output logic        [ 3:0] predict_history_o,
    output logic signed [10:0] predict_score_o,
    input  logic               update_valid_i,
    input  logic        [31:0] update_pc_i,
    input  logic               update_taken_i,
    input  logic        [ 3:0] update_history_i,
    input  logic signed [10:0] update_score_i
);
    localparam integer TABLE_BITS = 3;
    localparam integer HISTORY_BITS = 4;
    localparam integer TABLE_SIZE = 1 << TABLE_BITS;
    localparam integer WEIGHT_WIDTH = 8;
    localparam logic signed [10:0] THRESHOLD = 11'sd12;

    logic signed [WEIGHT_WIDTH-1:0] weights[0:TABLE_SIZE-1][0:HISTORY_BITS];
    logic [HISTORY_BITS-1:0] global_history;
    logic [TABLE_BITS-1:0] predict_index;
    logic [TABLE_BITS-1:0] update_index;

    function automatic logic signed [7:0] sat_step(input logic signed [7:0] weight,
                                                   input logic increment);
        if (increment) return (weight == 8'sh7f) ? weight : weight + 8'sd1;
        else return (weight == 8'sh80) ? weight : weight - 8'sd1;
    endfunction

    assign predict_index = predict_pc_i[TABLE_BITS+1:2];
    assign update_index = update_pc_i[TABLE_BITS+1:2];
    assign predict_history_o = global_history;
    assign predict_result_o = !predict_score_o[10];

    always_comb begin
        logic signed [10:0] sum, weight;

        sum = 11'($signed(weights[predict_index][0]));

        for (int k = 0; k < HISTORY_BITS; k = k + 1) begin

            weight = 11'($signed(weights[predict_index][k+1]));

            if (global_history[k]) sum = sum + weight;

            else sum = sum - weight;

        end

        predict_score_o = sum;
    end

    always_ff @(posedge clk) begin
        if (rst) begin
            global_history <= '0;
            for (int i = 0; i < TABLE_SIZE; i = i + 1) begin
                for (int j = 0; j <= HISTORY_BITS; j = j + 1) weights[i][j] <= '0;
            end

        end else if (update_valid_i) begin

            if (((!update_score_i[10]) != update_taken_i) ||
                ((update_score_i <= THRESHOLD) && (update_score_i >= -THRESHOLD))) begin

                weights[update_index][0] <= sat_step(weights[update_index][0], update_taken_i);

                for (int j = 0; j < HISTORY_BITS; j = j + 1) begin
                    weights[update_index][j+1] <=
                        sat_step(weights[update_index][j+1], update_taken_i == update_history_i[j]);
                end
            end
            global_history <= {global_history[HISTORY_BITS-2:0], update_taken_i};
        end
    end
endmodule
