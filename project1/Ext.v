module Ext(
	input [15:0]Imm16, 
	input [1:0]sel, //00零扩展 01符号扩展 10高位置数
	output reg [31:0]Imm32
);

always @ (Imm16, sel)
begin
	case(sel)
		2'b00: Imm32 = {16'b0, Imm16};
		2'b01: Imm32 = {{16{Imm16[15]}}, Imm16};
		2'b10: Imm32 = {Imm16, 16'b0};
		default: Imm32 = 32'b0;
	endcase
end

endmodule