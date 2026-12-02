# DJ-CPTH 微指令（24 位水平型）

> 来源：手册第 2.7 节、第 3.1 节、第 4 章例程跟踪结果。
>
> **重要限制：手册中“24 位中哪一位对应哪个控制信号”的位序表是图片，提取的文字中没有——本文件不编造任何位位置。需要查微指令各位定义时，请对照纸质手册的微指令图或 insfile1.mic 文件。**

## 格式

- 3 字节（MH/MM/ML），共 24 位，水平型微指令；uM 由三片 6116 RAM 构成，地址由 uPC 提供，始终输出。
- 缺省值 `0FFFFFFH` = 空操作（无控制信号有效）。
- 取指微指令 = `0CBFFFFH`：EMRD、PCOE、IREN 有效，其余位无效。
- 每条指令最多 4 个状态周期：T3、T2、T1、T0；每条指令的最后一条微指令一定是取指操作（T0）。

## 取指周期与 uPC 寻址

- 复位后 uPC = 00，PC = 00；程序开始执行的第一条微指令一定是取指。
- 取指微指令（0CBFFFFH）完成以下操作：PCOE 把 PC 值送 ABUS 作为 EM 地址；EMRD 从 EM 读出指令机器码；IREN 把读出的指令打入 IR，同时打入 uPC 作为微程序地址；PC 加 1，为读取下一条指令或操作数做准备。
- uPC 的高 6 位来自指令码，低 2 位置 0：一条指令在 uM 中占 4 个连续单元（入口地址 + 0/1/2/3）。uPC 每执行一条微指令加 1，依次取出 T3→T2→T1→T0；T0 取指后，uPC 被下一条指令的指令码重新打入。
- 简言之：指令码 → uPC → uM → 24 位控制字；uPC+1 取下一条微指令。

## ALU 选择 S2S1S0

| S2S1S0 | 运算 |
| ------ | ---- |
| 000 | A+W（加） |
| 001 | A−W（减） |
| 010 | A\|W（或） |
| 011 | A&W（与） |
| 100 | A+W+Cy（带进位加） |
| 101 | A−W−Cy（带进位减） |
| 110 | ~A（取反） |
| 111 | A（直通） |

- CN：CN=1 带进位移位，CN=0 不带进位移位。
- 运算器在加上控制信号及数据（A、W）后立刻给出结果，不需时钟。
- 零标志：直通门上有判 0 电路，运算结果全 0 时 Z=1。

## 输出选择 X2X1X0

| X2X1X0 | 送 DBUS 的来源 |
| ------ | -------------- |
| 000 | IN（输入端口） |
| 001 | IA（中断向量寄存器） |
| 010 | ST（堆栈寄存器） |
| 011 | PC（程序计数器） |
| 100 | ALU 直通（D 门，不移位） |
| 101 | ALU 右移（R 门） |
| 110 | ALU 左移（L 门） |
| 111 | 手册文字中未说明——不要自行假设其含义 |

移位细节：

- 右移时，Cy 与 CN → DBUS7：CN=0 时 0 → DBUS7；CN=1 时 Cy → DBUS7。
- 左移时，Cy 与 CN → DBUS0：CN=0 时 0 → DBUS0；CN=1 时 Cy → DBUS0。
- 移位门是否打开无关：无论运算器结果如何，移位门都会给出移位结果；究竟把哪一个结果送数据总线，由 X2X1X0 输出选择决定。

## 例程中出现的微指令值（实测值，非完整编码表）

下表只是第 4 章例程中实际出现的微指令值，不要用它反推未列出的微指令。

| 指令 / 场景 | 状态 | 微指令值 | 有效控制位（据手册文字） |
| ----------- | ---- | -------- | ---------------------- |
| MOV A, #II | T1 | 0C7FFF7H | EMRD、PCOE、EMEN、AEN |
| MOV A, R? | T1 | 0FFF7F7H | RRD、AEN |
| MOV A, @R? | T2 | 0FF77FFH | MAREN、RRD |
| 以 MAR 为地址读 EM → A | T1 | 0D7BFF7H | EMRD、EMEN、MAROE、AEN |
| MOV A, MM | T2 | 0C77FFFH | EMRD、PCOE、EMEN、MAREN |
| IN | T1 | 0FFFF17H | AEN、X2X1X0=000 |
| OUT | T1 | 0FFDF9FH | OUTEN、X2X1X0=100、S2S1S0=111 |
| ADDC A, R? | T2 | 0FFF7EFH | RRD、WEN |
| ADDC A, R? | T1 | 0FFFE94H | FEN、AEN（带进位加） |
| SUB（A−W） | T1 | 0FFFE91H | 减运算，结果直通 DBUS 存 A，保存标志 |
| AND A, #II | T2 | 0C7FFEFH | 以 PC 为地址读 EM → DBUS → W |
| AND | T1 | 0FFFE93H | A 和 W 逻辑与 |
| OR | T1 | 0FFFE92H | A 和 W 逻辑或 |
| RR A | T1 | 0FFFCB7H | CN、FEN、AEN；不带进位右移 |
| RLC A | T1 | 0FFFED7H | CN=1，带进位左移 |
| CPL A | T1 | 0FFFE96H | S2S1S0=110，取反 |
| 跳转（JC / JZ / JMP） | T1 | 0C6FFFFH | EMRD、PCOE、ELP（读操作数送 DBUS） |
| CALL | T3 | 0FF7F7FH | PCOE、MAREN、X2X1X0=011 |
| CALL | T2 | 0FFEF7FH | STEN、X2X1X0=100 |
| CALL | T1 | 0D6BFFFH | 以 MAR 为地址读 EM，送 DBUS 存 PC |
| RET | T1 | 0FEFF5FH | ELP、X2X1X0=010（ST → DBUS → PC） |
| _INT_ | T2 | 0FFEF7FH | 有效控制位未在提取文字中说明，见手册 4.6 |
| _INT_ | T1 | 0FEFF3FH | 有效控制位未在提取文字中说明，见手册 4.6 |
| RETI | T1 | 0FCFF5FH | 有效控制位未在提取文字中说明，见手册 4.6 |

## 流水线变体

第 4.7 节指令流水实验中出现的变体微指令值：

| 指令 | 流水微指令值 |
| ---- | ----------- |
| MOV A, R? | 0CBF7F7H |
| IN | 0CBFF17H |
| OUT | 0CBDF9FH |
