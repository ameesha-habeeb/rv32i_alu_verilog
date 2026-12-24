// =============================================================================
// Module: alu
// Description: Parameterized RV32I-aligned Arithmetic Logic Unit (default 32-bit)
//              Written in standard Verilog-2001 (wire/reg, always @(*)).
//              Supports 10 core RV32I operations + status flags.
// =============================================================================

`timescale 1ns/1ps

module alu #(
    parameter WIDTH   = 32,
    parameter SHAMT_W = 5
) (
    input  [WIDTH-1:0] a,
    input  [WIDTH-1:0] b,
    input  [3:0]       alu_op,
    output reg [WIDTH-1:0] result,
    output             zero,
    output reg         carry,
    output             negative,
    output reg         overflow,
    output reg         invalid_op
);

    // RV32I-aligned operation encodings
    localparam [3:0] OP_ADD  = 4'b0000;
    localparam [3:0] OP_SUB  = 4'b0001;
    localparam [3:0] OP_AND  = 4'b0010;
    localparam [3:0] OP_OR   = 4'b0011;
    localparam [3:0] OP_XOR  = 4'b0100;
    localparam [3:0] OP_SLL  = 4'b0101;
    localparam [3:0] OP_SRL  = 4'b0110;
    localparam [3:0] OP_SRA  = 4'b0111;
    localparam [3:0] OP_SLT  = 4'b1000;
    localparam [3:0] OP_SLTU = 4'b1001;

    wire [SHAMT_W-1:0] shamt;
    assign shamt = b[SHAMT_W-1:0];

    // Shared adder/subtractor datapath
    wire             is_sub;
    wire [WIDTH-1:0] b_mux;
    wire [WIDTH:0]   add_sub_ext;
    wire [WIDTH-1:0] add_sub_res;
    wire             add_sub_carry;
    wire             add_sub_overflow;

    assign is_sub           = (alu_op == OP_SUB);
    assign b_mux            = is_sub ? ~b : b;
    assign add_sub_ext      = {1'b0, a} + {1'b0, b_mux} + {{(WIDTH){1'b0}}, is_sub};
    assign add_sub_res      = add_sub_ext[WIDTH-1:0];
    assign add_sub_carry    = add_sub_ext[WIDTH];
    assign add_sub_overflow = (a[WIDTH-1] == b_mux[WIDTH-1]) &&
                              (add_sub_res[WIDTH-1] != a[WIDTH-1]);

    always @(*) begin
        result     = {WIDTH{1'b0}};
        carry      = 1'b0;
        overflow   = 1'b0;
        invalid_op = 1'b0;

        case (alu_op)
            OP_ADD: begin
                result   = add_sub_res;
                carry    = add_sub_carry;
                overflow = add_sub_overflow;
            end
            OP_SUB: begin
                result   = add_sub_res;
                carry    = add_sub_carry;
                overflow = add_sub_overflow;
            end
            OP_AND:  result = a & b;
            OP_OR:   result = a | b;
            OP_XOR:  result = a ^ b;
            OP_SLL:  result = a << shamt;
            OP_SRL:  result = a >> shamt;
            OP_SRA:  result = $signed(a) >>> shamt;
            OP_SLT:  result = {{(WIDTH-1){1'b0}}, ($signed(a) < $signed(b))};
            OP_SLTU: result = {{(WIDTH-1){1'b0}}, (a < b)};
            default: begin
                result     = {WIDTH{1'b0}};
                invalid_op = 1'b1;
            end
        endcase
    end

    assign zero     = (result == {WIDTH{1'b0}});
    assign negative = result[WIDTH-1];

endmodule
