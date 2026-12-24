`timescale 1ns / 1ps

module uart_top(
    input clk,rst,wr,
    input [7:0] data_in,
    output  done,
    output [7:0] data_out
    );
  
  wire tx_ena;
  wire rx_ena;
  wire temp_tx;
  baud_rate_generator D1(clk,rst,tx_ena,rx_ena);
  transmitter D2(clk,rst,wr,tx_ena,data_in,temp_tx);
  reciever D3(clk,rst,rx_ena,temp_tx,data_out,done);
  
    
    
endmodule
