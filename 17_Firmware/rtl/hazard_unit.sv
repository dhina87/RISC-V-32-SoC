`timescale 1ns/1ps
module hazard_unit(
    input logic id_valid, uses1, uses2, ex_load, mem_producer, wb_producer,
    input logic [4:0] id_rs1,id_rs2,ex_rs1,ex_rs2,ex_rd,mem_rd,wb_rd,
    output logic load_use,
    output logic [1:0] forward_a,forward_b
);
    assign load_use = id_valid && ex_load && ex_rd!=0 &&
        ((uses1 && ex_rd==id_rs1) || (uses2 && ex_rd==id_rs2));

    // 2 = newest available ALU/link result, 1 = final WB data, 0 = ID/EX.
    // A load cannot forward from MEM. The interlock delays its consumer.
    assign forward_a = (mem_producer && mem_rd!=0 && mem_rd==ex_rs1) ? 2'd2 :
                       (wb_producer && wb_rd!=0 && wb_rd==ex_rs1) ? 2'd1 : 0;
    assign forward_b = (mem_producer && mem_rd!=0 && mem_rd==ex_rs2) ? 2'd2 :
                       (wb_producer && wb_rd!=0 && wb_rd==ex_rs2) ? 2'd1 : 0;
endmodule
