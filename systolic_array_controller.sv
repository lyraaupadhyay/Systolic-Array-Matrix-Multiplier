module systolic_array_controller #(
    parameter int DATA_WIDTH = 8,
    parameter int ACC_WIDTH  = 20
)(
    input  logic clk,
    input  logic rst,
    input  logic start,

    // Flattened 4x4 input matrices
    input  logic [16*DATA_WIDTH-1:0] matrix_a,
    input  logic [16*DATA_WIDTH-1:0] matrix_b,

    // Flattened 4x4 output matrix
    output logic [16*ACC_WIDTH-1:0] c_out,

    output logic busy,
    output logic done
);

    // FSM states
    typedef enum logic [2:0] {
        IDLE,
        CLEAR,
        FEED,
        DRAIN,
        DONE
    } state_t;

    state_t state;

    // Stored input matrices
    logic [16*DATA_WIDTH-1:0] matrix_a_reg;
    logic [16*DATA_WIDTH-1:0] matrix_b_reg;

    // Counters
    logic [3:0] feed_count;
    logic [1:0] drain_count;

    // Connections to systolic array
    logic clear_acc;

    logic [4*DATA_WIDTH-1:0] a_rows_in;
    logic [4*DATA_WIDTH-1:0] b_cols_in;

    logic [3:0] valid_a;
    logic [3:0] valid_b;

    integer i, j, k;

    
    // FSM: Sequential logic
    

    always_ff @(posedge clk) begin

        if (rst) begin
            state         <= IDLE;
            feed_count    <= 0;
            drain_count   <= 0;
            matrix_a_reg  <= 0;
            matrix_b_reg  <= 0;
        end

        else begin

            case (state)

                // Wait for start
                IDLE: begin
                    if (start) begin
                        matrix_a_reg <= matrix_a;
                        matrix_b_reg <= matrix_b;

                        state <= CLEAR;
                    end
                end

                // Clear all PE accumulators
                CLEAR: begin
                    feed_count  <= 0;
                    drain_count <= 0;

                    state <= FEED;
                end

                // Inject skewed matrix operands
                FEED: begin

                    if (feed_count == 6) begin
                        drain_count <= 0;
                        state <= DRAIN;
                    end

                    else begin
                        feed_count <= feed_count + 1;
                    end

                end

                // Wait for final operands to propagate
                DRAIN: begin

                    if (drain_count == 2) begin
                        state <= DONE;
                    end

                    else begin
                        drain_count <= drain_count + 1;
                    end

                end

                // Completion indication
                DONE: begin
                    state <= IDLE;
                end

                default: begin
                    state <= IDLE;
                end

            endcase

        end

    end

    
    // FSM: Combinational control outputs
  

    always_comb begin

        clear_acc = 0;
        busy = 1;
        done = 0;

        case (state)

            IDLE: begin
                busy = 0;
            end

            CLEAR: begin
                clear_acc = 1;
            end

            FEED: begin
                busy = 1;
            end

            DRAIN: begin
                busy = 1;
            end

            DONE: begin
                busy = 0;
                done = 1;
            end

            default: begin
                busy = 0;
            end

        endcase

    end

    
    // Input skew generation
   

    always_comb begin

        a_rows_in = '0;
        b_cols_in = '0;

        valid_a = '0;
        valid_b = '0;

        if (state == FEED) begin

            // A matrix: row-wise input streams
            for (i = 0; i < 4; i = i + 1) begin

                k = feed_count - i;

                if (k >= 0 && k < 4) begin

                    a_rows_in[i*DATA_WIDTH +: DATA_WIDTH]
                        = matrix_a_reg[(i*4+k)*DATA_WIDTH
                                       +: DATA_WIDTH];

                    valid_a[i] = 1'b1;

                end

            end

            // B matrix: column-wise input streams
            for (j = 0; j < 4; j = j + 1) begin

                k = feed_count - j;

                if (k >= 0 && k < 4) begin

                    b_cols_in[j*DATA_WIDTH +: DATA_WIDTH]
                        = matrix_b_reg[(k*4+j)*DATA_WIDTH
                                       +: DATA_WIDTH];

                    valid_b[j] = 1'b1;

                end

            end

        end

    end

    
    // 4x4 Systolic Array
    

    systolic_array_4x4 #(
        .DATA_WIDTH(DATA_WIDTH),
        .ACC_WIDTH(ACC_WIDTH)
    ) ARRAY_DUT (

        .clk(clk),
        .rst(rst),
        .clear_acc(clear_acc),

        .a_rows_in(a_rows_in),
        .valid_a(valid_a),

        .b_cols_in(b_cols_in),
        .valid_b(valid_b),

        .c_out(c_out)

    );

endmodule
