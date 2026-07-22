`timescale 1ns/1ps

module synchronous_fifo_tb;

    parameter DATA_WIDTH = 8;
    parameter DEPTH      = 16;
    parameter ADDR_WIDTH = 4;

    reg clk;
    reg rst_n;
    reg wr_en;
    reg rd_en;
    reg [DATA_WIDTH-1:0] din;

    wire [DATA_WIDTH-1:0] dout;
    wire full;
    wire empty;
    wire [ADDR_WIDTH:0]   data_count;

    integer i;
    integer pass_count;
    integer fail_count;

    synchronous_fifo #(
        .DATA_WIDTH(DATA_WIDTH),
        .DEPTH     (DEPTH),
        .ADDR_WIDTH(ADDR_WIDTH)
    ) DUT (
        .clk       (clk),
        .rst_n     (rst_n),
        .wr_en     (wr_en),
        .rd_en     (rd_en),
        .din       (din),
        .dout      (dout),
        .full      (full),
        .empty     (empty),
        .data_count(data_count)
    );

    // 100 MHz clock
    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    task reset_fifo;
        begin
            rst_n = 1'b0;
            wr_en = 1'b0;
            rd_en = 1'b0;
            din   = {DATA_WIDTH{1'b0}};

            repeat (2) @(posedge clk);

            @(negedge clk);
            rst_n = 1'b1;
        end
    endtask

    task fifo_write;
        input [DATA_WIDTH-1:0] data_in;
        begin
            @(negedge clk);

            if (!full) begin
                wr_en = 1'b1;
                din   = data_in;

                @(negedge clk);
                wr_en = 1'b0;
            end
            else begin
                $display("WRITE BLOCKED: FIFO is full");
            end
        end
    endtask

    task fifo_read;
        input [DATA_WIDTH-1:0] expected_data;
        begin
            @(negedge clk);

            if (!empty) begin
                rd_en = 1'b1;

                @(posedge clk);
                #1;

                if (dout === expected_data) begin
                    pass_count = pass_count + 1;
                    $display(
                        "PASS: expected=%h actual=%h count=%0d",
                        expected_data,
                        dout,
                        data_count
                    );
                end
                else begin
                    fail_count = fail_count + 1;
                    $display(
                        "FAIL: expected=%h actual=%h count=%0d",
                        expected_data,
                        dout,
                        data_count
                    );
                end

                @(negedge clk);
                rd_en = 1'b0;
            end
            else begin
                fail_count = fail_count + 1;
                $display("READ BLOCKED: FIFO is empty");
            end
        end
    endtask

    initial begin
        pass_count = 0;
        fail_count = 0;

        reset_fifo();

        // Check reset state
        #1;
        if ((empty == 1'b1) &&
            (full == 1'b0) &&
            (data_count == 0)) begin
            pass_count = pass_count + 1;
            $display("PASS: reset state");
        end
        else begin
            fail_count = fail_count + 1;
            $display("FAIL: reset state");
        end

        // Test 1: write and read one value
        fifo_write(8'hA5);
        fifo_read(8'hA5);

        // Test 2: FIFO ordering
        fifo_write(8'h11);
        fifo_write(8'h22);
        fifo_write(8'h33);
        fifo_write(8'h44);

        fifo_read(8'h11);
        fifo_read(8'h22);
        fifo_read(8'h33);
        fifo_read(8'h44);

        // Test 3: simultaneous read and write
        fifo_write(8'h55);
        fifo_write(8'h66);

        @(negedge clk);
        wr_en = 1'b1;
        rd_en = 1'b1;
        din   = 8'h77;

        @(posedge clk);
        #1;

        if ((dout === 8'h55) && (data_count == 2)) begin
            pass_count = pass_count + 1;
            $display(
                "PASS: simultaneous read/write, dout=%h count=%0d",
                dout,
                data_count
            );
        end
        else begin
            fail_count = fail_count + 1;
            $display(
                "FAIL: simultaneous read/write, expected dout=55 count=2, actual dout=%h count=%0d",
                dout,
                data_count
            );
        end

        @(negedge clk);
        wr_en = 1'b0;
        rd_en = 1'b0;

        // Check remaining FIFO data
        fifo_read(8'h66);
        fifo_read(8'h77);

        // Test 4: fill FIFO
        for (i = 0; i < DEPTH; i = i + 1)
            fifo_write(i);

        #1;
        if ((full == 1'b1) && (data_count == DEPTH)) begin
            pass_count = pass_count + 1;
            $display("PASS: FIFO full");
        end
        else begin
            fail_count = fail_count + 1;
            $display("FAIL: FIFO full");
        end

        // Attempt to write while full
        fifo_write(8'hFF);

        // Read all data
        for (i = 0; i < DEPTH; i = i + 1)
            fifo_read(i);

        #1;
        if ((empty == 1'b1) && (data_count == 0)) begin
            pass_count = pass_count + 1;
            $display("PASS: FIFO empty");
        end
        else begin
            fail_count = fail_count + 1;
            $display("FAIL: FIFO empty");
        end

        // Final result
        $display("--------------------------------");
        $display("PASS COUNT = %0d", pass_count);
        $display("FAIL COUNT = %0d", fail_count);

        if (fail_count == 0)
            $display("ALL TESTS PASSED");
        else
            $display("TEST FAILED");

        $finish;
    end

    initial begin
        $monitor(
            "%0t | wr_en=%b rd_en=%b din=%h dout=%h full=%b empty=%b count=%0d",
            $time,
            wr_en,
            rd_en,
            din,
            dout,
            full,
            empty,
            data_count
        );
    end

endmodule