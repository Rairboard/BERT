module lfsr(
    input wire clk,
    input wire rst,
    output wire bit_out
);

    reg [15:0] state;

    assign bit_out = state[0];

    always @(posedge clk) begin
        if(rst) begin
            state <= 16'hACE1;
        end
        else begin
            state <= {state[0] ^ state[2] ^ state[3] ^ state[5], state[15:1]};
        end
    end


endmodule
