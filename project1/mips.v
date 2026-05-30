module mips(
	input clk, rst
);

wire [31:0] NPC, PCo, ra, rb, im_o, PC4, ALUout, DMout, Imm32, GPRwdata;
wire [1:0] GPRsel, Extsel, ALUsel, WRsel;
wire GPRw, j, PCsel, DMw, ALU_b, jr, sign, zero, OF, slt, addi;
wire [4:0] wr;

PC PC1(NPC, clk, rst, PCo);
NPC NPC1(PCo, jr ? ra : im_o, j, jr, PCsel, zero, NPC, PC4);

im_1k im1(PCo[9:0], im_o);
Ctrl Ctrl1(im_o[31:26], im_o[5:0], GPRsel, Extsel, ALUsel, WRsel, GPRw, j, PCsel, DMw, ALU_b, jr, sign, slt, addi);

assign GPRwdata = (addi & OF) ? 32'h00000001 : 
						(GPRsel == 2'b00) ? ALUout : 
						(GPRsel == 2'b01) ? DMout : 
						(GPRsel == 2'b11) ? PC4 : 
						32'b0;
assign wr = (addi & OF) ? 5'd30 : 
					(WRsel == 2'b00) ? im_o[15:11] : 
					(WRsel == 2'b01) ? im_o[20:16] : 
					(WRsel == 2'b10) ? 5'd31 : 
					5'b0;

GPR GPR1(im_o[25:21], im_o[20:16], wr, clk, rst, GPRw, GPRwdata, ra, rb);

Ext Ext1(im_o[15:0], Extsel, Imm32);
ALU ALU1(ra, ALU_b ? Imm32: rb, ALUsel, sign, slt, ALUout, OF, zero);

dm_1k dm1(ALUout[9:0], rb, DMw, clk, rst, DMout);

endmodule