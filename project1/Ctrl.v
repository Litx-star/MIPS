module Ctrl(
	input [5:0]opcode, funct, 
	output reg [1:0]GPRsel, ext_sel, ALUsel,WRsel, 
	output reg GPRw, j, PCsel, DMw, ALU_b, jr, sign, slt, addi
);

always@(opcode, funct)
begin
	{GPRsel, ext_sel, ALUsel, WRsel, j, PCsel, ALU_b, jr, sign, slt, addi, GPRw, DMw} = 18'b0;
	case(opcode)
		6'b0: 
			begin
				case(funct)
					6'b100001: {GPRsel, ext_sel, ALUsel, WRsel, j, PCsel, ALU_b, jr, sign, slt, addi, GPRw, DMw} = 17'b0000_0000_0000_00010;	//addu
					6'b100011: {GPRsel, ext_sel, ALUsel, WRsel, j, PCsel, ALU_b, jr, sign, slt, addi, GPRw, DMw} = 17'b0000_0100_0000_00010;	//subu
					6'b001000: {GPRsel, ext_sel, ALUsel, WRsel, j, PCsel, ALU_b, jr, sign, slt, addi, GPRw, DMw} = 17'b0000_0000_0001_00000;	//jr
					6'b101010: {GPRsel, ext_sel, ALUsel, WRsel, j, PCsel, ALU_b, jr, sign, slt, addi, GPRw, DMw} = 17'b0000_0100_0000_11010;	//slt
					6'b001001: {GPRsel, ext_sel, ALUsel, WRsel, j, PCsel, ALU_b, jr, sign, slt, addi, GPRw, DMw} = 17'b1100_0000_0001_00010;	//jalr
					default: {GPRsel, ext_sel, ALUsel, GPRw, WRsel, j, PCsel, DMw, ALU_b, jr, sign, slt, addi} = 17'b0;
				endcase
			end
		6'b001101: {GPRsel, ext_sel, ALUsel, WRsel, j, PCsel, ALU_b, jr, sign, slt, addi, GPRw, DMw} = 17'b0000_1001_0010_00010;	//ori
		6'b001111: {GPRsel, ext_sel, ALUsel, WRsel, j, PCsel, ALU_b, jr, sign, slt, addi, GPRw, DMw} = 17'b0010_1001_0010_00010;	//lui
		6'b100011: {GPRsel, ext_sel, ALUsel, WRsel, j, PCsel, ALU_b, jr, sign, slt, addi, GPRw, DMw} = 17'b0101_0001_0010_10010;	//lw
		6'b101011: {GPRsel, ext_sel, ALUsel, WRsel, j, PCsel, ALU_b, jr, sign, slt, addi, GPRw, DMw} = 17'b0001_0000_0010_10001;	//sw
		6'b000100: {GPRsel, ext_sel, ALUsel, WRsel, j, PCsel, ALU_b, jr, sign, slt, addi, GPRw, DMw} = 17'b0000_0100_0100_10000;	//beq
		6'b000010: {GPRsel, ext_sel, ALUsel, WRsel, j, PCsel, ALU_b, jr, sign, slt, addi, GPRw, DMw} = 17'b0000_0000_1000_00000;	//j
		6'b000011: {GPRsel, ext_sel, ALUsel, WRsel, j, PCsel, ALU_b, jr, sign, slt, addi, GPRw, DMw} = 17'b1100_0010_1000_00010;	//jal
		6'b001000: {GPRsel, ext_sel, ALUsel, WRsel, j, PCsel, ALU_b, jr, sign, slt, addi, GPRw, DMw} = 17'b0001_0001_0010_10110;	//addi
		6'b001001: {GPRsel, ext_sel, ALUsel, WRsel, j, PCsel, ALU_b, jr, sign, slt, addi, GPRw, DMw} = 17'b0000_0001_0010_00010;	//addiu
		
		default: {GPRsel, ext_sel, ALUsel, GPRw,WRsel, j, PCsel, DMw, ALU_b, jr, sign, slt, addi} = 17'b0;
	endcase
end

endmodule