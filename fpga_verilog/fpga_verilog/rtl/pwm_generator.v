// =============================================================================
// pwm_generator.v
// 8-bit resolution PWM generator for DC motor control
// Clock: 50 MHz (DE1-SoC onboard oscillator)
// PWM frequency: configurable via parameter (default 1 kHz)
// =============================================================================

module pwm_generator #(
    parameter CLK_FREQ   = 50_000_000,   // 50 MHz
    parameter PWM_FREQ   = 1_000,        // 1 kHz
    parameter RESOLUTION = 8             // bit width of duty cycle
)(
    input  wire                  clk,
    input  wire                  rst_n,
    input  wire [RESOLUTION-1:0] duty_cycle,  // 0 = 0%, 255 = 100%
    output reg                   pwm_out
);

    // Counter width needed to divide 50 MHz to PWM resolution
    localparam PERIOD = CLK_FREQ / PWM_FREQ;          // = 50 000 counts
    localparam CNT_W  = $clog2(PERIOD);

    reg [CNT_W-1:0] counter;

    // Threshold: scale duty_cycle to full period
    wire [CNT_W-1:0] threshold = (duty_cycle * PERIOD) >> RESOLUTION;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            counter <= 0;
            pwm_out <= 0;
        end else begin
            if (counter >= PERIOD - 1)
                counter <= 0;
            else
                counter <= counter + 1;

            pwm_out <= (counter < threshold) ? 1'b1 : 1'b0;
        end
    end

endmodule
