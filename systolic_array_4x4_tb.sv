module systolic_array_4x4_tb;

    parameter DATA_WIDTH = 8;
    parameter ACC_WIDTH  = 20;

    logic clk;
    logic rst;
    logic clear_acc;

    logic [4*DATA_WIDTH-1:0] a_rows_in;
    logic [3:0] valid_a;

    logic [4*DATA_WIDTH-1:0] b_cols_in;
    logic [3:0] valid_b;

    logic [16*ACC_WIDTH-1:0] c_out;

    logic [7:0] A [0:3][0:3];
    logic [7:0] B [0:3][0:3];

    integer expected [0:3][0:3];
    integer i, j, k, t;
    integer errors;

    // DUT
    systolic_array_4x4 #(
        .DATA_WIDTH(DATA_WIDTH),
        .ACC_WIDTH(ACC_WIDTH)
    ) DUT (
        .clk(clk),
        .rst(rst),
        .clear_acc(clear_acc),
        .a_rows_in(a_rows_in),
        .valid_a(valid_a),
        .b_cols_in(b_cols_in),
        .valid_b(valid_b),
        .c_out(c_out)
    );

    // 100 MHz clock
    initial clk = 0;
    always #5 clk = ~clk;

    // Initialize matrices and expected result
    initial begin

        errors = 0;

        for (i = 0; i < 4; i = i + 1) begin
            for (j = 0; j < 4; j = j + 1) begin
                A[i][j] = i*4 + j + 1;
                B[i][j] = i*4 + j + 1;
                expected[i][j] = 0;
            end
        end

        // Calculate expected matrix multiplication
        for (i = 0; i < 4; i = i + 1) begin
            for (j = 0; j < 4; j = j + 1) begin
                for (k = 0; k < 4; k = k + 1) begin
                    expected[i][j] =
                        expected[i][j] + A[i][k] * B[k][j];
                end
            end
        end

        // Initial conditions
        rst = 1;
        clear_acc = 0;
        a_rows_in = 0;
        b_cols_in = 0;
        valid_a = 0;
        valid_b = 0;

        // Apply reset
        repeat (2) @(posedge clk);

        @(negedge clk);
        rst = 0;
        clear_acc = 1;

        @(negedge clk);
        clear_acc = 0;

        // Inject skewed matrix operands
        // A(i,k) is injected at cycle i+k.
        // B(k,j) is injected at cycle j+k.

        for (t = 0; t <= 6; t = t + 1) begin

            @(negedge clk);

            a_rows_in = 0;
            b_cols_in = 0;
            valid_a = 0;
            valid_b = 0;

            // A matrix: row-wise streams
            for (i = 0; i < 4; i = i + 1) begin
                k = t - i;

                if (k >= 0 && k < 4) begin
                    a_rows_in[i*DATA_WIDTH +: DATA_WIDTH] = A[i][k];
                    valid_a[i] = 1;
                end
            end

            // B matrix: column-wise streams
            for (j = 0; j < 4; j = j + 1) begin
                k = t - j;

                if (k >= 0 && k < 4) begin
                    b_cols_in[j*DATA_WIDTH +: DATA_WIDTH] = B[k][j];
                    valid_b[j] = 1;
                end
            end

        end

        // Allow final operands to reach PE(3,3).
        // Cycle 6 samples the last injected operands;
        // cycles 7, 8 and 9 complete propagation.
        repeat (4) @(posedge clk);
        #1;

        // Check all 16 accumulated outputs
        $display("\n--- 4x4 SYSTOLIC ARRAY RESULTS ---");

        for (i = 0; i < 4; i = i + 1) begin
            for (j = 0; j < 4; j = j + 1) begin

                if (c_out[(i*4+j)*ACC_WIDTH +: ACC_WIDTH]
                    !== expected[i][j]) begin

                    $display("FAIL: C[%0d][%0d] Expected=%0d Actual=%0d",
                        i, j, expected[i][j],
                        c_out[(i*4+j)*ACC_WIDTH +: ACC_WIDTH]);

                    errors = errors + 1;
                end
                else begin
                    $display("PASS: C[%0d][%0d] = %0d",
                        i, j, expected[i][j]);
                end

            end
        end

        if (errors == 0)
            $display("\nALL 16 OUTPUTS PASSED.");
        else
            $display("\nTEST FAILED: %0d errors.", errors);

        $finish;
    end

endmodule