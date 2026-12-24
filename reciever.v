`timescale 1ns/1ps


module reciever(
    input clk,rst,rx_ena,RX,
    output reg [7:0] data,
    output reg rx_done

    );
    
    parameter IDLE =0,
              START = 1,
              DATA = 2,
              STOP = 3;
              
     reg [1:0] state = IDLE;
     reg [2:0] index = 3'b000;
     reg[3:0] sample = 4'b0000;
     reg [7:0] temp = 8'b0;
        
    
    always@(posedge clk) begin
    if (rst) begin
            state<=IDLE;
            rx_done <=0;
        end else begin
        case(state)
            IDLE:begin
                rx_done<=0;
                if(RX == 1'b0)
                    state<=START;
                else
                    state<=IDLE;
               end
            START: begin  
                if (rx_ena) begin
                    sample<= sample+1;
                    if (sample == 4'b1111) begin
                        state<= DATA;
                        sample<= 4'b0;
                       end 
                     end
                end
            DATA: begin
                if(rx_ena) begin
                    sample<=sample+1;
                    if(sample == 4'b1111 && index== 3'b111)
                        state<= STOP;
                    if(sample== 4'b1000)
                        temp[index] <= RX;
                    if(sample == 4'b1111)
                        index<=index+1;
                end
                end
             STOP: begin
                if (rx_ena) begin
                    sample <= sample+1;
                    if (sample == 4'b1000) begin
                        data    <= temp;
                        rx_done <= 1'b1;
                        state   <= IDLE;
                        sample  <= 0;
                    end
                end
end
                
                endcase
                end
    
    end
    
    endmodule
    