module processing_element #(
    parameter int DATA_WIDTH = 8,
    parameter int ACC_WIDTH  = 20
)(
    input  logic clk,
    input  logic rst,
    input  logic clear_acc,

    // Incoming operands
    input  logic [DATA_WIDTH-1:0] a_in,
    input  logic [DATA_WIDTH-1:0] b_in,

    // Input validity
    input  logic valid_a_in,
    input  logic valid_b_in,

    // Forwarded operands
    output logic [DATA_WIDTH-1:0] a_out,
    output logic [DATA_WIDTH-1:0] b_out,

    // Forwarded validity
    output logic valid_a_out,
    output logic valid_b_out,

    // Accumulated result
    output logic [ACC_WIDTH-1:0] acc
);

    // Intermediate multiplication result
    logic [(2*DATA_WIDTH)-1:0] product;

    // Extend product to accumulator width
    logic [ACC_WIDTH-1:0] product_ext;

    // Explicitly extend operands before multiplication
    logic [(2*DATA_WIDTH)-1:0] a_ext;
    logic [(2*DATA_WIDTH)-1:0] b_ext;

    assign a_ext = {{DATA_WIDTH{1'b0}}, a_in};
    assign b_ext = {{DATA_WIDTH{1'b0}}, b_in};

    assign product = a_ext * b_ext;

    assign product_ext =
        {{(ACC_WIDTH-(2*DATA_WIDTH)){1'b0}}, product};

    // Sequential datapath
    always_ff @(posedge clk) begin

        if (rst) begin

            a_out       <= '0;
            b_out       <= '0;

            valid_a_out <= 1'b0;
            valid_b_out <= 1'b0;

            acc         <= '0;

        end

        else begin

            // Forward operands to neighboring PEs
            a_out       <= a_in;
            b_out       <= b_in;

            // Forward validity information
            valid_a_out <= valid_a_in;
            valid_b_out <= valid_b_in;

            // Clear accumulator when starting a new operation
            if (clear_acc) begin

                acc <= '0;

            end

            // Multiply and accumulate
            else if (valid_a_in && valid_b_in) begin

                acc <= acc + product_ext;

            end

        end

    end

endmodule
