`timescale 1ns/1ps
module hazard_tb;
    logic id_valid,uses1,uses2,ex_load,mem_producer,wb_producer;
    logic [4:0] id_rs1,id_rs2,ex_rs1,ex_rs2,ex_rd,mem_rd,wb_rd;
    wire load_use;
    wire [1:0] forward_a,forward_b;
    integer i,j,tests;
    hazard_unit dut(.*);
    initial begin
        tests=0;
        id_valid=1; uses1=1; uses2=1; ex_load=1; mem_producer=1; wb_producer=1;
        for(i=0;i<32;i=i+1) for(j=0;j<32;j=j+1) begin
            ex_rd=i[4:0]; mem_rd=i[4:0]; wb_rd=i[4:0];
            id_rs1=j[4:0]; id_rs2=0; ex_rs1=j[4:0]; ex_rs2=0;
            mem_producer=1; uses1=1; #1;
            if ({load_use,forward_a,forward_b} !== ((i!=0 && i==j)?5'b11000:5'b0))
                $fatal(1,"A priority rd=%d src=%d",i,j);
            mem_producer=0; uses1=0; #1;
            if ({load_use,forward_a,forward_b} !== ((i!=0 && i==j)?5'b00100:5'b0))
                $fatal(1,"A bypass rd=%d src=%d",i,j);
            id_rs1=0; id_rs2=j[4:0]; ex_rs1=0; ex_rs2=j[4:0];
            mem_producer=1; #1;
            if ({load_use,forward_a,forward_b} !== ((i!=0 && i==j)?5'b10010:5'b0))
                $fatal(1,"B priority rd=%d src=%d",i,j);
            mem_producer=0; id_valid=0; #1;
            if ({load_use,forward_a,forward_b} !== ((i!=0 && i==j)?5'b00001:5'b0))
                $fatal(1,"B bypass rd=%d src=%d",i,j);
            id_valid=1; tests=tests+4;
        end
        $display("PASS hazard_unit: %0d checks", tests);
        $finish;
    end
endmodule
