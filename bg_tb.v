`timescale 1ns / 1ps

module bg_tb;

reg clk,rst;
wire tx_ena,rx_ena;

baud_rate_generator DUT(clk,rst,tx_ena,rx_ena);

initial begin
clk = 0;
rst = 1'b1;
end

always #10 clk = ~clk;

initial begin
$monitor("time = %t, count = %d",$time,DUT.count);
#20 rst = 0;
#1000 $finish;

end



endmodule
