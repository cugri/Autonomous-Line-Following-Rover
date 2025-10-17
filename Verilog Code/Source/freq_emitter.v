module freq_emitter (
    input wire clk,                  // 100 MHz clock
    input wire [1:0] select_freq,    // 2-bit selector: 1=1kHz, 2=2kHz, 3=3kHz
    output reg signal_out            // Square wave output
);

    // Constants for half-periods in clock cycles (100 MHz clock)
    localparam HALF_PERIOD_1KHZ = 50_000;   // 100,000 cycles per period → 50,000 half
    localparam HALF_PERIOD_2KHZ = 25_000;
    localparam HALF_PERIOD_3KHZ = 16_666;

    reg [16:0] counter = 0;   // Enough to count up to 50,000
    reg [16:0] toggle_limit = 0;

    always @(posedge clk) begin
        case (select_freq)
            2'd1: toggle_limit <= HALF_PERIOD_1KHZ;
            2'd2: toggle_limit <= HALF_PERIOD_2KHZ;
            2'd3: toggle_limit <= HALF_PERIOD_3KHZ;
            default: toggle_limit <= 0;
        endcase

        if (toggle_limit > 0) begin
            if (counter >= toggle_limit) begin
                counter <= 0;
                signal_out <= ~signal_out;  // Toggle output
            end else begin
                counter <= counter + 1;
            end
        end else begin
            signal_out <= 0;     // No output unless 1, 2, or 3 selected
            counter <= 0;
        end
    end

endmodule
