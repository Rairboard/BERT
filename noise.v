module noise(
    input wire clk,
    input wire rst,
    output reg signed [8:0] noise_out,
    output reg valid
);

    wire bit_in;

    lfsr LFSR(
        .clk(clk),
        .rst(rst),
        .bit_out(bit_in)
    );

    reg[3:0] sample;
    reg[8:0] sum;
    reg[1:0] bit_count;
    reg[3:0] sample_count;

    always @(posedge clk) begin
        if(rst) begin
            sum <= 0;
            valid <= 0;
            bit_count <= 0;
            sample_count <= 0;
        end
        else begin
            valid <= 0;
            sample <= {sample[2:0], bit_in};
            bit_count <= bit_count + 1;
            if(bit_count == 3) begin
                sum <= sum + {sample[2:0], bit_in};
                sample_count <= sample_count + 1;
                if(sample_count == 11) begin
                    noise_out <= sum  + {sample[2:0], bit_in} - 90;
                    valid <= 1;
                    sum <= 0;
                    sample_count <= 0;
                end
            end
        end
    end

endmodule