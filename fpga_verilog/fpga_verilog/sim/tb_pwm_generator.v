// =============================================================================
// tb_pwm_generator.v  — ModelSim testbench
// Verifies PWM duty cycle output for 0%, 50%, and 100% settings
// =============================================================================
`timescale 1ns/1ps

module tb_pwm_generator;

    // DUT signals
    reg        clk, rst_n;
    reg  [7:0] duty_cycle;
    wire       pwm_out;

    // Use small period for simulation speed
    pwm_generator #(
        .CLK_FREQ  (100),
        .PWM_FREQ  (1),
        .RESOLUTION(8)
    ) dut (
        .clk       (clk),
        .rst_n     (rst_n),
        .duty_cycle(duty_cycle),
        .pwm_out   (pwm_out)
    );

    // 10 ns clock
    initial clk = 0;
    always #5 clk = ~clk;

    integer high_count, total_count, i;

    task measure_duty;
        input [7:0] dc;
        input [7:0] expected_pct;
        begin
            duty_cycle  = dc;
            high_count  = 0;
            total_count = 200;   // 2 full PWM periods
            for (i = 0; i < total_count; i = i + 1) begin
                @(posedge clk);
                if (pwm_out) high_count = high_count + 1;
            end
            $display("duty_cycle=%0d  high%%=%0d  expected~%0d%%",
                     dc, (high_count * 100) / total_count, expected_pct);
        end
    endtask

    initial begin
        rst_n = 0; duty_cycle = 0;
        #20 rst_n = 1;

        measure_duty(8'd0,   0);     // 0%
        measure_duty(8'd128, 50);    // ~50%
        measure_duty(8'd255, 100);   // ~100%

        $display("TB complete.");
        $finish;
    end

endmodule
