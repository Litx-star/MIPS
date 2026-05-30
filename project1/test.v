`timescale 1ns/1ps

`include "PC.v"
`include "NPC.v"
`include "im.v"
`include "Ctrl.v"
`include "GPR.v"
`include "Ext.v"
`include "ALU.v"
`include "dm.v"
`include "mips.v"

module test;
	reg clk, rst;
	integer i;

	mips mps(clk, rst);
	//PC p(NPC, clk, rst, PCo);

	initial begin
		$dumpfile("mips.vcd");
		$dumpvars(0, test);
		for(i = 0; i < 32; i = i + 1) 
			$dumpvars(0, mps.GPR1.regs[i]);
		for(i = 0; i < 16; i = i + 1)
			$dumpvars(0, mps.dm1.dm[i]);
		rst = 0;
		#1000 rst = 1;
		#1000 rst = 0;
		$readmemh("p1-test.txt", mps.im1.im);
	end


	initial begin
		#1000 clk = 0;
		for(i = 0; i < 1000; i = i + 1) begin
			#500 clk = ~clk;
		end
	end
	
endmodule