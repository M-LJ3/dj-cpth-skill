# 第 5 章 组合逻辑控制

> 来源：DJ-CPTH《计算机组成原理课程实习指导书》（2008 年 9 月）第 5 章。
> 注意：手册 5.1 节 LOGIC 模块中明确写着"以下省略部分由学生自己完成"——被省略的控制信号表达式本文件不补写。

## 5.1 组合逻辑控制器

### 基本思想

微程序控制器由微程序给出 24 位控制信号，而微程序的地址又是由指令码提供的——这就是说 24 位控制信号是由指令码确定的。组合逻辑控制器直接用指令码和周期写出各控制信号的逻辑表达式。

- IR7..IR2 为指令的高六位（低两位用于选择寄存器 R0..R3）。
- T3、T2、T1、T0 为处于的周期。

### 例：MOV A，MM 与 MOV A，#II 的控制表达式（未化简）

```
!EMRD = !IR7 & IR6 & IR5 & IR4 & IR3 & !IR2 & T2   // MOV A, MM   T2 周期
       # !IR7 & IR6 & IR5 & IR4 & IR3 & !IR2 & T1  // MOV A, MM   T1 周期
       # !IR7 & IR6 & IR5 & IR4 & IR3 & !IR2 & T0  // MOV A, MM   T0 周期
       # !IR7 & IR6 & IR5 & IR4 & IR3 & IR2 & T1   // MOV A, #II  T1 周期
       # !IR7 & IR6 & IR5 & IR4 & IR3 & IR2 & T0;  // MOV A, #II  T0 周期

!PCOE = !IR7 & IR6 & IR5 & IR4 & IR3 & !IR2 & T2   // MOV A, MM   T2 周期
       # !IR7 & IR6 & IR5 & IR4 & IR3 & !IR2 & T0  // MOV A, MM   T0 周期
       # !IR7 & IR6 & IR5 & IR4 & IR3 & IR2 & T1   // MOV A, #II  T1 周期
       # !IR7 & IR6 & IR5 & IR4 & IR3 & IR2 & T0;  // MOV A, #II  T0 周期

!EMEN = !IR7 & IR6 & IR5 & IR4 & IR3 & !IR2 & T2   // MOV A, MM   T2 周期
       # !IR7 & IR6 & IR5 & IR4 & IR3 & !IR2 & T1  // MOV A, MM   T1 周期
       # !IR7 & IR6 & IR5 & IR4 & IR3 & IR2 & T2;  // MOV A, #II  T1 周期

!MAREN = !IR7 & IR6 & IR5 & IR4 & IR3 & !IR2 & T2; // MOV A, MM   T2 周期

!MAROE = !IR7 & IR6 & IR5 & IR4 & IR3 & !IR2 & T1; // MOV A, MM   T1 周期

!AEN = !IR7 & IR6 & IR5 & IR4 & IR3 & !IR2 & T1    // MOV A, MM   T1 周期
      # !IR7 & IR6 & IR5 & IR4 & IR3 & IR2 & T1;   // MOV A, #II  T1 周期

!IREN = !IR7 & IR6 & IR5 & IR4 & IR3 & !IR2 & T0   // MOV A, MM   T0 周期
       # !IR7 & IR6 & IR5 & IR4 & IR3 & IR2 & T0;  // MOV A, #II  T0 周期
```

上面给出的表达式仅是两条指令的表达式，而且没有化简。不难看出 24 位控制信号是指令码及周期数的函数。增加一条指令，只要增加一些或项即可。

### 增加一条指令：ADD A，#11H

ADD A，#II 在已有信号上增加的或项：

```
!EMRD 增加：
  !IR7 & !IR6 & !IR5 & IR4 & IR3 & IR2 & T2   // ADD A, #II  T2 周期
  !IR7 & !IR6 & !IR5 & IR4 & IR3 & IR2 & T0   // ADD A, #II  T0 周期

!PCOE 增加：
  !IR7 & !IR6 & !IR5 & IR4 & IR3 & IR2 & T2   // ADD A, #II  T2 周期
  !IR7 & !IR6 & !IR5 & IR4 & IR3 & IR2 & T0   // ADD A, #II  T0 周期

!EMEN 增加：
  !IR7 & !IR6 & !IR5 & IR4 & IR3 & IR2 & T2   // ADD A, #II  T2 周期

!AEN 增加：
  !IR7 & !IR6 & !IR5 & IR4 & IR3 & IR2 & T1   // ADD A, #II  T1 周期

!IREN 增加：
  !IR7 & !IR6 & !IR5 & IR4 & IR3 & IR2 & T0   // ADD A, #II  T0 周期
```

ADD A，#II 新增加的控制信号有 WEN、FEN、X2、X1、S2、S1、S0：

```
!WEN = !IR7 & !IR6 & !IR5 & IR4 & IR3 & IR2 & T2   // ADD A, #II  T2 周期
!FEN = !IR7 & !IR6 & !IR5 & IR4 & IR3 & IR2 & T1   // ADD A, #II  T1 周期
!X2  = !IR7 & !IR6 & !IR5 & IR4 & IR3 & IR2 & T1   // ADD A, #II  T1 周期
!X1  = !IR7 & !IR6 & !IR5 & IR4 & IR3 & IR2 & T1   // ADD A, #II  T1 周期
!S2  = !IR7 & !IR6 & !IR5 & IR4 & IR3 & IR2 & T1   // ADD A, #II  T1 周期
!S1  = !IR7 & !IR6 & !IR5 & IR4 & IR3 & IR2 & T1   // ADD A, #II  T1 周期
!S0  = !IR7 & !IR6 & !IR5 & IR4 & IR3 & IR2 & T1   // ADD A, #II  T1 周期
```

### IR 寄存器（ABEL）

IR7..IR0 由指令寄存器提供，ABEL 表达式是：

```
[IR7..IR0] := [IBUS7..IBUS0];
[IR7..IR0].CE = !IREN;
[IR7..IR0].AR = !RST;
[IR7..IR0].CLK = CK;
```

### 周期计数器 RT1、RT0

- CPTH 每条指令最多有 4 个周期（T3、T2、T1、T0），可由两位 D 触发器（RT1、RT0）表示：

```
T3 = RT1 & RT0;
T2 = RT1 & !RT0;
T1 = !RT1 & RT0;
T0 = !RT1 & !RT0;
```

- RT1、RT0 构成一个带预置的减计数器，ABEL 表达式是：

```
WHEN !RT1 & !RT0 THEN {
  [RT1..RT0] := [CT1..CT0];
} ELSE {
  [RT1..RT0] := [RT1..RT0] - 1;
}
[RT1..RT0].CLK = CK;
[RT1..RT0].AR = !RST;
```

- 当 RT1、RT0 为 0 时，表示现执行的是本指令的最后一个周期，这个周期为取指周期；在取指时将 RT1、RT0 置为下一条指令的首个周期值；当 RT1、RT0 不为 0 时，将周期数减一。

### CT1、CT0 真值表

CT1、CT0 根据指令计算出，ABEL 表达式是：

```
TRUTH_TABLE([IBUS7,IBUS6,IBUS5,IBUS4,IBUS3,IBUS2] -> [CT1, CT0])
[ 0, 0, 0, 0, 0, 0] -> [ 0, 0];  // Fetch
[ 0, 0, 0, 0, 0, 1] -> [ 0, 0];  // UNDEF
[ 0, 0, 0, 0, 1, 0] -> [ 0, 0];  // UNDEF
[ 0, 0, 0, 0, 1, 1] -> [ 0, 0];  // UNDEF
[ 0, 0, 0, 1, 0, 0] -> [ 1, 0];  // ADD A, R?
[ 0, 0, 0, 1, 0, 1] -> [ 1, 1];  // ADD A, @R?
[ 0, 0, 0, 1, 1, 0] -> [ 1, 1];  // ADD A, MM
[ 0, 0, 0, 1, 1, 1] -> [ 1, 0];  // ADD A, #II
[ 0, 0, 1, 0, 0, 0] -> [ 1, 0];  // ADDC A, R?
[ 0, 0, 1, 0, 0, 1] -> [ 1, 1];  // ADDC A, @R?
[ 0, 0, 1, 0, 1, 0] -> [ 1, 1];  // ADDC A, MM
[ 0, 0, 1, 0, 1, 1] -> [ 1, 0];  // ADDC A, #II
[ 0, 0, 1, 1, 0, 0] -> [ 1, 0];  // SUB A, R?
[ 0, 0, 1, 1, 0, 1] -> [ 1, 1];  // SUB A, @R?
[ 0, 0, 1, 1, 1, 0] -> [ 1, 1];  // SUB A, MM
[ 0, 0, 1, 1, 1, 1] -> [ 1, 0];  // SUB A, #II
[ 0, 1, 0, 0, 0, 0] -> [ 1, 0];  // SUBC A, R?
[ 0, 1, 0, 0, 0, 1] -> [ 1, 1];  // SUBC A, @R?
[ 0, 1, 0, 0, 1, 0] -> [ 1, 1];  // SUBC A, MM
[ 0, 1, 0, 0, 1, 1] -> [ 1, 0];  // SUBC A, #II
[ 0, 1, 0, 1, 0, 0] -> [ 1, 0];  // AND A, R?
[ 0, 1, 0, 1, 0, 1] -> [ 1, 1];  // AND A, @R?
[ 0, 1, 0, 1, 1, 0] -> [ 1, 1];  // AND A, MM
[ 0, 1, 0, 1, 1, 1] -> [ 1, 0];  // AND A, #II
[ 0, 1, 1, 0, 0, 0] -> [ 1, 0];  // OR A, R?
[ 0, 1, 1, 0, 0, 1] -> [ 1, 1];  // OR A, @R?
[ 0, 1, 1, 0, 1, 0] -> [ 1, 1];  // OR A, MM
[ 0, 1, 1, 0, 1, 1] -> [ 1, 0];  // OR A, #II
[ 0, 1, 1, 1, 0, 0] -> [ 0, 1];  // MOV A, R?
[ 0, 1, 1, 1, 0, 1] -> [ 1, 0];  // MOV A, @R?
[ 0, 1, 1, 1, 1, 0] -> [ 1, 0];  // MOV A, MM
[ 0, 1, 1, 1, 1, 1] -> [ 0, 1];  // MOV A, #II
[ 1, 0, 0, 0, 0, 0] -> [ 0, 1];  // MOV R?, A
[ 1, 0, 0, 0, 0, 1] -> [ 1, 0];  // MOV @R?, A
[ 1, 0, 0, 0, 1, 0] -> [ 1, 0];  // MOV MM, A
[ 1, 0, 0, 0, 1, 1] -> [ 0, 1];  // MOV R?, #II
[ 1, 0, 0, 1, 0, 0] -> [ 1, 0];  // READ A, MM
[ 1, 0, 0, 1, 0, 1] -> [ 1, 0];  // WRITE MM, A
[ 1, 0, 0, 1, 1, 0] -> [ 0, 0];  // UNDEF
[ 1, 0, 0, 1, 1, 1] -> [ 0, 0];  // UNDEF
[ 1, 0, 1, 0, 0, 0] -> [ 0, 1];  // JC MM
[ 1, 0, 1, 0, 0, 1] -> [ 0, 1];  // JZ MM
[ 1, 0, 1, 0, 1, 0] -> [ 0, 0];  // UNDEF
[ 1, 0, 1, 0, 1, 1] -> [ 0, 1];  // JMP MM
[ 1, 0, 1, 1, 0, 0] -> [ 0, 0];  // UNDEF
[ 1, 0, 1, 1, 0, 1] -> [ 0, 0];  // UNDEF
[ 1, 0, 1, 1, 1, 0] -> [ 1, 0];  // _INT_
[ 1, 0, 1, 1, 1, 1] -> [ 1, 1];  // CALL MM
[ 1, 1, 0, 0, 0, 0] -> [ 0, 1];  // IN
[ 1, 1, 0, 0, 0, 1] -> [ 0, 1];  // OUT
[ 1, 1, 0, 0, 1, 0] -> [ 0, 0];  // UNDEF
[ 1, 1, 0, 0, 1, 1] -> [ 0, 1];  // RET
[ 1, 1, 0, 1, 0, 0] -> [ 0, 1];  // RR A
[ 1, 1, 0, 1, 0, 1] -> [ 0, 1];  // RL A
[ 1, 1, 0, 1, 1, 0] -> [ 0, 1];  // RRC A
[ 1, 1, 0, 1, 1, 1] -> [ 0, 1];  // RLC A
[ 1, 1, 1, 0, 0, 0] -> [ 0, 0];  // NOP
[ 1, 1, 1, 0, 0, 1] -> [ 0, 1];  // CPL A
[ 1, 1, 1, 0, 1, 0] -> [ 0, 0];  // UNDEF
[ 1, 1, 1, 0, 1, 1] -> [ 0, 1];  // RETI
[ 1, 1, 1, 1, 0, 0] -> [ 0, 0];  // UNDEF
[ 1, 1, 1, 1, 0, 1] -> [ 0, 0];  // UNDEF
[ 1, 1, 1, 1, 1, 0] -> [ 0, 0];  // UNDEF
[ 1, 1, 1, 1, 1, 1] -> [ 0, 0];  // UNDEF
```

### LOGIC ABEL 模块骨架

根据模型机提供的缺省指令系统，在 ispLEVER 软件开发环境中，参照下面 ABEL 格式的文件来设计组合逻辑控制器，来验证 4.1 实验的正确性。CPTH 实验仪上的组合逻辑控制器由一片 LC4256V-100 实现，通过开关 KC 切换；出厂时已下载的组合逻辑控制器文件 LOGIC 见随机光盘。

```abel
module LOGIC
Title 'LOGIC'
Declarations
XRD,FF PIN  istype 'COM';
EMWR PIN istype 'COM';
EMRD PIN istype 'COM';
PCOE PIN istype 'COM';
EMEN PIN istype 'COM';
IREN PIN istype 'COM';
EINT PIN istype 'COM';
ELP PIN  istype 'COM';
MAREN PIN istype 'COM';
MAROE PIN istype 'COM';
OUTEN PIN  istype 'COM';
STEN PIN istype 'COM';
RRD PIN istype 'COM';
RWR PIN istype 'COM';
CN PIN  istype 'COM';
FEN PIN istype 'COM';
X2 PIN  istype 'COM';
X1 PIN  istype 'COM';
X0 PIN  istype 'COM';
WEN PIN istype 'COM';
AEN PIN istype 'COM';
S2 PIN istype 'COM';
S1 PIN istype 'COM';
S0 PIN istype 'COM';
IBUS7 PIN ;
IBUS6 PIN ;
IBUS5 PIN ;
IBUS4 PIN ;
IBUS3 PIN ;
IBUS2 PIN ;
IBUS1 PIN ;
IBUS0 PIN ;
CK PIN ;
RST PIN;
RT1 PIN istype 'REG';
RT0 PIN istype 'REG';
CT1 PIN istype 'COM';
CT0 PIN istype 'COM';
MON PIN ;
IR7 NODE istype 'REG';
IR6 NODE istype 'REG';
IR5 NODE istype 'REG';
IR4 NODE istype 'REG';
IR3 NODE istype 'REG';
IR2 NODE istype 'REG';
IR1 NODE istype 'REG';
IR0 NODE istype 'REG';
T3 pin istype 'COM';
T2 pin istype 'COM';
T1 pin istype 'COM';
T0 pin istype 'COM';
Equations
// XRD
!XRD = IR7 & !IR6 & !IR5 & IR4 & !IR3 & !IR2 & T1;   // READ A, MM
// EMWR
!EMWR = IR7 & !IR6 & !IR5 & !IR4 & !IR3 & IR2 & T1 #  // MOV @R?, A
IR7 & !IR6 & !IR5 & !IR4 & IR3 & !IR2 & T1 ; // MOV MM, A
// EMRD
!EMRD = !IR7 & !IR6 & !IR5 & !IR4 & !IR3 & !IR2 & T0 #  // _FATCH_
!IR7 & !IR6 & !IR5 & !IR4 & !IR3 & IR2 & T0 #      // UNDEF
!IR7 & !IR6 & !IR5 & !IR4 & IR3 & !IR2 & T0 #      // UNDEF
!IR7 & !IR6 & !IR5 & !IR4 & IR3 & IR2 & T0 #      // UNDEF
!IR7 & !IR6 & !IR5 & IR4 & !IR3 & !IR2 & T0 #      // ADD A, R?
!IR7 & !IR6 & !IR5 & IR4 & !IR3 & IR2 & T2 #      // ADD A, @R?
!IR7 & !IR6 & !IR5 & IR4 & !IR3 & IR2 & T0 #     // ADD A, @R?
```

**—— 以下省略部分由学生自己完成（手册原文）——**

手册在此处省略了其余控制信号（PCOE、EMEN、IREN、EINT、ELP、MAREN、MAROE、OUTEN、STEN、RRD、RWR、CN、FEN、X2、X1、X0、WEN、AEN、S2、S1、S0）的完整表达式，本文件不补写。上述 MOV A，MM / MOV A，#II 与 ADD A，#II 的表达式见本文件前面小节，可作为补全的依据。

```abel
// Does not output when MON is high
XRD.OE = !MON & FF;
EMWR.OE = !MON & FF;
EMRD.OE = !MON & FF;
PCOE.OE = !MON & FF;
EMEN.OE = !MON & FF;
IREN.OE = !MON & FF;
EINT.OE = !MON & FF;
ELP.OE = !MON & FF;
MAREN.OE = !MON & FF;
MAROE.OE = !MON & FF;
OUTEN.OE = !MON & FF;
STEN.OE = !MON & FF;
RRD.OE = !MON & FF;
RWR.OE = !MON & FF;
CN.OE = !MON & FF;
FEN.OE = !MON & FF;
X2.OE = !MON & FF;
X1.OE = !MON & FF;
X0.OE = !MON & FF;
WEN.OE = !MON & FF;
AEN.OE = !MON & FF;
S2.OE = !MON & FF;
S1.OE = !MON & FF;
S0.OE = !MON & FF;
// Load IR register
[IR7..IR0] := [IBUS7..IBUS0];
[IR7..IR0].CE = !IREN;
[IR7..IR0].AR = !RST;
[IR7..IR0].CLK = CK;
// T counter
WHEN !RT1 & !RT0 THEN {
[RT1..RT0] := [CT1..CT0];
} ELSE {
[RT1..RT0] := [RT1..RT0] - 1;
}
[RT1..RT0].CLK = CK;
[RT1..RT0].AR = !RST;
// set T
T3 = RT1 & RT0;
T2 = RT1 & !RT0;
T1 = !RT1 & RT0;
T0 = !RT1 & !RT0;
//  constant for CT1,0 counter
TRUTH_TABLE ([IBUS7,IBUS6,IBUS5,IBUS4,IBUS3,IBUS2] -> [CT1, CT0])
（真值表全文见上一小节）
end LOGIC
```

## 5.2 用 CPLD 实现运算器功能（VHDL）

在 ispLEVER 软件开发环境中，可以参照下面 VHDL 格式的文件来设计运算器，来验证 2.2 实验的运算器功能，省略部分由学生自己完成。CPTH 实验仪上的运算器由一片 LC4256V-100 实现，出厂时已下载的运算器文件 ALU 见随机光盘，用户可自行修改以实现其功能。

```vhdl
library ieee;
use ieee.std_logic_1164.all;
USE IEEE.STD_LOGIC_UNSIGNED.ALL;

entity ALU is
PORT (
clk    : IN    STD_LOGIC;                        -- 时钟输入
rst       : IN    STD_LOGIC;                     -- 复位输入
AEN  :IN STD_LOGIC; -- A写允许
WEN  :IN STD_LOGIC; -- W写允许
S0   :IN STD_LOGIC;
S1   :IN STD_LOGIC;
S2   :IN STD_LOGIC; -- 运算器功能选择
X0   :IN STD_LOGIC;
X1   :IN STD_LOGIC;
X2   :IN STD_LOGIC; -- 寄存器输出控制
R_CY: BUFFER STD_LOGIC; -- 进位标志寄存器
R_Z : OUT STD_LOGIC; -- 零标志寄存器
FEN  :IN STD_LOGIC; -- 标志寄存器写允许
CN   :IN STD_LOGIC; -- 移位时是否带进位
RL0,RR7,JRC,JRZ:OUT STD_LOGIC;
D_BUS:INOUT STD_LOGIC_VECTOR(7 DOWNTO 0);
PC7,CY_IN:IN STD_LOGIC; -- 手动控制和手动进位
ALU :OUT STD_LOGIC_VECTOR(7 DOWNTO 0)
);
end;

architecture ALU of ALU is
-- 寄存器定义
SIGNAL A   : STD_LOGIC_VECTOR(7 DOWNTO 0);
SIGNAL W   : STD_LOGIC_VECTOR(7 DOWNTO 0);
-- 标志定义
SIGNAL CY  : STD_LOGIC; -- 本次运算进位标志
SIGNAL Z   : STD_LOGIC; -- 本次运算零标志
-- ALU运算器定义
SIGNAL T  : STD_LOGIC_VECTOR(8 DOWNTO 0);  -- 运算结果
begin
-- 寄存器 A
PROCESS(clk, rst, AEN)
BEGIN
IF rst = '0' THEN
A <= "00000000";
ELSIF AEN = '1' THEN
NULL;
ELSIF clk'EVENT AND clk = '1' THEN
A <= D_BUS;
END IF;
END PROCESS;
-- 寄存器 W
PROCESS(clk, rst, WEN)
BEGIN
IF rst = '0' THEN
W <= "00000000";
ELSIF WEN = '1' THEN
NULL;
ELSIF clk'EVENT AND clk = '1' THEN
W <= D_BUS;
END IF;
END PROCESS;
------------------
RL0<=CN AND R_CY WHEN PC7='0' ELSE
CN AND CY_IN;
RR7<=CN AND R_CY WHEN PC7='0' ELSE
CN AND CY_IN;
-------------------- ＡＬＵ运算，以下省略部分由学生自己完成．
………

-------------------------
JRZ <=R_Z  　WHEN PC7='0' ELSE 'Z';
JRC <=R_CY WHEN PC7='0' ELSE 'Z';
end ALU;
```

**注意**：手册中 ALU 的运算部分（S2S1S0 选择的 8 种运算、X2X1X0 选择的输出与移位、标志产生）被省略（"以下省略部分由学生自己完成"），本文件不补写。运算功能定义见 `module-experiments.md` 2.2 节（S2S1S0 运算表）与 2.3 节（移位门）。
