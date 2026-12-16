`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2026/11/25 15:44:52
// Design Name: 
// Module Name: saturation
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


module saturation #(
        parameter [6:0] input_length  = 0,
        parameter [6:0] output_length = 0
    )(
        input  wire signed [input_length - 1:0]  w_input_value,
        output wire signed [output_length - 1:0] w_output_value
    );
    
    // Parameters for max and min values corresponding to the output bit width for the inputs
    localparam signed [input_length - 1:0] MAX_INPUT = {{(input_length - output_length - 1){1'b0}}, {(output_length - 1){1'b1}}};
    localparam signed [input_length - 1:0] MIN_INPUT = ~MAX_INPUT;
    
    // Parameters for max and min values corresponding to the output bit width for the outputs
    localparam signed [output_length - 1:0] MAX_OUTPUT = {1'b0, {(output_length - 1){1'b1}}};
    localparam signed [output_length - 1:0] MIN_OUTPUT = ~MAX_OUTPUT;
    
    assign w_output_value = (w_input_value > MAX_INPUT) ? MAX_OUTPUT : 
                            (w_input_value < MIN_INPUT) ? MIN_OUTPUT : 
                            w_input_value[output_length - 1:0];
endmodule
