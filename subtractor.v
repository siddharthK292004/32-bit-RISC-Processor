// Mayank Seth 23CS30032
// Siddharth Konnur 23CS30052
`timescale 1ns / 1ps
module subtractor (
    input  wire [31:0] a,
    input  wire [31:0] b,
    output wire [31:0] diff,
    output wire        cout
);
    wire [31:0] b_comp;
    wire carry_out;
    
    // 2’s complement of b = ~b + 1
    assign b_comp = ~b;
    
    wire [31:0] b_comp_plus1;
    wire temp_cout;
    adder add_one (.a(b_comp), .b(32'b1), .sum(b_comp_plus1), .cout(temp_cout));
    
    // Perform addition: a + (~b + 1)
    adder sub_add (.a(a), .b(b_comp_plus1), .sum(diff), .cout(carry_out));
    
    assign cout = carry_out;
endmodule

