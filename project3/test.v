`timescale 1ns/1ps

`include "top.v"

module test;
	reg clk, rst;
	integer i;

	top top1(clk, rst);

	initial begin
		$dumpfile("mips.vcd");
		$dumpvars(0, test);
		for(i = 0; i < 32; i = i + 1) 
			$dumpvars(0, top1.mips1.GPR1.regs[i]);
		for(i = 0; i < 16; i = i + 1)
			$dumpvars(0, top1.mips1.dm1.dm[i]);
		
		$dumpvars(0, top1.mips1.CP01.prid);
		$dumpvars(0, top1.mips1.CP01.sr_intaddr);
		$dumpvars(0, top1.mips1.CP01.sr_exl);
		$dumpvars(0, top1.mips1.CP01.sr_ie);
		$dumpvars(0, top1.mips1.CP01.cause_ip);
		
		$dumpvars(0, top1.timer1.Count);
		$dumpvars(0, top1.timer1.PreSet);
		$dumpvars(0, top1.timer1.Ctrl);
		
		rst = 0;
		#200 rst = 1;
		#200 rst = 0;
		
		$readmemh("1.txt", top1.mips1.im1.im, 13'h1000, 13'h1fff);
		$readmemh("2.txt", top1.mips1.im1.im, 13'h0180, 13'h0fff);
	end

	initial begin
		#400 clk = 0;
		for(i = 0; i < 100000; i = i + 1) begin
			#200 clk = ~clk;
		end
	end
	
endmodule