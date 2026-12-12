// tt_um_agila32_core_7seg.v -- FPGA demo: the AgilA32 RV32I core runs a program that shows PILIPINAS letter by letter
// on the 7-segment display (uo_out[6:0] = segments a-g, uo_out[7] = dp). Not the ASIC design (see the main repository).
`default_nettype none
module tt_um_agila32_core_7seg (
    input  wire [7:0] ui_in, output wire [7:0] uo_out,
    input  wire [7:0] uio_in, output wire [7:0] uio_out, output wire [7:0] uio_oe,
    input  wire ena, input  wire clk, input  wire rst_n
);
    wire [7:0] mem_addr; wire [31:0] mem_wdata, mem_rdata; wire [1:0] mem_size;
    wire mem_we, mem_valid, mem_ready, halted; wire [575:0] dbg_regs;
    wire [7:0] seg;
    rv32i_core u_core (.clk(clk), .rst_n(rst_n), .mem_addr(mem_addr), .mem_wdata(mem_wdata),
        .mem_size(mem_size), .mem_we(mem_we), .mem_valid(mem_valid), .mem_ready(mem_ready),
        .mem_rdata(mem_rdata), .halted(halted), .dbg_regs(dbg_regs));
    fpga_core_mem_7seg u_mem (.clk(clk), .rst_n(rst_n), .addr(mem_addr), .wdata(mem_wdata), .size(mem_size),
        .we(mem_we), .valid(mem_valid), .ready(mem_ready), .rdata(mem_rdata), .seg(seg));
    assign uo_out = seg; assign uio_out = 8'h00; assign uio_oe = 8'h00;
    wire _unused = &{ena, ui_in, uio_in, halted, dbg_regs, 1'b0};
endmodule
