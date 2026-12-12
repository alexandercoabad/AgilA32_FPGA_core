`timescale 1ns/1ps
module tb_7seg;
    reg clk = 0, rst_n = 0; always #250 clk = ~clk;   // 2 MHz
    wire [7:0] uo, uio_o, uio_e;
    tt_um_agila32_core_7seg dut (.ui_in(8'h0), .uo_out(uo), .uio_in(8'h0), .uio_out(uio_o), .uio_oe(uio_e), .ena(1'b1), .clk(clk), .rst_n(rst_n));
    reg [7:0] last = 8'hxx; integer cyc = 0, lastc = 0, n = 0;
    reg [7:0] exp [0:17]; integer i, bad = 0;
    initial begin
        exp[0]=8'h73;exp[1]=8'h30;exp[2]=8'h38;exp[3]=8'h30;exp[4]=8'h73;exp[5]=8'h30;exp[6]=8'h54;exp[7]=8'h77;exp[8]=8'h6D;
        exp[9]=8'h00;exp[10]=8'h77;exp[11]=8'h3D;exp[12]=8'h30;exp[13]=8'h38;exp[14]=8'h77;exp[15]=8'h4F;exp[16]=8'h5B;exp[17]=8'h00;
        #2000 rst_n = 1;
    end
    always @(posedge clk) begin
        cyc <= cyc + 1;
        if (rst_n && uo !== last) begin
            if (n < 45) $display("t=%0d cyc=%0d (+%0d) uo=%02x", $time, cyc, cyc-lastc, uo);
            if (n >= 1 && uo !== exp[(n-1)%18]) begin bad = bad + 1; $display("MISMATCH n=%0d got %02x exp %02x", n, uo, exp[(n-1)%18]); end
            last <= uo; lastc <= cyc; n <= n + 1;
        end
        if (n >= 40) begin
            if (bad == 0) $display("RESULT: PASS - PILIPINAS AGILA32 sequence correct, repeats"); else $display("RESULT: FAIL bad=%0d", bad);
            $finish;
        end
    end
    initial begin #30000000000 $display("TIMEOUT n=%0d", n); $finish; end
endmodule
