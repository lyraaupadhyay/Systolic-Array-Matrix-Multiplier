module processing_element_tb;

    parameter DATA_WIDTH = 8;
    parameter ACC_WIDTH  = 20;

    logic clk;
    logic rst;
    logic clear_acc;

    logic [DATA_WIDTH-1:0] a_in;
    logic [DATA_WIDTH-1:0] b_in;

    logic valid_a_in;
    logic valid_b_in;

    logic [DATA_WIDTH-1:0] a_out;
    logic [DATA_WIDTH-1:0] b_out;

    logic valid_a_out;
    logic valid_b_out;

    logic [ACC_WIDTH-1:0] acc;

    // DUT: Device Under Test
    processing_element #(
        .DATA_WIDTH(DATA_WIDTH),
        .ACC_WIDTH(ACC_WIDTH)
    ) DUT (
        .clk(clk),
        .rst(rst),
        .clear_acc(clear_acc),

        .a_in(a_in),
        .b_in(b_in),

        .valid_a_in(valid_a_in),
        .valid_b_in(valid_b_in),

        .a_out(a_out),
        .b_out(b_out),

        .valid_a_out(valid_a_out),
        .valid_b_out(valid_b_out),

        .acc(acc)
    );

    // 10 ns clock period = 100 MHz
    initial clk = 0;
    always #5 clk = ~clk;

    // Apply inputs and check expected outputs
    task automatic send_and_check(
        input logic [7:0] a,
        input logic [7:0] b,
        input logic va,
        input logic vb,
        input logic [19:0] expected_acc
    );
        begin
            @(negedge clk);

            a_in = a;
            b_in = b;
            valid_a_in = va;
            valid_b_in = vb;

            @(posedge clk);
            #1;

            if (acc !== expected_acc) begin
                $display("FAIL: A=%0d B=%0d Expected ACC=%0d Actual ACC=%0d",
                         a, b, expected_acc, acc);
                $fatal;
            end

            if (a_out !== a || b_out !== b) begin
                $display("FAIL: Operand forwarding error");
                $fatal;
            end

            if (valid_a_out !== va || valid_b_out !== vb) begin
                $display("FAIL: Valid signal forwarding error");
                $fatal;
            end

            $display("PASS: A=%0d B=%0d VA=%b VB=%b ACC=%0d",
                     a, b, va, vb, acc);
        end
    endtask

    initial begin

        // Initialize inputs
        rst = 1;
        clear_acc = 0;

        a_in = 0;
        b_in = 0;

        valid_a_in = 0;
        valid_b_in = 0;

        // Apply reset(test-1)
        repeat(2) @(posedge clk);
        #1;

        if (acc !== 0 || valid_a_out !== 0 || valid_b_out !== 0) begin
            $fatal(1, "FAIL: Reset test");
        end

        $display("PASS: Reset test");

        @(negedge clk);
        rst = 0;

        // Clear accumulator(test-2)
        clear_acc = 1;
        @(posedge clk);
        #1;

        if (acc !== 0)
            $fatal(1, "FAIL: Accumulator clear");

        $display("PASS: Accumulator clear");

        @(negedge clk);
        clear_acc = 0;

        // Four consecutive MAC operations(test-3)
        send_and_check(2, 3, 1, 1, 6);
        send_and_check(4, 5, 1, 1, 26);
        send_and_check(6, 7, 1, 1, 68);
        send_and_check(8, 9, 1, 1, 140);

        // Invalid operand: accumulator must not change
        send_and_check(100, 100, 0, 1, 140);

        // Clear accumulator again
        @(negedge clk);
        clear_acc = 1;

        @(posedge clk);
        #1;

        if (acc !== 0)
            $fatal(1, "FAIL: Second accumulator clear");

        $display("PASS: Second accumulator clear");

        $display("--------------------------------");
        $display("ALL PROCESSING ELEMENT TESTS PASSED");
        $display("--------------------------------");

        $finish;
    end