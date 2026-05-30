`include "PC.v"
`include "NPC.v"
`include "im.v"
`include "Ctrl.v"
`include "GPR.v"
`include "Ext.v"
`include "ALU.v"
`include "dm.v"
`include "CP0.v"

module mips(
	input [31:0]Prdin, //连GPRwdata
	input [7:2]HWInt, 
	input clk, rst, clkl, 
	output reg [31:0]ALUor, rbr, 
	output devw
);

wire [31:0]NPC, PCo, ra, rb, im_o, ALUout, DMout, Imm32, GPRwdata, CP0out;
wire [31:2]epc;
wire [4:0]wr;
wire [1:0]GPRsel, Extsel, ALUsel, WRsel;
wire j, PCsel, ALU_b, jr, sign, zero, slt, addi, bytesel, int, eret, int_req;
wire PCw, IRw, GPRw, DMw, OF, CP0w, epcw, exlset, exlclr;

reg [31:0]IR, rar, DR;

PC PC1(NPC, clk, rst, PCw, PCo);
NPC NPC1(PCo, jr ? int ? 32'h0000_4180 : eret ? {epc, 2'b00} : ra : IR, j, jr, PCsel, zero,rst, NPC);

im_8k im1(PCo[12:0], im_o);

Ctrl Ctrl1(IR[31:26], IR[5:0], IR[25:21], ALUor, clk, rst, clkl, zero, int_req, 
	GPRsel, Extsel, ALUsel, WRsel, j, PCsel, ALU_b, jr, sign, slt, addi, bytesel, int, eret, 
	PCw, IRw, GPRw, Dw, CP0w, epcw, exlset, exlclr);
	
assign {DMw, devw} = (ALUor[31:8] == 24'h0000_7f) ? {1'b0, Dw} : {Dw, 1'b0};

assign GPRwdata = (addi & OF) ? 32'h00000001 : 
						(GPRsel == 2'b00) ? ALUor : 
						(GPRsel == 2'b01) ? (ALUor[31:8] == 24'h0000_7f) ? Prdin : DR : 
						(GPRsel == 2'b11) ? PCo : 
						(GPRsel == 2'b10) ? CP0out : 
						32'b0;
assign wr = (addi & OF) ? 5'd30 : 
					(WRsel == 2'b00) ? IR[15:11] : 
					(WRsel == 2'b01) ? IR[20:16] : 
					(WRsel == 2'b10) ? 5'd31 : 
					5'b0;

GPR GPR1(IR[25:21], IR[20:16], wr, clk, rst, GPRw, GPRwdata, ra, rb);

Ext Ext1(IR[15:0], Extsel, Imm32);
ALU ALU1(rar, ALU_b ? Imm32 : rbr, ALUsel, sign, slt, ALUout, OF, zero);

dm_12k dm1(ALUor[13:0], rbr, (|ALUor[31:14]) ? 1'b0 : (ALUor[13:12] == 2'b11) ? 1'b0: DMw, clk, rst, bytesel, DMout);

always@(posedge clk)
begin
	if(IRw)
		IR <= im_o;
	
	rar <= ra;
	rbr <= rb;
	
	ALUor <= ALUout;
	
	DR <= DMout;
end

CP0 CP01(PCo, rbr, HWInt, IR[15:11], clk, rst, CP0w, epcw, exlset, exlclr, epc, CP0out, int_req);

endmodule