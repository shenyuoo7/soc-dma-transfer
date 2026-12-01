module idma_dual_frontend #(
    parameter integer REQ_WIDTH = 64,
    parameter integer RSP_WIDTH = 32
) (
    input  logic                   clk_i,
    input  logic                   rst_ni,
    input  logic [1:0]             src_valid_i,
    output logic [1:0]             src_ready_o,
    input  logic [REQ_WIDTH-1:0]   src0_req_i, src1_req_i,
    output logic [REQ_WIDTH-1:0]   req_o,
    output logic                   req_valid_o,
    input  logic                   req_ready_i,
    input  logic [RSP_WIDTH-1:0]   rsp_i,
    input  logic                   rsp_valid_i,
    input  logic                   rsp_last_i,
    output logic                   rsp_ready_o,
    output logic [RSP_WIDTH-1:0]   src_rsp_o,
    output logic [1:0]             src_rsp_valid_o,
    input  logic [1:0]             src_rsp_ready_i
);
    logic locked, selected, held_source;
    logic active, active_source;
    logic [1:0] source0_count;

    assign selected = locked ? held_source :
                      (src_valid_i[1] && (!src_valid_i[0] || source0_count == 2));
    assign req_o = selected ? src1_req_i : src0_req_i;
    assign req_valid_o = rst_ni && !active && src_valid_i[selected];
    assign src_ready_o[0] = req_valid_o && req_ready_i && !selected;
    assign src_ready_o[1] = req_valid_o && req_ready_i && selected;

    assign src_rsp_o = rsp_i;
    assign src_rsp_valid_o[0] = rst_ni && active && !active_source && rsp_valid_i;
    assign src_rsp_valid_o[1] = rst_ni && active && active_source && rsp_valid_i;
    assign rsp_ready_o = rst_ni && active && src_rsp_ready_i[active_source];

    always_ff @(posedge clk_i or negedge rst_ni) begin
        if (!rst_ni) begin
            locked <= 1'b0;
            held_source <= 1'b0;
            active <= 1'b0;
            active_source <= 1'b0;
            source0_count <= 0;
        end else begin
            if (req_valid_o) begin
                if (req_ready_i) begin
                    locked <= 1'b0;
                    active <= 1'b1;
                    active_source <= selected;
                    if (selected)
                        source0_count <= 0;
                    else if (source0_count < 2)
                        source0_count <= source0_count + 1'b1;
                end else begin
                    locked <= 1'b1;
                    held_source <= selected;
                end
            end
            if (rsp_valid_i && rsp_ready_o && rsp_last_i)
                active <= 1'b0;
        end
    end
endmodule
