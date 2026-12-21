`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2026/07/04 14:28:46
// Design Name: 
// Module Name: top_tb
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module top_tb();
    localparam NUM_SAMPLES = 5000000;

    // Global clock
    reg adc_clk = 0;
    always #4 adc_clk = ~adc_clk;
    
    reg  reset = 0;
    reg  signed [13:0] x_i = 0;
    wire signed [13:0] y_o;

//    red_pitaya_dsp_tube tube_filter (
//        .w_clk_i(adc_clk),    //clock
//        .w_reset_i(reset), //reset signal
//        .w_dsp_i(x_i), //dsp input signal
//        .w_dsp_o(y_o)  //dsp output signal
//    );

    red_pitaya_dsp_stack  stack_filter (
        .w_clk_i(adc_clk),    //clock
        .w_reset_i(reset), //reset signal
        .w_dsp_i(x_i), //dsp input signal
        .w_dsp_o(y_o)  //dsp output signal
    );
    
    reg signed [13:0] stimulus_mem [0:NUM_SAMPLES-1];
    
    integer i;
    
    initial begin
        $readmemh("C:/Users/user/MATLAB/AFM Filter/sine_input.hex", stimulus_mem);
    end
    
    initial begin
        x_i <= 0;
        reset <= 1;

        repeat (5) @(negedge adc_clk);
    
        reset <= 0;
        
        for (i = 0; i < NUM_SAMPLES; i = i + 1) begin
            @(negedge adc_clk);
            x_i = stimulus_mem[i];
        end

        // Allow the final sample to propagate
        repeat (10) @(negedge adc_clk);

        $finish;
    end
endmodule