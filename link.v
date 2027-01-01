module link #(
    parameter signed [8:0] A = 9'sd32
)
(
    input wire clk,
    input wire rst,
    output reg [31:0] total_bits,
    output reg [31:0] error_count
);
    // internal signals to go in data_lfsr
    wire data_bit;

    // internal signals to go in noise generator
    wire valid;
    wire signed [8:0] noise_out;
    
    lfsr #(
        .seed(32'h1ABC1ABC)
    )
    data_lfsr (
        .clk(clk),
        .rst(rst),
        .bit_out(data_bit)
    );

    noise noise_gen (
        .clk(clk),
        .rst(rst),
        .valid(valid),
        .noise_out(noise_out)
    );

    wire signed [8:0] level;
    wire signed [8:0] received;
    wire decided;

    assign level = data_bit ? A : -A;
    assign received = level + noise_out;
    assign decided = received > 0;

    always @(posedge clk) begin
        if(rst) begin
            total_bits <= 0;
            error_count <= 0;
        end
        else begin
            if(valid) begin
                total_bits <= total_bits + 1;
                if(decided != data_bit)
                    error_count <= error_count + 1;
            end
        end
    end

endmodule