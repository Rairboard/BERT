module link_tb;
    reg clk;
    reg rst;

    wire [31:0] total_bits;
    wire [31:0] error_count;

    integer i = 0;
    integer N  = 100_000;

    link #(.A(9'sd45)) 
    uut (
        .clk(clk),
        .rst(rst),
        .total_bits(total_bits),
        .error_count(error_count)
    );

    always #5 clk = ~clk;
    
    initial begin
        $dumpfile("link_tb.vcd");
        $dumpvars(0, link_tb);

        clk = 0;
        rst = 1;
        @(posedge clk);
        #1 rst = 0;

        for(i = 0;i < 48 * N + 1; i = i + 1) begin
            @(posedge clk); #1;
        end

        $display("Error count: %0d", error_count);
        $display("Total bits: %0d", total_bits);
        $display("BER: %.2e", total_bits > 0 ? error_count * 1.0 / total_bits : 0);
        $finish;
    end
endmodule