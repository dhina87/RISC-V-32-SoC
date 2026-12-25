`timescale 1ns/1ps
module alu32_tb;
    logic [31:0] a,b,result;
    logic [3:0] op;
    logic zero,negative,carry,borrow,overflow,invalid;
    integer tests, i, j, k;
    logic [31:0] edge_val [0:9];
    logic [31:0] seed, x, y;

    alu32 dut (.*);

    // Reproducible xorshift32 sequence for test stimulus.
    function automatic [31:0] advance(input logic [31:0] state);
        logic [31:0] s;
        begin
            s = state ^ (state << 13);
            s = s ^ (s >> 17);
            advance = s ^ (s << 5);
        end
    endfunction

    task automatic check(input logic [3:0] code, input logic [31:0] lhs, rhs);
        logic [31:0] r;
        logic c, br, ov, bad;
        logic signed [63:0] sa, sb, exact;
        logic [63:0] ua, ub;
        integer shift;
        begin
            a = lhs;
            b = rhs;
            op = code;
            #10;
            sa = $signed({{32{lhs[31]}},lhs});
            sb = $signed({{32{rhs[31]}},rhs});
            ua = {32'b0,lhs};
            ub = {32'b0,rhs};
            shift = {27'b0,rhs[4:0]};
            {c,br,ov,bad} = 4'b0;
            exact = 0;
            case (code)
                0,8: begin
                    if (code == 0) begin
                        exact = sa + sb;
                        c = (ua + ub > 64'hffff_ffff);
                    end else begin
                        exact = sa - sb;
                        br = ua < ub;
                        c = !br;
                    end
                    r = exact[31:0];
                    ov = (exact < -64'sd2147483648 || exact > 64'sd2147483647);
                end
                1: r = lhs * (32'd1 << shift);
                2: r = (sa < sb) ? 32'd1 : 32'd0;
                3: r = (ua < ub) ? 32'd1 : 32'd0;
                4: r = lhs ^ rhs;
                5: r = lhs / (32'd1 << shift);
                6: r = lhs | rhs;
                7: r = lhs & rhs;
                13: begin
                    // Logical shift plus explicit sign fill, independent of >>>.
                    r = lhs >> shift;
                    if (lhs[31] && shift != 0)
                        r = r | (32'hffff_ffff << (32-shift));
                end
                default: begin r = 0; bad = 1; end
            endcase
            if ({result,zero,negative,carry,borrow,overflow,invalid} !==
                {r,(r==0),r[31],c,br,ov,bad}) begin
                $display("FAIL op=%h a=%h b=%h",code,lhs,rhs);
                $display("Expected %h ZNCBVI=%b",r,{(r==0),r[31],c,br,ov,bad});
                $fatal(1,"Actual   %h ZNCBVI=%b",result,
                       {zero,negative,carry,borrow,overflow,invalid});
            end
            tests = tests + 1;
        end
    endtask

    initial begin
        $dumpfile("wave.vcd");
        $dumpvars(0,alu32_tb);
        tests = 0;
        // First 70 ns are easy to inspect in GTKWave.
        check(0,32'h7fffffff,1);
        check(0,32'hffffffff,1);
        check(8,3,5);
        check(2,32'hffffffff,1);
        check(3,32'hffffffff,1);
        check(5,32'h80000000,1);
        check(13,32'h80000000,1);

        edge_val[0]=0; edge_val[1]=1; edge_val[2]=31;
        edge_val[3]=32; edge_val[4]=33; edge_val[5]=32'h7fffffff;
        edge_val[6]=32'h80000000; edge_val[7]=32'hffffffff;
        edge_val[8]=32'haaaaaaaa; edge_val[9]=32'h55555555;
        for (i=0;i<16;i=i+1)
            for (j=0;j<10;j=j+1)
                for (k=0;k<10;k=k+1)
                    check(i[3:0],edge_val[j],edge_val[k]);
        $display("PASS directed: %0d cases",tests);

        seed = 32'h12345678;
        // 1000 pairs per control code, including all six invalid codes.
        for (i=0;i<16;i=i+1) begin
            for (j=0;j<1000;j=j+1) begin
                x = advance(seed);
                y = advance(x);
                seed = y;
                check(i[3:0],x,y);
            end
        end
        $display("PASS alu32: %0d total cases",tests);
        $finish;
    end
endmodule
