`timescale 1ns / 1ps

module dilithium_verify_wrapper (
    input  wire          clk,
    input  wire          rst_n,
    input  wire          i_start,
    input  wire [255:0]  i_M,

    // --- 剥离内部 RAM，改为标准的外部 BRAM 读接口 ---
    // PK BRAM 接口 (假设深度 512，位宽 32)
    output wire [8:0]    o_pk_bram_addr,
    output wire          o_pk_bram_en,
    input  wire [31:0]   i_pk_bram_rdata,

    // Signature BRAM 接口 (假设深度 1024，位宽 32)
    output wire [9:0]    o_sig_bram_addr,
    output wire          o_sig_bram_en,
    input  wire [31:0]   i_sig_bram_rdata,

    // --- 状态与结果输出 ---
    output wire          o_done,
    output wire          o_verify_success
);

    // 将地址直接透传给外部 BRAM
    wire [9:0]  orig_pk_raddr;
    wire [11:0] orig_sig_raddr;
    
    assign o_pk_bram_addr = orig_pk_raddr[8:0];
    assign o_pk_bram_en   = 1'b1; // 始终使能读，或者根据状态机控制

    assign o_sig_bram_addr = orig_sig_raddr[9:0];
    assign o_sig_bram_en   = 1'b1;

    // 实例化底层的 Top 模块
    dilithium_verify_top #(
        .WIDTH(24), .Q(24'd8380417), .K_PARAM(4), .L_PARAM(4), 
        .TAU(39), .LAMBDA(128), .W1_WIDTH(6)
    ) u_verify_top (
        .clk                 (clk), 
        .rst_n               (rst_n), 
        .i_start             (i_start), 
        .i_M                 (i_M),
        
        .o_pk_raddr          (orig_pk_raddr),   
        .i_pk_rdata          (i_pk_bram_rdata), // 直接接外部 BRAM 返回的数据
        .o_sig_raddr         (orig_sig_raddr), 
        .i_sig_rdata         (i_sig_bram_rdata),
         
        .o_c_tilde_unpacked  (), // 悬空调试信号
        .o_c_tilde_calculated(), // 悬空调试信号
        .o_done              (o_done), 
        .o_verify_success    (o_verify_success)
    );

endmodule