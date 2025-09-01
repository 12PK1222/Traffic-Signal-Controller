`timescale 1ns/1ps
`define TRUE 1'b1;
`define FALSE 1'b0;
//DELAYS 
`define G2YDELAY 3
`define Y2RDELAY 3
`define R2GDELAY 2
module signal_control(hwy,cntry,x,clk,rst);
input x,clk,rst;
output reg [1:0] hwy,cntry;
//states encoding 
parameter S0 =3'd0,//HWY:GREEN CNTRY:RED
          S1=3'd1,//HWY:YELLOW CNTRY:RED
          S2=3'd2,//HWY:RED CNTRY:RED
          S3=3'd3,//HWY:RED CNTRY:GREEN
          S4=3'd4;//HWY:RED CNTRY:YELLOW
reg [1:0] state,next_state;
//state define
parameter RED =2'd0,YELLOW=2'd1,GREEN=2'd2;
//state transition logic
always@(posedge clk or posedge rst) begin 
    if(rst) state<=0;
    else state<=next_state;
end
//next state logic as it is a moore machine 
always@(state) begin 
    hwy=GREEN;
    cntry=RED;
    case(state) 
      S0: begin 
        hwy=GREEN;
        cntry=RED;
      end
      S1:begin 
        hwy=YELLOW;
        cntry=RED;
      end
      S2:begin 
        hwy=RED;
        cntry=RED;
      end
      S3:begin 
        hwy=RED;
        cntry=GREEN;
      end
      S4:begin 
        hwy=RED;
        cntry=YELLOW;
      end

    endcase
end
//OUTPUT LOGIC
always@(state or x) begin 
    case(state)
    S0:next_state=(x==1)?S1:S0;
    S1:begin
        repeat(`G2YDELAY) @(posedge clk);
        next_state=S2;
    end
    S2:begin 
        repeat(`Y2RDELAY) @(posedge clk);
        next_state=S3;
    end
    S3:begin 
        if(x) next_state=S3;
        else begin 
            repeat(`R2GDELAY) @(posedge clk);
            next_state=S4;
        end
    end
    S4:begin 
        repeat(`G2YDELAY) @(posedge clk);
        next_state=S3;
    end
    default: next_state=S0;
    endcase
end
endmodule

  