// Mayank Seth 23CS30032
// Siddharth Konnur 23CS30052
`timescale 1ns / 1ps

module control_unit (
    input  wire [5:0] opcode,
    input  wire [5:0] funct,
    
    output reg        reg_wr_en,
    output reg        reg_out,
    output reg        immdt_sel,
    output reg        b_sel,
    output reg        alu_src_a,
    output reg        mem_rd,
    output reg        mem_wr,
    output reg        mem_to_reg,
    output reg        is_branch,
    output reg        is_halt,
    output reg        a_imm_sel,
    output reg [5:0]  alu_funct
);

    // opcode constants (kept from your submitted list)
    localparam OPCODE_RTYPE = 6'b000000;
    localparam OPCODE_ADDI  = 6'b000001;
    localparam OPCODE_SUBI  = 6'b000010;
    localparam OPCODE_ANDI  = 6'b000011;
    localparam OPCODE_ORI   = 6'b000100;
    localparam OPCODE_XORI  = 6'b000101;
    localparam OPCODE_NORI  = 6'b000110;
    localparam OPCODE_SLI   = 6'b000111;
    localparam OPCODE_SRLI  = 6'b001000;
    localparam OPCODE_SRAI  = 6'b001001;
    localparam OPCODE_SLTI  = 6'b001010;
    localparam OPCODE_SGTI  = 6'b001011;
    localparam OPCODE_NOTI  = 6'b001100;
    localparam OPCODE_INCI  = 6'b001101;
    localparam OPCODE_DECI  = 6'b001110;
    localparam OPCODE_HAMI  = 6'b001111;
    localparam OPCODE_LUI   = 6'b010000;
    localparam OPCODE_LD    = 6'b010001;
    localparam OPCODE_ST    = 6'b010010;
    localparam OPCODE_BR    = 6'b100000;
    localparam OPCODE_BMI   = 6'b100001;
    localparam OPCODE_BPL   = 6'b100010;
    localparam OPCODE_BZ    = 6'b100011;
    localparam OPCODE_HALT  = 6'b100100;
    localparam OPCODE_NOP   = 6'b100101;

    // function (R-type) constants (kept from your submitted list)
    localparam FUNCT_ADD  = 6'b100000;
    localparam FUNCT_SUB  = 6'b100010;
    localparam FUNCT_AND  = 6'b100100;
    localparam FUNCT_OR   = 6'b100101;
    localparam FUNCT_XOR  = 6'b100110;
    localparam FUNCT_NOR  = 6'b100111;
    localparam FUNCT_SLL  = 6'b000000;
    localparam FUNCT_SRL  = 6'b000010;
    localparam FUNCT_SRA  = 6'b000011;
    localparam FUNCT_SLT  = 6'b101011;
    localparam FUNCT_SGT  = 6'b101100;
    localparam FUNCT_NOT  = 6'b101000;
    localparam FUNCT_INC  = 6'b101001;
    localparam FUNCT_DEC  = 6'b101010;
    localparam FUNCT_HAM  = 6'b101101;
    localparam FUNCT_MOVE = 6'b101110;
    localparam FUNCT_CMOV = 6'b101111;
    localparam FUNCT_LUI  = 6'b010010;

    // combinational decode
    always @(*) begin
        // defaults (NOP-like)
        reg_wr_en  = 1'b0;
        reg_out    = 1'b0;
        immdt_sel  = 1'b0;
        b_sel      = 1'b1;    // default use register B
        alu_src_a  = 1'b0;
        mem_rd     = 1'b0;
        mem_wr     = 1'b0;
        mem_to_reg = 1'b0;
        is_branch  = 1'b0;
        is_halt    = 1'b0;
        alu_funct  = 6'b0;
        a_imm_sel  = 1'b0;

        // MUX-style implementation using if-else if chain
        if (opcode == OPCODE_RTYPE) begin
            reg_wr_en  = 1'b1;
            reg_out    = 1'b1;    // write to rd (R-type)
            b_sel      = 1'b1;    // second operand from register
            alu_funct  = funct;   // pass function field to ALU
        end
        else if (opcode == OPCODE_ADDI) begin 
            reg_wr_en=1'b1; b_sel=1'b0; alu_funct=FUNCT_ADD; 
        end
        else if (opcode == OPCODE_SUBI) begin 
            reg_wr_en=1'b1; b_sel=1'b0; alu_funct=FUNCT_SUB; 
        end
        else if (opcode == OPCODE_ANDI) begin 
            reg_wr_en=1'b1; b_sel=1'b0; alu_funct=FUNCT_AND; 
        end
        else if (opcode == OPCODE_ORI)  begin 
            reg_wr_en=1'b1; b_sel=1'b0; alu_funct=FUNCT_OR;  
        end
        else if (opcode == OPCODE_XORI) begin 
            reg_wr_en=1'b1; b_sel=1'b0; alu_funct=FUNCT_XOR; 
        end
        else if (opcode == OPCODE_NORI) begin 
            reg_wr_en=1'b1; b_sel=1'b0; alu_funct=FUNCT_NOR; 
        end
        else if (opcode == OPCODE_SLI)  begin 
            reg_wr_en=1'b1; b_sel=1'b0; alu_funct=FUNCT_SLL; 
        end
        else if (opcode == OPCODE_SRLI) begin 
            reg_wr_en=1'b1; b_sel=1'b0; alu_funct=FUNCT_SRL; 
        end
        else if (opcode == OPCODE_SRAI) begin 
            reg_wr_en=1'b1; b_sel=1'b0; alu_funct=FUNCT_SRA; 
        end
        else if (opcode == OPCODE_SLTI) begin 
            reg_wr_en=1'b1; b_sel=1'b0; alu_funct=FUNCT_SLT; 
        end
        else if (opcode == OPCODE_SGTI) begin 
            reg_wr_en=1'b1; b_sel=1'b0; alu_funct=FUNCT_SGT; 
        end
        else if (opcode == OPCODE_NOTI) begin 
            a_imm_sel=1'b1; reg_wr_en=1'b1; b_sel=1'b0; alu_funct=FUNCT_NOT; 
        end
        else if (opcode == OPCODE_INCI) begin 
            a_imm_sel=1'b1; reg_wr_en=1'b1; b_sel=1'b0; alu_funct=FUNCT_INC; 
        end
        else if (opcode == OPCODE_DECI) begin 
            a_imm_sel=1'b1; reg_wr_en=1'b1; b_sel=1'b0; alu_funct=FUNCT_DEC; 
        end
        else if (opcode == OPCODE_HAMI) begin 
            a_imm_sel=1'b1; reg_wr_en=1'b1; b_sel=1'b0; alu_funct=FUNCT_HAM; 
        end
        else if (opcode == OPCODE_LUI)  begin 
            a_imm_sel=1'b1; reg_wr_en=1'b1; b_sel=1'b0; alu_funct=FUNCT_LUI; 
        end
        else if (opcode == OPCODE_LD) begin
            reg_wr_en  = 1'b1;
            b_sel      = 1'b0;
            mem_rd     = 1'b1;
            mem_to_reg = 1'b1;
            alu_funct  = FUNCT_ADD; 
        end
        else if (opcode == OPCODE_ST) begin
            b_sel      = 1'b0;
            mem_wr     = 1'b1;
            alu_funct  = FUNCT_ADD;
        end
        else if (opcode == OPCODE_BPL || opcode == OPCODE_BMI || opcode == OPCODE_BZ) begin
            is_branch  = 1'b1;
            alu_src_a  = 1'b1; 
            b_sel      = 1'b0; 
            alu_funct  = FUNCT_ADD;
        end
        else if (opcode == OPCODE_BR) begin
            is_branch  = 1'b1;
            alu_src_a  = 1'b1;
            b_sel      = 1'b0; 
            immdt_sel  = 1'b1;
            alu_funct  = FUNCT_ADD;
        end
        else if (opcode == OPCODE_HALT) begin
            is_halt = 1'b1;
        end
        else if (opcode == OPCODE_NOP) begin
            // Defaults are correct
        end
        else begin
            // Defaults are correct for 'default' case
        end
    end

endmodule