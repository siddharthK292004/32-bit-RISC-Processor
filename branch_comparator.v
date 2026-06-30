// Mayank Seth 23CS30032
// Siddharth Konnur 23CS30052
`timescale 1ns / 1ps

module branch_comparator (
    input wire [5:0]  opcode,
    input wire [31:0] rs_data,
    output wire       branch_taken
);

    localparam OPCODE_BR  = 6'b100000;
    localparam OPCODE_BMI = 6'b100001;
    localparam OPCODE_BPL = 6'b100010;
    localparam OPCODE_BZ  = 6'b100011;

    wire is_negative;
    wire is_zero;
    wire is_positive;

    comparator u_cmp (
        .a(rs_data),
        .b(32'd0),
        .slt(is_negative),
        .sgt(is_positive),
        .eq(is_zero)
    );
    
    reg branch_taken_reg;
    always @(*) begin
        branch_taken_reg = 1'b0; 
        
        if (opcode == OPCODE_BR) begin
            branch_taken_reg = 1'b1;
        end else if (opcode == OPCODE_BMI) begin
            if (is_negative) branch_taken_reg = 1'b1;
        end else if (opcode == OPCODE_BPL) begin
            if (is_positive) branch_taken_reg = 1'b1;
        end else if (opcode == OPCODE_BZ) begin
            if (is_zero) branch_taken_reg = 1'b1;
        end
    end

    assign branch_taken = branch_taken_reg;

endmodule