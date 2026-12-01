module tb_idma_dual_frontend;
    bit clk_i = 0;
    always #5 clk_i = ~clk_i;
    logic rst_ni = 0;
    logic [1:0] src_valid_i = 0;
    wire [1:0] src_ready_o;
    logic [63:0] src0_req_i = 64'h0001_4003_1fff_0009;
    logic [63:0] src1_req_i = 64'h0002_5007_2fff_0001;
    wire [63:0] req_o;
    wire req_valid_o;
    logic req_ready_i = 0;
    logic [31:0] rsp_i = 32'h01234567;
    logic rsp_valid_i = 0, rsp_last_i = 0;
    wire rsp_ready_o;
    wire [31:0] src_rsp_o;
    wire [1:0] src_rsp_valid_o;
    logic [1:0] src_rsp_ready_i = 0;
    int requests, responses;
    idma_dual_frontend dut (.*);

    task expect_request(input bit source, input bit ready);
        logic [1:0] expected_ready;
        #1;
        expected_ready = !ready ? 2'b00 : (source ? 2'b10 : 2'b01);
        if (req_valid_o !== 1'b1 || src_ready_o !== expected_ready ||
            req_o !== (source ? src1_req_i : src0_req_i))
            $fatal(1, "bad route for request %0d source %0d", requests, source);
        @(posedge clk_i);
        if (ready) requests++;
        @(negedge clk_i);
    endtask

    task expect_response(input bit source, input bit ready, input bit last);
        rsp_last_i = last;
        src_rsp_ready_i = ready ? 2'b11 : (source ? 2'b01 : 2'b10);
        #1;
        if (req_valid_o || src_ready_o !== 2'b00 ||
            src_rsp_valid_o !== (source ? 2'b10 : 2'b01) ||
            rsp_ready_o !== ready || src_rsp_o !== rsp_i)
            $fatal(1, "bad completion route for request %0d source %0d", requests, source);
        @(posedge clk_i);
        if (ready) responses++;
        @(negedge clk_i);
    endtask

    task complete(input bit source);
        rsp_valid_i = 1;
        expect_response(source, 0, 0);
        expect_response(source, 1, 0);
        expect_response(source, 0, 1);
        expect_response(source, 1, 1);
        rsp_valid_i = 0;
    endtask

    task service(input bit source);
        expect_request(source, 1);
        complete(source);
    endtask

    initial begin
        repeat (2) @(negedge clk_i);
        rst_ni = 1;
        src_valid_i = 2'b10;
        expect_request(1, 0);
        src_valid_i = 2'b11;
        expect_request(1, 0); // Source 0 enters while source 1's request is stalled.
        req_ready_i = 1;
        service(1);
        repeat (4) begin
            service(0);
            service(0);
            service(1);
        end
        src_valid_i = 2'b01; // Work conserving when source 1 is absent.
        service(0);
        service(0);
        service(0);
        src_valid_i = 2'b11;
        service(1); // Fresh waiting source 1 takes the next unlocked grant.
        expect_request(0, 1);
        rst_ni = 0;
        @(negedge clk_i);
        if (req_valid_o || rsp_ready_o || src_rsp_valid_o !== 0)
            $fatal(1, "reset did not flush outstanding state");
        rst_ni = 1;
        service(0);
        if (requests != 19 || responses != 36)
            $fatal(1, "unexpected totals %0d/%0d", requests, responses);
        $display("PASS: %0d request acceptances and %0d response beats", requests, responses);
        $finish;
    end
endmodule
