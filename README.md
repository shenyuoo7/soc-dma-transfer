# PULP iDMA 双源请求仲裁与响应路由系统

为两个 DMA 请求源共享一个后端设计控制通路。系统在持续竞争时分配受理机会，并把可能跨多拍返回的响应送回发起方，避免后发请求接收前笔传输的数据。

**[查看核心源码 · `idma_dual_frontend.sv`](idma_dual_frontend.sv)**

[tb_idma_dual_frontend.sv](tb_idma_dual_frontend.sv)

## 快速运行

在本仓库根目录运行。环境要求：Icarus Verilog 和 vvp。

```sh
sh run.sh
```

## 验证范围

Icarus 模块仿真中，两路持续竞争时连续四轮依次受理源 0、源 0、源 1。全程核对 19 次请求握手与 36 个响应拍，接收端暂停时响应归属保持正确。

[输入格式、接口说明与更多用法](IMPLEMENTATION.md)

## 接口与来源

接口或数据格式参考 iDMA。[来源与对应版本](UPSTREAM.md)
