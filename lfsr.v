module lfsr #(
    parameter seed = 32'hACE1ACE1
)

(
    input wire clk,
    input wire rst,
    output wire bit_out
);

    reg [31:0] state;

    assign bit_out = state[0];

    always @(posedge clk) begin
        if(rst) begin
            state <= seed;
        end
        else begin
            state <= {state[0] ^ state[10] ^ state[30] ^ state[31], state[31:1]};
        end
    end


endmodule
