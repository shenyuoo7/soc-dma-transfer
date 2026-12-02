# PULP iDMA 双源请求仲裁与响应路由系统

为两个 DMA 请求源共享一个后端设计控制通路。系统在持续竞争时分配受理机会，并把可能跨多拍返回的响应送回发起方，避免后发请求接收前笔传输的数据。

## 仿真双源请求的仲裁与响应归属

运行环境为 Icarus Verilog 和 vvp。

```sh
cd project-extensions/soc-dma-transfer
sh run.sh
```

Icarus 模块仿真中，两路持续竞争时连续四轮依次受理源 0、源 0、源 1。全程核对 19 次请求握手与 36 个响应拍，接收端暂停时响应归属保持正确。

## 实现与文档

- [查看核心源码 · idma_dual_frontend.sv](project-extensions/soc-dma-transfer/idma_dual_frontend.sv)
- [DMA核心RTL](src) · [测试平台](test) · [集成目标](target)
- [接口、输入格式与示例](project-extensions/soc-dma-transfer/IMPLEMENTATION.md)

## 开源组件与许可

PULP iDMA 提供DMA 后端与传输接口。 [PULP iDMA 固定版本](https://github.com/pulp-platform/iDMA/tree/a6b1d6657c03998b6df0baf905d7babd006ba614) · [构建文档](README.upstream.md) · [许可说明](LICENSE)
