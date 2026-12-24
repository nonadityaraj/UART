`timescale 1ns / 1ps

module tb_uart_top;
    reg clk = 0, rst = 1, wr = 0;
    reg [7:0] data_in = 0;
    wire done;
    wire [7:0] data_out;

    uart_top dut(.clk(clk), .rst(rst), .wr(wr), .data_in(data_in),
                 .done(done), .data_out(data_out));

    always #10 clk = ~clk;           // 50Hz

    task send(input [7:0] b);
        begin
            @(negedge clk);
            data_in = b;
            wr = 1;
            @(posedge done);        // wait for the receiver
            @(negedge clk);
            wr = 0;
            if (data_out === b) $display("PASS: sent %h, got %h", b, data_out);
            else                $display("FAIL: sent %h, got %h", b, data_out);
            #300000;                // let the stop bit finish
        end
    endtask

    initial begin
        repeat (5) @(negedge clk);
        rst = 0;

        send(8'h41);
        send(8'h55);
        send(8'hA3);
        $finish;
    end

    initial begin                   // stops the simulation if done never comes
        #20000000;
        $display("TIMEOUT: done never went HIGH");
        $finish;
    end
endmodule