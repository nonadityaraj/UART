`timescale 1ns/1ps

module transmitter(
    input clk,rst,wr,tx_ena,
    input [7:0] data_in,
    output reg TX);
    
    parameter IDLE = 0,
            START = 1,
            DATA = 2,
            STOP = 3;
    reg [1:0] state = IDLE;
    reg [2:0] index = 3'b000;
    reg [7:0] temp;

    
    
    always @(posedge clk) begin
    if (rst) begin
        state <= IDLE;
        TX    <= 1'b1;
        temp  <= 0;
        index <= 0;
    end else begin
        case(state)
            IDLE:begin
                if(wr && tx_ena) begin
                    TX<=1'b1;
                    state<=START;
                    temp<=data_in;
                    index<=0;
                 end
                 end
             START: begin   
                    if(wr && tx_ena) begin
                        TX<=1'b0;
                        state<=DATA;
                    end 
                    end
              DATA: begin
                if (wr && tx_ena) begin
                    TX <= temp[index];
                    if (index == 3'b111)
                        state<=STOP;
                    else 
                        index<= index+1;
                    end
                    
                end
                STOP: begin
                    if (tx_ena) begin
                    TX<=1'b1;
                    state<=IDLE;
                    end
                  end
                 endcase
            end
            end
            
    
endmodule