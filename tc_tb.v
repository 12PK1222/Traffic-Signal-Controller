`timescale 1ns/1ps
`include "signal_control.v"
module tc_tb;
reg clk,rst,car_on_cntry;
wire[1:0] hw_sig,cntry_sig;
signal_control uut(hw_sig,cntry_sig,car_on_cntry,clk,rst);
initial begin
    $monitor($time,"| HWY: %b | CNTRY: %b | CAR_ON_CNTRYRD:%b",hw_sig,cntry_sig,car_on_cntry);
end
initial begin
    clk=0;
    forever #5 clk=~clk;
end
initial begin
    rst=1;
    repeat(5) @(negedge clk);
    rst=0;
end
initial begin
    car_on_cntry = 0; // Start with no cars
    repeat(20) @(negedge clk); // Wait in S0

    car_on_cntry = 1; // Cars arrive on country road
    // Wait LONG ENOUGH for state machine to reach S3 (Country Green)
    // Let's wait for 20 clock cycles to be safe
    repeat(20) @(negedge clk);

    car_on_cntry = 0; // Cars have gone, sensor clears
    // Wait LONG ENOUGH for state machine to go S3 -> S4 -> S0
    // Let's wait for another 20 clock cycles
    repeat(20) @(negedge clk);

    #100 $finish; // Short delay before finishing
end
initial begin
    $dumpfile("signal_control.vcd");
    $dumpvars(0,tc_tb);
end
endmodule