`timescale 1ns/1ns

module noise_tb;
    reg clk;
    reg rst;

    wire signed [8:0] noise_out;
    wire valid;

    integer i;
    integer count = 0;
    integer N = 10_000;

    // variables to calculate mean and standard deviation
    integer sum = 0;
    integer sum_squared = 0;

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

        // we run the loop for 48 * N because we need 48 clock cycles per N values to produce a valid noise output
        for(i = 0;i < 48 * N; i = i + 1) begin
            // wait for next posedge to check the output
            @(posedge clk); #1;

            // display noise_out only if valid is high
            if(valid) begin
                $display("Noise output: %-d", noise_out);
                count = count + 1; // increase count of valid noise outputs
                sum = sum + noise_out; // accumulate noise_out for mean calculation
                sum_squared = sum_squared + noise_out * noise_out; // accumulate squares of noise_out for standard deviation calculation
            end
        end

        /*
        * display total counts and calculate mean and standard deviation
        */
        $display("Total valid noise outputs: %0d", count); // should be exactly N
        $display("Mean: %0f", sum * 1.0 / count); // sum of valid noise / # valid noise outputs
        $display("Standard deviation: %0f", $sqrt(sum_squared * 1.0 / count - (sum * 1.0 / count) * (sum * 1.0 / count))); // std_dev(x) = sqrt(var(x)) where var(x) = E[x^2] - (E[x])^2
        $finish; // denote simulation is done
    end
endmodule