// Mayank Seth 23CS30032
// Siddharth Konnur 23CS30052

`timescale 1ns / 1ps
module adder (
    input  wire [31:0] a,
    input  wire [31:0] b,
    output wire [31:0] sum,
    output wire        cout
);
    wire [31:0] carry;
    
    // Bit 0 full adder
    full_adder fa0 (a[0], b[0], 1'b0, sum[0], carry[0]);
    
    genvar i;
    generate
        for (i = 1; i < 32; i = i + 1) begin : ADD_LOOP
            full_adder fa (a[i], b[i], carry[i-1], sum[i], carry[i]);
        end
    endgenerate

    assign cout = carry[31];
endmodule

