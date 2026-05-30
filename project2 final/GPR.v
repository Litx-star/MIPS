module GPR(
	input [4:0]ra, rb, rw, 
	input clk, rst, w_En, 
	input [31:0]wdata, 
	output [31:0]outA, outB
);

reg [31:0]regs[31:0];

integer i;

always @ (posedge clk, posedge rst)
begin
	if(rst) begin
		for (i = 0; i < 28; i = i + 1)
			regs[i] <= 32'b0;
		regs[28] <= 32'h00001800;
		regs[29] <= 32'h00002ffe;
		regs[30] <= 32'b0;
		regs[31] <= 32'b0;
	end
	else if(w_En && rw)
		regs[rw] <= wdata;
end

assign outA = regs[ra];
assign outB = regs[rb];

endmodule