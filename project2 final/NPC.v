module NPC(
	input [31:0]PC0, ra, 
	input j, jr, PCsel, zero, bgez, 
	output reg [31:0]NPC
);

wire [31:0]PC4;

always@(PC0, ra, PCsel, j, zero, PC4)
begin
	if(jr)
		NPC = ra;
	else begin
		if(j)
			NPC = {PC0[31:28], ra[25:0], 2'b00};
		else begin
			if(PCsel & (zero |bgez ))
				NPC = {{14{ra[15]}}, ra[15:0], 2'b0} + PC0;
			else 
				NPC = PC4;
		end
	end
end

assign PC4 = PC0 + 4;

endmodule