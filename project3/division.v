module division(
	input clk, rst, 
	output reg clkl
);

parameter n = 5'd25;
reg [3:0]i;

always@(posedge clk, posedge rst)begin
	if(rst)
		{i, clkl} <= {n, 1'b0};
	else begin
		if(i)
			i <= i - 1;
		else 
			{i, clkl} <= {n, ~clkl};
	end
end

endmodule