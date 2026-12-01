# Two-source iDMA request arbitration

The arbiter matches the request/response valid-ready boundary in
`src/backend/tpl/idma_backend.sv.tpl`. Pack `idma_req_t` and `idma_rsp_t` as
the request and response payloads and drive `rsp_last_i` from `idma_rsp_t.last`
as declared in `src/include/idma/typedef.svh`.

When both sources stay active, source 0 gets two accepted requests for each
one from source 1. With a single valid source, it is serviced regardless of
its weight counter. A selected request remains selected until handshaken.
The submitting source must keep its request stable until ready. One
outstanding command is allowed; completion beats return to that source
until the final beat is accepted. A backend integration must provide one
final response per accepted transfer and reset both sides together. The
wait bound is measured in accepted grants while both inputs stay valid.
Downstream backpressure and transfer completion can delay physical cycles.

Run `sh portfolio/run.sh` with Icarus. This exercises the arbitration and
response contract with opaque descriptors, including stalls and reset.
AXI memory transfers, multi-request iDMA throughput and backend integration
require a separate test.
