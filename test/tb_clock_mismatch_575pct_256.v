
`timescale 1ns/1ps

module tb_clock_mismatch;

    // UART configuration
    localparam BIT_RATE = 11520;
    localparam CLK_HZ = 50000000;
    localparam RX_ACTUAL_HZ = 47125000;
    localparam PAYLOAD_BITS = 8;
    localparam STOP_BITS = 1;

    // Independent clocks
    reg tx_clk = 0;
    reg rx_clk = 0;
    reg resetn = 0;

    // Transmitter signals
    reg uart_tx_en = 0;
    reg [PAYLOAD_BITS-1:0] uart_tx_data = 0;

    wire uart_txd;
    wire uart_tx_busy;

    // Receiver signals
    wire uart_rx_valid;
    wire [PAYLOAD_BITS-1:0] uart_rx_data;

    always @(posedge rx_clk) begin
        if (rx_inst.fsm_state == 2 &&
            rx_inst.bit_counter == 7 &&
            rx_inst.cycle_counter >= 2165 &&
            rx_inst.cycle_counter <= 2175) begin

            $display("[FINAL BIT WINDOW] Time=%0t State=%0d Bit=%0d Counter=%0d RX=%b Sample=%b",
                     $time,
                     rx_inst.fsm_state,
                     rx_inst.bit_counter,
                     rx_inst.cycle_counter,
                     rx_inst.rxd_reg,
                     rx_inst.bit_sample);
            $display("[TX WINDOW] TX_State=%0d TX_Counter=%0d TX_Bit=%0d TX_Line=%b",
                     tx_inst.fsm_state,
                     tx_inst.cycle_counter,
                     tx_inst.bit_counter,
                     uart_txd);
        end
    end

    wire serial_line = uart_txd;

    // Clock generators
    always #10 tx_clk = ~tx_clk;

    always #(500000000.0 / RX_ACTUAL_HZ)
        rx_clk = ~rx_clk;

    // UART transmitter
    uart_tx #(
        .BIT_RATE(BIT_RATE),
        .CLK_HZ(CLK_HZ),
        .PAYLOAD_BITS(PAYLOAD_BITS),
        .STOP_BITS(STOP_BITS)
    ) tx_inst (
        .clk(tx_clk),
        .resetn(resetn),
        .uart_txd(uart_txd),
        .uart_tx_busy(uart_tx_busy),
        .uart_tx_en(uart_tx_en),
        .uart_tx_data(uart_tx_data)
    );

    // UART receiver
    uart_rx #(
        .BIT_RATE(BIT_RATE),
        .CLK_HZ(CLK_HZ),
        .PAYLOAD_BITS(PAYLOAD_BITS),
        .STOP_BITS(STOP_BITS)
    ) rx_inst (
        .clk(rx_clk),
        .resetn(resetn),
        .uart_rxd(serial_line),
        .uart_rx_en(1'b1),
        .uart_rx_valid(uart_rx_valid),
        .uart_rx_data(uart_rx_data),
        .uart_rx_break()
    );

    // Test variables
    integer i;
    integer pass_count = 0;
    integer fail_count = 0;
    integer timeout_count = 0;
    integer received_event;

    reg [7:0] test_data [0:255];

    initial begin

        // Generate all 256 possible byte values
        for (i = 0; i < 256; i = i + 1) begin
            test_data[i] = i;
        end

        // Reset
        #100;
        resetn = 1;

        repeat (5) @(negedge tx_clk);

        // Send all 256 bytes
        for (i = 0; i < 256; i = i + 1) begin

            received_event = 0;

            // Start transmission
            uart_tx_data = test_data[i];
            uart_tx_en = 1;

            @(negedge tx_clk);
            uart_tx_en = 0;

            // Wait for receiver-valid pulse or timeout
            fork
                begin
                    @(posedge uart_rx_valid);
                    #1;
                    received_event = 1;
                end

                begin
                    #1500000;
                end
            join_any

            disable fork;

            // Check received byte
            if (received_event) begin

                if (uart_rx_data === test_data[i]) begin
                    pass_count = pass_count + 1;
                end
                else begin
                    $display(
                        "[FAIL] Byte %0d: Expected=%02h Received=%02h",
                        i,
                        test_data[i],
                        uart_rx_data
                    );
                    fail_count = fail_count + 1;
                end

            end
            else begin
                $display(
                    "[TIMEOUT] Byte %0d: Expected=%02h",
                    i,
                    test_data[i]
                );
                timeout_count = timeout_count + 1;
            end

            // Wait until transmitter is idle
            wait (!uart_tx_busy);

            // Small gap before next frame
            repeat (2) @(negedge tx_clk);

        end

        // Final results
        $display("");
        $display("======================================");
        $display("UART CLOCK MISMATCH TEST SUMMARY");
        $display("TX clock: %0d Hz", CLK_HZ);
        $display("RX clock: %0d Hz", RX_ACTUAL_HZ);
        $display("Baud rate: %0d", BIT_RATE);
        $display("Total bytes: 256");
        $display("Passed: %0d", pass_count);
        $display("Failed: %0d", fail_count);
        $display("Timeouts: %0d", timeout_count);
        $display("======================================");

        $finish;
    end

    // Overall simulation timeout
    initial begin
        #600000000;
        $display("[FATAL] Overall simulation timeout.");
        $finish;
    end

endmodule
