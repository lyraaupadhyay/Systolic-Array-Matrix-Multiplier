module systolic_array_2x2 #(
    parameter int DATA_WIDTH = 8,
    parameter int ACC_WIDTH  = 20
)(
    input  logic clk,
    input  logic rst,
    input  logic clear_acc,

    // A matrix input streams: one stream per row
    input  logic [DATA_WIDTH-1:0] a_row0_in,
    input  logic [DATA_WIDTH-1:0] a_row1_in,

    input  logic valid_a_row0,
    input  logic valid_a_row1,

    // B matrix input streams: one stream per column
    input  logic [DATA_WIDTH-1:0] b_col0_in,
    input  logic [DATA_WIDTH-1:0] b_col1_in,

    input  logic valid_b_col0,
    input  logic valid_b_col1,

    // Matrix multiplication outputs
    output logic [ACC_WIDTH-1:0] c00,
    output logic [ACC_WIDTH-1:0] c01,
    output logic [ACC_WIDTH-1:0] c10,
    output logic [ACC_WIDTH-1:0] c11
);

    // Internal operand connections
    logic [DATA_WIDTH-1:0] a00_to_01;
    logic [DATA_WIDTH-1:0] a10_to_11;

    logic [DATA_WIDTH-1:0] b00_to_10;
    logic [DATA_WIDTH-1:0] b01_to_11;

    // Internal valid connections
    logic valid_a00_to_01;
    logic valid_a10_to_11;

    logic valid_b00_to_10;
    logic valid_b01_to_11;


    
    // PE (0,0): Top-left processing element
    

    processing_element #(
        .DATA_WIDTH(DATA_WIDTH),
        .ACC_WIDTH(ACC_WIDTH)
    ) PE00 (
        .clk(clk),
        .rst(rst),
        .clear_acc(clear_acc),

        .a_in(a_row0_in),
        .b_in(b_col0_in),

        .valid_a_in(valid_a_row0),
        .valid_b_in(valid_b_col0),

        .a_out(a00_to_01),
        .b_out(b00_to_10),

        .valid_a_out(valid_a00_to_01),
        .valid_b_out(valid_b00_to_10),

        .acc(c00)
    );


    
    // PE (0,1): Top-right processing element
    

    processing_element #(
        .DATA_WIDTH(DATA_WIDTH),
        .ACC_WIDTH(ACC_WIDTH)
    ) PE01 (
        .clk(clk),
        .rst(rst),
        .clear_acc(clear_acc),

        .a_in(a00_to_01),
        .b_in(b_col1_in),

        .valid_a_in(valid_a00_to_01),
        .valid_b_in(valid_b_col1),

        .a_out(),
        .b_out(b01_to_11),

        .valid_a_out(),
        .valid_b_out(valid_b01_to_11),

        .acc(c01)
    );


    
    // PE (1,0): Bottom-left processing element
    

    processing_element #(
        .DATA_WIDTH(DATA_WIDTH),
        .ACC_WIDTH(ACC_WIDTH)
    ) PE10 (
        .clk(clk),
        .rst(rst),
        .clear_acc(clear_acc),

        .a_in(a_row1_in),
        .b_in(b00_to_10),

        .valid_a_in(valid_a_row1),
        .valid_b_in(valid_b00_to_10),

        .a_out(a10_to_11),
        .b_out(),

        .valid_a_out(valid_a10_to_11),
        .valid_b_out(),

        .acc(c10)
    );


    
    // PE (1,1): Bottom-right processing element
    

    processing_element #(
        .DATA_WIDTH(DATA_WIDTH),
        .ACC_WIDTH(ACC_WIDTH)
    ) PE11 (
        .clk(clk),
        .rst(rst),
        .clear_acc(clear_acc),

        .a_in(a10_to_11),
        .b_in(b01_to_11),

        .valid_a_in(valid_a10_to_11),
        .valid_b_in(valid_b01_to_11),

        .a_out(),
        .b_out(),

        .valid_a_out(),
        .valid_b_out(),

        .acc(c11)
    );