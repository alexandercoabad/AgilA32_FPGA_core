// tt_um_agila32_core_fpga.v -- Tiny Tapeout top level for the FPGA per-block test of the
// AgilA32 RV32I core. Not the ASIC design: the ASIC top is tt_um_agila32 in the main repository.
//
// The core runs the 18-check ALU / load-store program (tools/build_alu_test.py in the main
// repository) from a small block-RAM memory; a hardware checker compares x3..x20 with the
// expected values.
//   uo_out[0] done (checker has evaluated)   uo_out[1] all 18 checks pass
//   uo_out[2] at least one check failed      uo_out[7] heartbeat (hb[20])
`default_nettype none

module tt_um_agila32_core_fpga (
    input  wire [7:0] ui_in,
    output wire [7:0] uo_out,
    input  wire [7:0] uio_in,
    output wire [7:0] uio_out,
    output wire [7:0] uio_oe,
    input  wire       ena,
    input  wire       clk,
    input  wire       rst_n
);
    wire [7:0] mem_addr; wire [31:0] mem_wdata, mem_rdata; wire [1:0] mem_size;
    wire mem_we, mem_valid, mem_ready, halted; wire [575:0] dbg_regs;

    rv32i_core u_core (.clk(clk), .rst_n(rst_n), .mem_addr(mem_addr), .mem_wdata(mem_wdata),
        .mem_size(mem_size), .mem_we(mem_we), .mem_valid(mem_valid), .mem_ready(mem_ready),
        .mem_rdata(mem_rdata), .halted(halted), .dbg_regs(dbg_regs));

    fpga_core_mem u_mem (.clk(clk), .rst_n(rst_n), .addr(mem_addr), .wdata(mem_wdata), .size(mem_size),
        .we(mem_we), .valid(mem_valid), .ready(mem_ready), .rdata(mem_rdata));

    wire ok3 = (dbg_regs[0 +: 32] == 32'd7); // SUB
    wire ok4 = (dbg_regs[32 +: 32] == 32'd16); // SLL
    wire ok5 = (dbg_regs[64 +: 32] == 32'd1); // SLT
    wire ok6 = (dbg_regs[96 +: 32] == 32'd0); // SLTU
    wire ok7 = (dbg_regs[128 +: 32] == 32'h08000000); // SRL
    wire ok8 = (dbg_regs[160 +: 32] == 32'hF8000000); // SRA
    wire ok9 = (dbg_regs[192 +: 32] == 32'd1); // SLTI
    wire ok10 = (dbg_regs[224 +: 32] == 32'd0); // SLTIU
    wire ok11 = (dbg_regs[256 +: 32] == 32'h000000F0); // XORI
    wire ok12 = (dbg_regs[288 +: 32] == 32'hF8000000); // SRAI
    wire ok13 = (dbg_regs[320 +: 32] == 32'hFFFFFFFF); // LH
    wire ok14 = (dbg_regs[352 +: 32] == 32'h0000FFFF); // LHU
    wire ok15 = (dbg_regs[384 +: 32] == 32'hFFFFFFFF); // LB
    wire ok16 = (dbg_regs[416 +: 32] == 32'h000000FF); // LBU
    wire ok17 = (dbg_regs[448 +: 32] == 32'd111); // BGE
    wire ok18 = (dbg_regs[480 +: 32] == 32'd222); // BLTU
    wire ok19 = (dbg_regs[512 +: 32] == 32'd333); // BGEU
    wire ok20 = (dbg_regs[544 +: 32] == 32'h000000A8); // AUIPC

    wire all_ok = ok3 & ok4 & ok5 & ok6 & ok7 & ok8 & ok9 & ok10 & ok11 & ok12 & ok13 & ok14 & ok15 & ok16 & ok17 & ok18 & ok19 & ok20;

    reg [9:0] cnt; reg done; reg [23:0] hb;
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin cnt <= 0; done <= 0; hb <= 0; end
        else begin
            hb <= hb + 1;
            if (!done) begin cnt <= cnt + 1; if (cnt == 10'd700) done <= 1; end
        end
    end

    assign uo_out  = {hb[20], 4'b0000, ~all_ok & done, all_ok & done, done};
    assign uio_out = 8'h00;
    assign uio_oe  = 8'h00;

    wire _unused = &{ena, ui_in, uio_in, halted, 1'b0};
endmodule
