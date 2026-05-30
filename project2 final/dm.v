module dm_1k(
	input [31:0]addr, din, 
	input we, clk, rst, bytesel, 
	output [31:0]dout
);

reg [7:0]dm[1023:0];

integer i;

always@(posedge clk, posedge rst)
begin
	if(rst) 
		for (i = 0; i < 1024; i = i + 1)
			dm[i] <= 7'b0;
	else if(we) begin
		if(bytesel) begin
			case(addr[1:0])
				2'b00: dm[addr[9:0]] <= din[7:0];
				2'b01: dm[addr[9:0]] <= din[7:0];
				2'b10: dm[addr[9:0]] <= din[7:0];
				2'b11: dm[addr[9:0]] <= din[7:0];
				default: {dm[addr[9:0] + 3], dm[addr[9:0] + 2], dm[addr[9:0] + 1], dm[addr[9:0]]} <= din;
			endcase
		end
		else
			{dm[addr[9:0] + 3], dm[addr[9:0] + 2], dm[addr[9:0] + 1], dm[addr[9:0] + 0]} <= din;
	end
end

assign dout = we ? 32'bx : bytesel ? 
	(addr[1:0] == 2'b00) ? {{24{dm[addr[9:0]][7]}}, dm[addr[9:0]]}: 
	(addr[1:0] == 2'b01) ? {{24{dm[addr[9:0]][7]}}, dm[addr[9:0]]} : 
	(addr[1:0] == 2'b10) ? {{24{dm[addr[9:0]][7]}}, dm[addr[9:0]]} : 
	(addr[1:0] == 2'b11) ? {{24{dm[addr[9:0]][7]}}, dm[addr[9:0]]} : 
	{dm[addr[9:0] + 3], dm[addr[9:0] + 2], dm[addr[9:0] + 1], dm[addr[9:0] + 0]} : 
	{dm[addr[9:0] + 3], dm[addr[9:0] + 2], dm[addr[9:0] + 1], dm[addr[9:0] + 0]} ;

endmodule