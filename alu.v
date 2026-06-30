// Mayank Seth 23CS30032
// Siddharth Konnur 23CS30052
`timescale 1ns / 1ps

module ALU(
    input  wire [31:0] a,
    input  wire [31:0] b,
    input  wire [5:0]  funct,
    input  wire [4:0]  shamt,
    output reg  [31:0] result
);

    // --- ARITHMETIC MODULES ---
    wire [31:0] add_sum; wire add_cout;
    adder u_add (.a(a), .b(b), .sum(add_sum), .cout(add_cout));

    wire [31:0] sub_diff; wire sub_cout;
    subtractor u_sub (.a(a), .b(b), .diff(sub_diff), .cout(sub_cout));

    wire [31:0] inc_out; wire inc_cout;
    incrementer u_inc (.a(a), .out(inc_out), .cout(inc_cout));

    wire [31:0] dec_out; wire dec_cout;
    decrementer u_dec (.a(a), .out(dec_out), .cout(dec_cout));

    // --- SHIFT MODULES (SEPARATE) ---
    wire [31:0] sll_out, srl_out, sra_out;
    SLL u_sll (.data_in(a), .shamt(b[4:0]), .data_out(sll_out));
    SRL u_srl (.data_in(a), .shamt(b[4:0]), .data_out(srl_out));
    SRA u_sra (.data_in(a), .shamt(b[4:0]), .data_out(sra_out));

    // --- Hamming Weight ---
    wire [31:0] ham_out;
    hamming u_ham (.in(a), .count(ham_out));

    // --- Comparison ---
    wire slt_bit, sgt_bit, eq_bit;
    comparator u_cmp (.a(a), .b(b), .slt(slt_bit), .sgt(sgt_bit), .eq(eq_bit));

    // --- Logical Operations ---
    wire [31:0] and_res = a & b;
    wire [31:0] or_res  = a | b;
    wire [31:0] xor_res = a ^ b;
    wire [31:0] nor_res = ~(a | b);
    wire [31:0] not_res = ~a;
    wire [31:0] slt_res = {31'b0, slt_bit};
    wire [31:0] sgt_res = {31'b0, sgt_bit};
    wire [31:0] lui_res = { b[15:0], 16'h0000 };
    wire [31:0] move_res = a;
    wire [31:0] cmov_res = (slt_bit ? a : b);

    // --- ALU CONTROL LOGIC ---
    always @(*) begin
        result = 32'b0;
        
        if (funct == 6'b100000) result = add_sum;      // FUNCT_ADD
        else if (funct == 6'b100010) result = sub_diff; // FUNCT_SUB
        else if (funct == 6'b100100) result = and_res;    // FUNCT_AND
        else if (funct == 6'b100101) result = or_res;     // FUNCT_OR
        else if (funct == 6'b100110) result = xor_res;    // FUNCT_XOR
        else if (funct == 6'b100111) result = nor_res;    // FUNCT_NOR
        else if (funct == 6'b101000) result = not_res;    // FUNCT_NOT
        else if (funct == 6'b000000) result = sll_out;    // FUNCT_SLL
        else if (funct == 6'b000010) result = srl_out;    // FUNCT_SRL
        else if (funct == 6'b000011) result = sra_out;    // FUNCT_SRA
        else if (funct == 6'b101001) result = inc_out;    // FUNCT_INC
        else if (funct == 6'b101010) result = dec_out;    // FUNCT_DEC
        else if (funct == 6'b101011) result = slt_res;    // FUNCT_SLT
        else if (funct == 6'b101100) result = sgt_res;    // FUNCT_SGT
        else if (funct == 6'b101101) result = ham_out;    // FUNCT_HAM
        else if (funct == 6'b101110) result = move_res;   // FUNCT_MOVE
        else if (funct == 6'b101111) result = cmov_res;   // FUNCT_CMOV
        else if (funct == 6'b010010) result = lui_res;    // FUNCT_LUI
        else result = 32'b0; // default
    end
endmodule