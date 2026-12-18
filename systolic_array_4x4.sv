module systolic_array_4x4 #(
    parameter int DATA_WIDTH = 8,
    parameter int ACC_WIDTH  = 20
)(
    input  logic clk,
    input  logic rst,
    input  logic clear_acc,

    // Four A-row input streams
    // Row 0 occupies the least-significant DATA_WIDTH bits
    input  logic [4*DATA_WIDTH-1:0] a_rows_in,
    input  logic [3:0] valid_a,

    // Four B-column input streams
    // Column 0 occupies the least-significant DATA_WIDTH bits
    input  logic [4*DATA_WIDTH-1:0] b_cols_in,
    input  logic [3:0] valid_b,

    // Sixteen accumulated matrix outputs
    // C(i,j) occupies output slice (i*4+j)
    output logic [16*ACC_WIDTH-1:0] c_out
);

    
    // Internal horizontal A data paths
    // a_pipe[row][column]
    

    logic [DATA_WIDTH-1:0] a_pipe [0:3][0:4];

    // Internal vertical B data paths
    // b_pipe[row][column]

    logic [DATA_WIDTH-1:0] b_pipe [0:4][0:3];


    // Valid paths for A and B

    logic valid_a_pipe [0:3][0:4];
    logic valid_b_pipe [0:4][0:3];


    
    // Connect external A inputs to left boundary
    

    for (genvar i = 0; i < 4; i++) begin : A_INPUTS

        assign a_pipe[i][0] =
            a_rows_in[i*DATA_WIDTH +: DATA_WIDTH];

        assign valid_a_pipe[i][0] = valid_a[i];

    end


   
    // Connect external B inputs to top boundary
    

    for (genvar j = 0; j < 4; j++) begin : B_INPUTS

        assign b_pipe[0][j] =
            b_cols_in[j*DATA_WIDTH +: DATA_WIDTH];

        assign valid_b_pipe[0][j] = valid_b[j];

    end


    
    // Generate 4x4 processing elements
 

    for (genvar i = 0; i < 4; i++) begin : ROW

        for (genvar j = 0; j < 4; j++) begin : COL

            processing_element #(
                .DATA_WIDTH(DATA_WIDTH),
                .ACC_WIDTH(ACC_WIDTH)
            ) PE (

                .clk(clk),
                .rst(rst),
                .clear_acc(clear_acc),

                // Incoming A and B operands
                .a_in(a_pipe[i][j]),
                .b_in(b_pipe[i][j]),

                // Incoming validity
                .valid_a_in(valid_a_pipe[i][j]),
                .valid_b_in(valid_b_pipe[i][j]),

                // Forward A to the right
                .a_out(a_pipe[i][j+1]),

                // Forward B downward
                .b_out(b_pipe[i+1][j]),

                // Forward validity
                .valid_a_out(valid_a_pipe[i][j+1]),
                .valid_b_out(valid_b_pipe[i+1][j]),

                // Store this PE's accumulated result
                .acc(c_out[(i*4+j)*ACC_WIDTH +: ACC_WIDTH])

            );

        end

    end

endmodule
