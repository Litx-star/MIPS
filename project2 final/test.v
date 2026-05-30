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

	initial begin
		$dumpfile("mips.vcd");
		$dumpvars(0, test);
		for(i = 0; i < 32; i = i + 1) 
			$dumpvars(0, mps.GPR1.regs[i]);
		for(i = 0; i < 12; i = i + 1)
			$dumpvars(0, mps.dm1.dm[i]);
		rst = 0;
		#200 rst = 1;
		#200 rst = 0;
		$readmemh("p2-test.txt", mps.im1.im);
	end

	initial begin
		#400 clk = 0;
		for(i = 0; i < 2000; i = i + 1) begin
			#200 clk = ~clk;
		end
	end
	
endmodule