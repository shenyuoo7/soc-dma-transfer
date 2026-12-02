# PULP iDMA 双源请求仲裁与响应路由系统

为两个 DMA 请求源共享一个后端设计控制通路。系统在持续竞争时分配受理机会，并把可能跨多拍返回的响应送回发起方，避免后发请求接收前笔传输的数据。

## 系统源码

系统采用 [iDMA](https://github.com/pulp-platform/iDMA/tree/a6b1d6657c03998b6df0baf905d7babd006ba614) 的源码快照，点击下列目录或文件即可查看实现。

- [DMA核心RTL](src)
- [测试平台](test)
- [集成目标](target)

[原工程构建与运行说明](README.upstream.md)

## 本仓库扩展

**[查看核心源码 · `idma_dual_frontend.sv`](project-extensions/soc-dma-transfer/idma_dual_frontend.sv)**

[扩展说明、输入样例及运行步骤](project-extensions/soc-dma-transfer/README.md)。运行其中命令前，将当前目录切换到 `project-extensions/soc-dma-transfer`。

原工程的 GitHub Actions 配置保存在 `.github/upstream-workflows/`，可在本地查阅。

