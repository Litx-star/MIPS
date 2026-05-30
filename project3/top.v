`include "division.v"
`include "mips.v"
`include "bridge.v"
`include "timer.v"

module top(
	input clk, rst
);

wire [31:0]Pr_rd, Pr_wd, Pr_addr, dev0_rd, dev_wd;
wire [5:0]HWInt;
wire [4:0]dev_addr;
wire clkl, dev0w, dev2w, ISR, devw;

reg [31:0]dev1, dev2; //1输入 2输出

integer i;
parameter n = 5;

initial begin
	dev1 = 32'b0;
	i = n;
end
	
division division1(clk, rst, clkl);
mips mips1(Pr_rd, HWInt, clk, rst, clkl, Pr_addr, Pr_wd, devw);
bridge bridge1(Pr_addr, Pr_wd, dev0_rd, dev1, devw, ISR, Pr_rd, dev_wd, dev_addr, HWInt, dev0w, dev2w);
timer timer1(dev_wd, dev_addr[3:2], clkl, rst, dev0w, dev0_rd, ISR);//ISR计时器生成的中断信号

always@(posedge clkl, posedge rst) begin
	dev2 <= rst ? 32'b0: dev2w? dev_wd: dev2;
end

always@(posedge clkl, posedge rst) begin
	if(i) 
		i <= i - 1;
	else begin
		dev1 <= dev1 + 1;
		i <= n;
	end
end

endmodule