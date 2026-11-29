`timescale 1ns / 1ps

module alu_tb;

    reg  [31:0] a, b;
    reg  [3:0]  alu_ctrl;
    wire [31:0] result;
    wire        zero, lt, ltu;

    integer errors = 0;
    integer tests  = 0;

    alu uut (
        .a(a),
        .b(b),
        .alu_ctrl(alu_ctrl),
        .result(result),
        .zero(zero),
        .lt(lt),
        .ltu(ltu)
    );

    task check_alu;
        input [31:0] in_a;
        input [31:0] in_b;
        input [3:0]  ctrl;
        input [31:0] expected_res;
        input        expected_zero;
        begin
            a = in_a;
            b = in_b;
            alu_ctrl = ctrl;
            #10;
            tests = tests + 1;
            if (result !== expected_res || zero !== expected_zero) begin
                $display("FAIL [Test %0d]: ctrl=%b | a=%h, b=%h | Got res=%h (zero=%b), Expected res=%h (zero=%b)",
                         tests, ctrl, in_a, in_b, result, zero, expected_res, expected_zero);
                errors = errors + 1;
            end
        end
    endtask

    initial begin
        $dumpfile("alu_wave.vcd");
        $dumpvars(0, alu_tb);

        // Directed Edge-Case Tests
        // 1. ADD & Overflow wrap-around
        check_alu(32'h0000_0005, 32'h0000_000A, 4'b0000, 32'h0000_000F, 1'b0);
        check_alu(32'hFFFF_FFFF, 32'h0000_0001, 4'b0000, 32'h0000_0000, 1'b1);

        // 2. SUB & Zero flag
        check_alu(32'h1234_5678, 32'h1234_5678, 4'b0001, 32'h0000_0000, 1'b1);

        // 3. Signed vs Unsigned Comparison (-1 vs +1)
        check_alu(32'hFFFF_FFFF, 32'h0000_0001, 4'b0011, 32'h0000_0001, 1'b0); // SLT: -1 < 1 is True (1)
        check_alu(32'hFFFF_FFFF, 32'h0000_0001, 4'b0100, 32'h0000_0000, 1'b1); // SLTU: 0xFFFFFFFF < 1 is False (0)

        // 4. Arithmetic vs Logical Right Shift
        check_alu(32'h8000_0000, 32'h0000_0004, 4'b0110, 32'h0800_0000, 1'b0); // SRL
        check_alu(32'h8000_0000, 32'h0000_0004, 4'b0111, 32'hF800_0000, 1'b0); // SRA (sign-extended)

        if (errors == 0)
            $display("SUCCESS: All %0d ALU tests passed.", tests);
        else
            $display("FAILURE: %0d out of %0d tests failed.", errors, tests);

        $finish;
    end

endmodule