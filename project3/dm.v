module dm_12k(
	input [13:0]addr, 
	input [31:0]din, 
	input we, clk, rst, bytesel, 
	output [31:0]dout
);

reg [7:0]dm[12287:0];

integer i;

always@(posedge clk, posedge rst)
begin
	if(rst) 
		for (i = 0; i < 1024; i = i + 1)
			dm[i] <= 7'b0;
	else if(we) begin
		if(bytesel) begin
			case(addr[1:0])
				2'b00: dm[addr] <= din[7:0];
				2'b01: dm[addr] <= din[7:0];
				2'b10: dm[addr] <= din[7:0];
				2'b11: dm[addr] <= din[7:0];
				default: {dm[addr + 3], dm[addr + 2], dm[addr + 1], dm[addr]} <= din;
			endcase
		end
		else
			{dm[addr + 3], dm[addr + 2], dm[addr + 1], dm[addr]} <= din;
	end
end

assign dout = we ? 32'bx : bytesel ? 
	(addr[1:0] == 2'b00) ? {{24{dm[addr][7]}}, dm[addr]}: 
	(addr[1:0] == 2'b01) ? {{24{dm[addr][7]}}, dm[addr]} : 
	(addr[1:0] == 2'b10) ? {{24{dm[addr][7]}}, dm[addr]} : 
	(addr[1:0] == 2'b11) ? {{24{dm[addr][7]}}, dm[addr]} : 
	{dm[addr + 3], dm[addr + 2], dm[addr + 1], dm[addr]} : 
	{dm[addr + 3], dm[addr + 2], dm[addr + 1], dm[addr]} ;

endmodule