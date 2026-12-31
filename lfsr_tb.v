`timescale 1ns/1ns

module lfsr_tb;                  // a testbench has no ports
    reg  clk = 0;                // inputs we drive
    reg  rst = 1;
    wire bit_out;                // output we watch

    integer i;
    integer period = 0;

    // the design under test with seed to default value 32'hACE1ACE1
    lfsr #(.seed(32'hACE1ACE1)) dut (.clk(clk), .rst(rst), .bit_out(bit_out));

    // clock: flips every 5 ns
    always #5 clk = ~clk;

    initial begin
        // hold reset through one rising edge so the seed loads
        @(posedge clk); #1;
        rst = 0;

        $write("First 64 bits: ");
        for (i = 0; i < 65535; i = i + 1) begin
            if (i < 64) $write("%b", bit_out);   // read first
            @(posedge clk); #1;                  // then advance
            if (period == 0 && dut.state == 32'hACE1ACE1)
                period = i + 1;                  // back at the seed
        end

        $display("\nPeriod: %0d", period);
        $finish;                                 // the clock never stops by itself
    end
endmodule