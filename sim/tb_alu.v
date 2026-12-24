`timescale 1ns/1ps

module tb_alu;

    reg  [31:0] a;
    reg  [31:0] b;
    reg  [3:0]  alu_op;
    wire [31:0] result;
    wire        zero;
    wire        carry;
    wire        negative;
    wire        overflow;
    wire        invalid_op;

    reg  [7:0]  a8;
    reg  [7:0]  b8;
    reg  [3:0]  op8;
    wire [7:0]  res8;
    wire        z8, c8, n8, v8, inv8;

    integer pass_count;
    integer fail_count;

    // 32-bit DUT (default parameters)
    alu #(.WIDTH(32), .SHAMT_W(5)) dut32 (
        .a(a),
        .b(b),
        .alu_op(alu_op),
        .result(result),
        .zero(zero),
        .carry(carry),
        .negative(negative),
        .overflow(overflow),
        .invalid_op(invalid_op)
    );

    // 8-bit parameterized check DUT
    alu #(.WIDTH(8), .SHAMT_W(3)) dut8 (
        .a(a8),
        .b(b8),
        .alu_op(op8),
        .result(res8),
        .zero(z8),
        .carry(c8),
        .negative(n8),
        .overflow(v8),
        .invalid_op(inv8)
    );

    task check_32;
        input [31:0] exp_res;
        input        exp_zero;
        input        exp_carry;
        input        exp_neg;
        input        exp_ovf;
        input        exp_inv;
        input [127:0] label;
        begin
            #1;
            if (result === exp_res && zero === exp_zero && carry === exp_carry &&
                negative === exp_neg && overflow === exp_ovf && invalid_op === exp_inv) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("FAIL [%0s]: op=%b a=%h b=%h -> got res=%h z=%b c=%b n=%b v=%b inv=%b | exp res=%h z=%b c=%b n=%b v=%b inv=%b",
                         label, alu_op, a, b, result, zero, carry, negative, overflow, invalid_op,
                         exp_res, exp_zero, exp_carry, exp_neg, exp_ovf, exp_inv);
            end
        end
    endtask

    initial begin
        $dumpfile("sim/alu.vcd");
        $dumpvars(0, tb_alu);

        pass_count = 0;
        fail_count = 0;
        a = 32'd0; b = 32'd0; alu_op = 4'b0000;
        a8 = 8'd0; b8 = 8'd0; op8 = 4'b0000;

        // ADD
        a = 32'd15; b = 32'd25; alu_op = 4'b0000;
        check_32(32'd40, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, "ADD_POS");

        // Signed overflow on ADD (0x7fffffff + 1)
        a = 32'h7fffffff; b = 32'h00000001; alu_op = 4'b0000;
        check_32(32'h80000000, 1'b0, 1'b0, 1'b1, 1'b1, 1'b0, "ADD_OVF");

        // SUB -> 0 (ZERO flag)
        a = 32'd50; b = 32'd50; alu_op = 4'b0001;
        check_32(32'd0, 1'b1, 1'b1, 1'b0, 1'b0, 1'b0, "SUB_ZERO");

        // SUB -> negative (10 - 25)
        a = 32'd10; b = 32'd25; alu_op = 4'b0001;
        check_32(32'hfffffff1, 1'b0, 1'b0, 1'b1, 1'b0, 1'b0, "SUB_NEG");

        // AND, OR, XOR
        a = 32'hff00ff00; b = 32'h0f0f0f0f; alu_op = 4'b0010;
        check_32(32'h0f000f00, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, "AND");

        alu_op = 4'b0011;
        check_32(32'hff0fff0f, 1'b0, 1'b0, 1'b1, 1'b0, 1'b0, "OR");

        alu_op = 4'b0100;
        check_32(32'hf00ff00f, 1'b0, 1'b0, 1'b1, 1'b0, 1'b0, "XOR");

        // Shifts (uses b[4:0] = 4)
        a = 32'h80000001; b = 32'd4; alu_op = 4'b0101; // SLL
        check_32(32'h00000010, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, "SLL");

        alu_op = 4'b0110; // SRL
        check_32(32'h08000000, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, "SRL");

        alu_op = 4'b0111; // SRA
        check_32(32'hf8000000, 1'b0, 1'b0, 1'b1, 1'b0, 1'b0, "SRA");

        // SLT (signed: -1 < 1) vs SLTU (unsigned: 0xffffffff < 1 is false)
        a = 32'hffffffff; b = 32'd1; alu_op = 4'b1000;
        check_32(32'd1, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, "SLT_TRUE");

        alu_op = 4'b1001;
        check_32(32'd0, 1'b1, 1'b0, 1'b0, 1'b0, 1'b0, "SLTU_FALSE");

        // Invalid opcode
        a = 32'd12; b = 32'd34; alu_op = 4'b1111;
        check_32(32'd0, 1'b1, 1'b0, 1'b0, 1'b0, 1'b1, "INVALID_OP");

        // Quick 8-bit check
        a8 = 8'h7f; b8 = 8'h01; op8 = 4'b0000;
        #1;
        if (res8 === 8'h80 && v8 === 1'b1)
            pass_count = pass_count + 1;
        else
            fail_count = fail_count + 1;

        $display("SUMMARY: PASS=%0d FAIL=%0d", pass_count, fail_count);
        if (fail_count == 0)
            $display("ALL TESTS PASSED");
        else
            $fatal(1, "TESTBENCH FAILED");

        $finish;
    end

endmodule
