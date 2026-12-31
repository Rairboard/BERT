`timescale 1ns/1ns

module noise_tb;
    reg clk;
    reg rst;

    wire signed [8:0] noise_out;
    wire valid;

    integer i;
    integer count = 0;

    always #5 clk = ~clk;

    noise uut (
        .clk(clk),
        .rst(rst),
        .noise_out(noise_out),
        .valid(valid)
    );

    initial begin
        // define the waveform files and denote using all variables in the testbench (noise_tb)
        $dumpfile("noise_tb.vcd");
        $dumpvars(0, noise_tb);

        // initialize clk to low, rst to high
        clk = 0;
        rst = 1;

        // wait for next posedge to release rst to low
        @(posedge clk); 
        #1 rst = 0;

        // because LFSR is 16-bits, meaning there are 2^16 = 65536 possible states, we run the loop for 65535 cycles to cover almost all states
        for(i = 0;i < 65535; i = i + 1) begin
            // wait for next posedge to check the output
            @(posedge clk); #1;

            // display noise_out only if valid is high
            if(valid) begin
                $display("Noise output: %-d", noise_out);
                count = count + 1; // increase count of valid noise outputs
            end
        end

        /*
        * display total counts, should be 1365 because there are 65535 passes and we wait for each posedge so 65535 clock cycles 
        * and a valid noise should be produced every 48 clock cycles so (65535 / 48 = 1365)
        */
        $display("Total valid noise outputs: %0d", count); 
        $finish; // denote simulation is done
    end
endmodule