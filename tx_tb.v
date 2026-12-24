`timescale 1ns / 1ps

module tx_tb;

reg clk,rst,wr,tx_ena;
reg [7:0] data = 8'b10101111;
wire TX;

transmitter DUT(clk,rst,wr,tx_ena,data,TX);

initial begin
    rst = 1'b1;
    clk = 0;
    wr = 0;
    tx_ena =0;
    end
always #10 clk = ~clk;

initial begin
#10 wr = 1'b1; rst = 0;

#20 tx_ena = 1;
#300 wr = 0; tx_ena = 0;
#20 $finish;

end







endmodule
