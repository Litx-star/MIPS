module timer(
	input [31:0]din, //32 位数据输入 ，来自Bridge（dev_wd）	写入寄存器的数据
	input [3:2]addr, //寄存器地址 
	input clk, rst, w_en, 
	output [31:0]dout, 
	output IRQ //中断请求信号 
);


reg [31:0]Count;    // 计数器寄存器(当前计数值)
reg [31:0]PreSet;   // 预设值寄存器(重载值)
reg [31:0]Ctrl;     // 控制寄存器
// Ctrl寄存器位定义:
// Ctrl[0]: 定时器使能(1=启用)
// Ctrl[2:1]: 模式选择
//   00 = 单次模式（模式0）
//   01 = 自动重载模式（模式1）
// Ctrl[3]: 中断使能(1=允许中断)

always@(posedge clk, posedge rst) begin
    if(rst) begin  // 同步复位
        Count <= 32'b0;   // 清零计数器
        PreSet <= 32'b0;  // 清零预设值
        Ctrl <= 32'b0;    // 清零控制寄存器
    end
    else begin
        if(w_en) begin  // 寄存器写操作
            case(addr)
                2'b00: Ctrl <= din;    // 写入控制寄存器
                2'b01: PreSet <= din;  // 写入预设值寄存器
                2'b10: Count <= din;   // 直接写入计数器
                default: begin        // 非法地址复位定时器
                    Count <= 32'b0;
                    PreSet <= 32'b0;
                    Ctrl <= 32'b0;
                end
            endcase
        end
            
        // 定时器计数逻辑(当Ctrl[0]=1时使能)
        if(Ctrl[0]) begin
            case(Ctrl[2:1])
                2'b00: begin  // 单次模式
                    if(|Count) 
                        Count <= Count - 1;  // 正常计数
                    else 
                        // 计数到0时，如果正在写入PreSet则加载新值，否则保持0
                        Count <= (w_en & (addr == 2'b01)) ? din : Count;
                end
                2'b01: begin  // 自动重载模式
                    if(|Count) 
                            Count <= Count - 1;  // 正常计数
                    else 
                            Count <= PreSet;     // 计数到0时自动重载
                end
                default: ;    // 其他模式无操作
            endcase
        end
    end
end



// 中断生成条件:
// 1. 中断使能(Ctrl[3]=1)
// 2. 计数器为0(Count==0)
// 3. 工作在模式0(Ctrl[2:1]==2'b00)
assign IRQ = Ctrl[3] & (Count == 31'b0) & (Ctrl[2:1] == 2'b00);
    
// 读数据选择器
assign dout = (addr == 2'b00) ? Ctrl :    // 读控制寄存器
              (addr == 2'b01) ? PreSet :  // 读预设值寄存器
              (addr == 2'b10) ? Count :   // 读计数器寄存器
              32'b0;                      // 默认返回0

endmodule