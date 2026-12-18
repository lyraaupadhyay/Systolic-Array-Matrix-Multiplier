module systolic_array_2x2_tb;

    parameter DATA_WIDTH = 8;
    parameter ACC_WIDTH  = 20;

    logic clk;
    logic rst;
    logic clear_acc;

    logic [DATA_WIDTH-1:0] a_row0_in;
    logic [DATA_WIDTH-1:0] a_row1_in;

    logic [DATA_WIDTH-1:0] b_col0_in;
    logic [DATA_WIDTH-1:0] b_col1_in;

    logic valid_a_row0;
    logic valid_a_row1;

    logic valid_b_col0;
    logic valid_b_col1;

    logic [ACC_WIDTH-1:0] c00;
    logic [ACC_WIDTH-1:0] c01;
    logic [ACC_WIDTH-1:0] c10;
    logic [ACC_WIDTH-1:0] c11;


    // DUT instantiation
    systolic_array_2x2 #(
        .DATA_WIDTH(DATA_WIDTH),
        .ACC_WIDTH(ACC_WIDTH)
    ) DUT (
        .clk(clk),
        .rst(rst),
        .clear_acc(clear_acc),

        .a_row0_in(a_row0_in),
        .a_row1_in(a_row1_in),

        .valid_a_row0(valid_a_row0),
        .valid_a_row1(valid_a_row1),

        .b_col0_in(b_col0_in),
        .b_col1_in(b_col1_in),

        .valid_b_col0(valid_b_col0),
        .valid_b_col1(valid_b_col1),

        .c00(c00),
        .c01(c01),
        .c10(c10),
        .c11(c11)
    );


    // 100 MHz clock
    initial clk = 0;
    always #5 clk = ~clk;


    // Test sequence
    initial begin

        // Initialize inputs
        rst = 1;
        clear_acc = 0;

        a_row0_in = 0;
        a_row1_in = 0;
        b_col0_in = 0;
        b_col1_in = 0;

        valid_a_row0 = 0;
        valid_a_row1 = 0;
        valid_b_col0 = 0;
        valid_b_col1 = 0;


        // Reset all PEs
        repeat(2) @(posedge clk);
        @(negedge clk);
        rst = 0;


        // Clear accumulators
        clear_acc = 1;
        @(posedge clk);
        @(negedge clk);
        clear_acc = 0;




        // Cycle 0
        @(negedge clk);

        a_row0_in = 1;
        valid_a_row0 = 1;

        b_col0_in = 5;
        valid_b_col0 = 1;


        // Cycle 1
        @(negedge clk);

        a_row0_in = 2;
        a_row1_in = 3;

        valid_a_row0 = 1;
        valid_a_row1 = 1;

        b_col0_in = 7;
        b_col1_in = 6;

        valid_b_col0 = 1;
        valid_b_col1 = 1;


        // Cycle 2
        @(negedge clk);

        a_row0_in = 0;
        a_row1_in = 4;

        valid_a_row0 = 0;
        valid_a_row1 = 1;

        b_col0_in = 0;
        b_col1_in = 8;

        valid_b_col0 = 0;
        valid_b_col1 = 1;


        // Cycle 3: No new inputs
        @(negedge clk);

        a_row1_in = 0;
        b_col1_in = 0;

        valid_a_row1 = 0;
        valid_b_col1 = 0;


        // Wait for final result
        repeat(2) @(posedge clk);
        #1;


        // Check results
        $display("--------------------------------");
        $display("2x2 SYSTOLIC ARRAY RESULTS");
        $display("--------------------------------");

        $display("C00 = %0d", c00);
        $display("C01 = %0d", c01);
        $display("C10 = %0d", c10);
        $display("C11 = %0d", c11);


        if (c00 !== 19 ||
            c01 !== 22 ||
            c10 !== 43 ||
            c11 !== 50) begin

            $display("TEST FAILED");
            $fatal;

        end

        else begin

            $display("ALL 2x2 MATRIX MULTIPLICATION TESTS PASSED");

        end


        $finish;

    end

endmodule
