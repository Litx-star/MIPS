module bridge(
    input [31:0]Pr_addr, Pr_wd, // CPU 发出的地址和要写入外设的数据
    input [31:0]dev0_rd, dev1_rd, // 设备0和1的读数据// 定时器的寄存器值，输入设备的数据
    input w_en, ISR, // 写使能和定时器中断
    output [31:0]Pr_rd,  // 处理器中读取数据，传给cpu
    output reg [31:0]dev_wd,  // 设备写数据
    output reg [4:0]dev_addr, // 设备地址
    output [5:0]HWInt,  // 硬件中断
    output reg dev0w, dev2w  // 设备写使能
);
    // 设备地址译码，看是哪个设备
    wire hitdev0 = (Pr_addr == 32'h0000_7f00) | 
                   (Pr_addr == 32'h0000_7f04) | 
                   (Pr_addr == 32'h0000_7f08);//定时器
    wire hitdev1 = (Pr_addr == 32'h0000_7f0c);//输入设备
    wire hitdev2 = (Pr_addr == 32'h0000_7f10);//输出设备
    
    // 设备写数据处理
    always@(Pr_wd, Pr_addr, w_en, hitdev0, hitdev2) begin
        dev_wd = Pr_wd;  // 直接传递要写入cpu的数据
        dev_addr = Pr_addr[4:0];  // 取低5位作为设备地址
        
        // 生成设备写使能
        dev0w = w_en & hitdev0;  // 定时器写使能
        dev2w = w_en & hitdev2;  // 输出设备写使能
    end
    
    // 中断信号处理(定时器中断在bit0)
    assign HWInt = {5'b00000, ISR};
    
    // 读数据选择
    assign Pr_rd = hitdev0 ? dev0_rd:  // 定时器数据
                  hitdev1 ? dev1_rd:   // 输入设备数据
                  32'b0;               // debug调试
endmodule