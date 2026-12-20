`timescale 1ns/1ps

module sync_fifo_tb;

    localparam DEPTH = 8;
    localparam WIDTH = 16;

    reg clk = 0;
    reg rst_n = 0;
    reg wr_en = 0;
    reg rd_en = 0;
    reg [WIDTH-1:0] din = 0;

    wire [WIDTH-1:0] dout;
    wire full, empty;

    sync_fifo #(
        .DATA_WIDTH(WIDTH),
        .DEPTH(DEPTH)
    ) dut (
        .clk(clk),
        .rst_n(rst_n),
        .wr_en(wr_en),
        .rd_en(rd_en),
        .din(din),
        .dout(dout),
        .full(full),
        .empty(empty)
    );

    always #10 clk = ~clk;

    // Reference model for verification
    reg [WIDTH-1:0] model [0:DEPTH-1];
    reg [WIDTH-1:0] expected_dout = 0;

    integer used = 0;
    integer checks = 0;
    integer i;

    task automatic tick(
        input bit w,
        input bit r,
        input [WIDTH-1:0] data
    );
        bit accept_write;
        bit accept_read;
        integer j;

        begin
            @(negedge clk);

            wr_en = w;
            rd_en = r;
            din = data;

            accept_write = w && (used < DEPTH);
            accept_read = r && (used > 0);

            @(posedge clk);

            if (accept_read) begin
                expected_dout = model[0];

                for (j = 0; j < used-1; j = j+1)
                    model[j] = model[j+1];

                used = used - 1;
            end

            if (accept_write) begin
                model[used] = data;
                used = used + 1;
            end

            #1;

            if (dout !== expected_dout)
                $fatal(1, "FIFO data mismatch");

            if (full !== (used == DEPTH))
                $fatal(1, "FULL flag mismatch");

            if (empty !== (used == 0))
                $fatal(1, "EMPTY flag mismatch");

            checks = checks + 1;
        end
    endtask

    initial begin
        $dumpfile("fifo.vcd");
        $dumpvars(0, sync_fifo_tb);

        repeat (2) @(posedge clk);
        @(negedge clk);
        rst_n = 1;

        // Empty FIFO: attempt invalid read
        tick(0, 1, 0);

        // Fill FIFO, including zero-valued data
        for (i = 0; i < DEPTH; i = i+1)
            tick(1, 0, i);

        // Overflow attempt
        tick(1, 0, 16'hFFFF);

        // Simultaneous operations at full
        tick(1, 1, 16'hAAAA);

        // Drain FIFO
        for (i = 0; i < DEPTH; i = i+1)
            tick(0, 1, 0);

        // Simultaneous operations at empty
        tick(1, 1, 16'h1234);


        // Reset while FIFO traffic is active
        @(negedge clk);
        rst_n = 0;
        wr_en = 1;
        rd_en = 1;
        din = 16'hBEEF;

        @(posedge clk);
        #1;

        used = 0;
        expected_dout = 0;

        if (empty !== 1'b1 || full !== 1'b0 ||
            dout !== 16'h0000)
            $fatal(1, "Reset stress test failed");

        @(negedge clk);
        rst_n = 1;
        wr_en = 0;
        rd_en = 0;

        tick(0, 1, 0);
        tick(1, 0, 16'hCAFE);
        tick(0, 1, 0);

        $display("Reset stress test passed");

        // Randomized verification
        repeat (500)
            tick($urandom_range(0,1),
                 $urandom_range(0,1),
                 $urandom);

        // Drain remaining entries
        repeat (DEPTH)
            tick(0, 1, 0);

        $display("PASS: %0d FIFO cycles verified", checks);
        $finish;
    end

endmodule
