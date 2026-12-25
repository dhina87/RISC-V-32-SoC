`timescale 1ns/1ps
module branch_unit_tb;
    logic branch;
    logic [2:0] funct3;
    logic [31:0] a,b,values[0:7];
    wire taken;
    logic [7:0] ref_bits;
    integer i,j,k;
    branch_unit dut(.*);
    initial begin
        $dumpfile("branch_unit.vcd"); $dumpvars(0,branch_unit_tb);
        values[0]=0; values[1]=1; values[2]='1; values[3]=32'h80000000;
        values[4]=32'h7fffffff; values[5]=42; values[6]=-42; values[7]=32'h80000001;
        for(i=0;i<8;i=i+1) for(j=0;j<8;j=j+1) begin
            a=values[i]; b=values[j];
            ref_bits=0;
            ref_bits[0]=(a==b); ref_bits[1]=!ref_bits[0];
            ref_bits[6]=(a<b); ref_bits[7]=!ref_bits[6];
            ref_bits[4]=(a[31]!=b[31]) ? a[31] : ref_bits[6];
            ref_bits[5]=!ref_bits[4];
            for(k=0;k<16;k=k+1) begin
                {branch,funct3}=k[3:0]; #1;
                if (taken!==(branch & ref_bits[funct3]))
                    $fatal(1,"branch mismatch %h %h control=%d",a,b,k);
            end
        end
        $display("PASS branch_unit 1024"); $finish;
    end
endmodule
