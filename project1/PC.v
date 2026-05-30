module PC(
	input [31:0]NPC, 
	input clk, rst, 
	output reg [31:0]PCout
);

always @ (posedge clk, posedge rst)
begin
	if(rst)
		PCout <= 32'h0000_3000;
	else
		PCout <= NPC;
end

endmodule