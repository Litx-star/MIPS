module dm_1k(
	input [9:0]addr, 
	input [31:0]din, 
	input we, clk, rst,
	output [31:0]dout
);

reg [7:0]dm[1023:0];

integer i;

//initial 
//	for (i = 0; i < 1024; i = i + 1)
//		dm[i] = 7'b0;

always@(posedge clk, posedge rst)
begin
	if(rst)
		for (i = 0; i < 1024; i = i + 1)
			dm[i] <= 7'b0;
	else if(we)
		{dm[addr + 3], dm[addr + 2], dm[addr + 1], dm[addr + 0]} <= din;
end

assign dout = we ? 32'bx : {dm[addr + 3], dm[addr + 2], dm[addr + 1], dm[addr]};

endmodule