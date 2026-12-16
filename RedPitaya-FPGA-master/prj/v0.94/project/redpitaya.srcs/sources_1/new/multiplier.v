`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2026/10/20 15:36:17
// Design Name: 
// Module Name: multiplier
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


module multiplier #(
        parameter signed [6:0] base_coefficient_power = 0,
        parameter signed [1:0] base_coefficient_sign = 0,
        parameter signed [24:0] remainder = 0,
        parameter signed [6:0] remainder_power = 0
    )(
        input wire clk_i,
        input wire reset_i,
        input wire signed [17:0] multiplier,
        output wire signed [47:0] final_product
    );
    
    // Oirginal coefficient is split into 2^(base_coefficient_power) + actual_remainder.
    // When multiplied by multiplier, it becomes multipler * 2^(base_coefficient_power) + actual_remainder * multipler 
    //                                                            = multiplier <<< base_coefficient_power + actual_remainder * multipler
    // actual_remainder = remainder >>> remainder_power
    // -> = multiplier <<< base_coefficient_power + remainder * multiplier >>> remainder_power
        
    reg signed [47:0] base_coefficient_product;
    reg signed [47:0] remainder_product;
    wire signed [47:0] actual_remainder;
    wire signed [50:0] raw_sum;
    
    always @(posedge clk_i) begin
        if(reset_i) begin
            base_coefficient_product <= 0;
            remainder_product <= 0;
        end
        else begin
            base_coefficient_product <= (base_coefficient_sign * multiplier) <<< base_coefficient_power;
            remainder_product <= multiplier * remainder;
        end
    end
    
    assign actual_remainder = remainder_product >>> remainder_power;
    assign raw_sum = {{3{base_coefficient_product[47]}}, base_coefficient_product} + 
                    {{3{actual_remainder[47]}}, actual_remainder};
    
    // Saturation logic for raw sum
    assign final_product = (raw_sum > 51'sd140737488355327) ? 48'sd140737488355327 :
                         (raw_sum < -51'sd140737488355328) ? -48'sd140737488355328 :
                         raw_sum[47:0];
endmodule
