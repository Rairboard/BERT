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

    reg[3:0] sample; // used to hold 4-bit sample produced from LFSR
    reg[8:0] sum; // running sum of all samples thus far
    reg[1:0] bit_count; // counts number of bits have collected so far
    reg[3:0] sample_count; // counts number of samples have collected so far

    always @(posedge clk) begin
        if(rst) begin
            sum <= 0;
            valid <= 0;
            bit_count <= 0;
            sample_count <= 0;
        end
        else begin
            valid <= 0; // default valid at each cycle to be low until we have 12 samples
            sample <= {sample[2:0], bit_in}; // shift in new bit produced from LFSR
            bit_count <= bit_count + 1; // increase bit count for this cycle
            if(bit_count == 3) begin // we check for bit_count = 3 because this mean we have collected 3 bits and our current cylce is the 4th bit
                sum <= sum + {sample[2:0], bit_in}; // add the 4-bit sample to running sum
                sample_count <= sample_count + 1; // increase sample count
                
                /*
                * Same logic as above if, we check if we have collected 11 samples so far
                * and we passed the first if meaning we have another samples WAITING to be collected or (add to sum)
                * thus 11 + 1 = 12 samples => we have 12 samples
                */
                if(sample_count == 11) begin
                    // passed above if meant we have collected 12 samples
                    noise_out <= sum  + {sample[2:0], bit_in} - 90; // calculate noise as sum thus far + current sample - 90 (current sample = {sample[2:0], bit_in} because of non-block statements)
                    valid <= 1; // set valid high to indicate noise_out is ready

                    // reset sum and sample_count for next batch of samples, don't need to reset bit_count because bit_count is 4 bits and will reset to 0 after reaching 3 when incremented
                    sum <= 0;
                    sample_count <= 0; 
                end
            end
        end
    end

endmodule