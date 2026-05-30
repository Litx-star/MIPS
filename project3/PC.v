module PC(
	input [31:0]NPC, 
	input clk, rst, w_En, 
	output reg [31:0]PCout
);

always@(posedge clk, posedge rst)
begin
	if(rst)
		PCout <= 32'h0000_3000;
	else if(w_En)
		PCout <= NPC;
end

endmodule