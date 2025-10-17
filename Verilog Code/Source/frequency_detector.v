module frequency_detector (
    input wire clk,         // 100 MHz clock
    input wire signal_in,   // Incoming square wave signal
    output reg [2:0]signal,
    output reg LED1,
    output reg LED2,   
    output reg LED3  
   
);

    reg prev_signal;
    reg [31:0] pulse_count;
    reg [31:0] time_counter;

    localparam TIME_WINDOW = 10_000_000; // 100ms window (100MHz * 0.1s)

    // Initialize registers
    initial begin
        prev_signal = 0;
        pulse_count = 0;
        time_counter = 0;
        LED1<=0;
        LED2<=0;
        LED3<=0;
        signal=3'b000;
    end

    always @(posedge clk) begin
        prev_signal <= signal_in;  // Store previous state (updated at the end of the cycle)

        // Detect rising edge of signal_in
        if (signal_in && ~prev_signal) 
            pulse_count <= pulse_count + 1;

        // Increment time counter
        time_counter <= time_counter + 1;

        // After TIME_WINDOW, determine frequency
        if (time_counter >= TIME_WINDOW) begin
            time_counter <= 0;  // Reset time window
          
            // Determine which frequency is detected and update LEDs
            if (pulse_count >= 95 && pulse_count <= 105) begin // 1 kHz (100 pulses in 100ms)
                signal <= 3'b100;
                LED1<=1;
                LED2<=0;
                LED3<=0;
                
            end 
            else if (pulse_count >= 195 && pulse_count <= 205) begin // 2 kHz (200 pulses)
                signal <= 3'b010;
                LED1<=0;
                LED2<=1;
                LED3<=0;
            end 
            else if (pulse_count >= 295 && pulse_count <= 305) begin // 3 kHz (300 pulses)
                signal <= 3'b001;
                LED1<=0;
                LED2<=0;
                LED3<=1;
            end 
            else begin
                // No valid frequency detected, turn off all LEDs
                signal=3'b000;
            end

            pulse_count <= 0; // Reset pulse counter
        end
    end

endmodule
