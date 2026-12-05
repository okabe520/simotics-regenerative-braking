# 从岗位职责到制动验证

## 岗位样本

核对 21 条企业公开招聘说明，覆盖电驱控制、逆变器功率电子、嵌入式和电驱验证。样本用于判断岗位需要的证据，包含不同资历和时间窗口。

| # | 雇主与岗位 | 招聘说明中的代表性要求 |
|---|---|---|
| 1 | [Tesla Motor Controls Engineer](https://www.tesla.com/careers/search/job/motor-controls-engineer-vehicle-software-285028) | FOC、PWM、电流/电压传感、MATLAB/Simulink、实验室和整车验证 |
| 2 | [Tesla Powertrain Controls Engineer](https://www.tesla.com/careers/search/job/282106) | 再生制动与转矩分配，从控制模型到调试及标定 |
| 3 | [Tesla Drive Inverter Firmware Integration Engineer](https://www.tesla.com/careers/search/job/software-integration-engineer-drive-inverter-firmware-239741) | 故障模式、根因排查、验证计划、软硬件集成 |
| 4 | [Tesla Sr. Electronic Design Engineer, Drive Inverter](https://www.tesla.com/careers/search/job/sr-electronic-design-engineer-drive-inverter-262305) | 高压功率级、板级调试、可靠性验证 |
| 5 | [Tesla Staff Power Electronics Controls Engineer](https://www.tesla.com/careers/search/job/staff-power-electronics-controls-engineer-energy-products-283124) | 开关变换器动态模型、控制、SiL/HiL 和边界工况 |
| 6 | [Tesla Electrical Design Engineer Internship](https://www.tesla.com/careers/search/job/internship-electrical-design-engineer-vehicle-engineering-winter-spring-2027-278630) | 逆变器高低压部分、热管理、安全与电气验证 |
| 7 | [BETA Technologies Propulsion Test Engineer](https://job-boards.greenhouse.io/betatechnologiesinc/jobs/4515714009) | 旋转机械真实负载、电机/逆变器调试、转速和转矩闭环 |
| 8 | [Anduril Powertrain Integration & Test Engineer](https://job-boards.greenhouse.io/andurilindustries/jobs/5166318007) | 高压电驱、台架到在环的分层验证 |
| 9 | [Lucid Powertrain Manufacturing Test Engineer](https://job-boards.greenhouse.io/lucidmotors/jobs/4839183007) | 牵引逆变器与驱动总成的量产测试 |
| 10 | [Goken Electric Drive Unit Test Engineer](https://job-boards.greenhouse.io/gokenamericallc/jobs/4274988009) | 电机与逆变器测试计划、性能和硬件边界 |
| 11 | [Harbinger Powertrain Test Engineer](https://job-boards.greenhouse.io/harbingermotors/jobs/5259135007) | 电机测功、HiL、功率分析仪与 DAQ |
| 12 | [Zoox Firmware Validation Engineer](https://jobs.lever.co/zoox/4b00bf61-6547-4c50-be83-5d659176090b) | 传动、制动和驱动单元交互，HiL/测功机/整车 |
| 13 | [Apptronik Actuator Test Engineer](https://job-boards.greenhouse.io/apptronik/jobs/5988698004) | 电驱和功率级裕量、特性测试、验证自动化 |
| 14 | [Neon Aerospace Senior Motor Control Engineer](https://job-boards.greenhouse.io/neonaerospace/jobs/4232324009) | 电机与逆变器建模、FOC、MiL/SiL/HiL |
| 15 | [Archer Staff Power Electronics Engineer](https://job-boards.greenhouse.io/archer56/jobs/7741012003) | 变速电驱逆变器、开关器件、PWM 和电机控制 |
| 16 | [Space Kinetic Motor and Power Controls Engineer](https://job-boards.greenhouse.io/spacekinetic/jobs/5475104008) | 电机驱动、功率电子和控制固件集成 |
| 17 | [Apptronik Firmware Engineer, Actuation](https://job-boards.greenhouse.io/apptronik/jobs/6107174004) | FOC、转矩/电流控制、嵌入式和 SiL/HiL |
| 18 | [Pivotal Motor Controls Engineer II](https://jobs.lever.co/pivotal/9e6fe3e9-7668-483e-9273-85deb97eaff0) | 电机控制开发与验证，传感、控制架构和逆变器选型 |
| 19 | [Harbinger Firmware Engineer](https://job-boards.greenhouse.io/harbingermotors/jobs/5228131007) | 高频 FOC、嵌入式实现和实时仿真调试 |
| 20 | [General Matter Motor Controls Engineer](https://job-boards.greenhouse.io/generalmatter/jobs/5421345008) | 电机、变频器和运动系统，SiL/HiL 与台架验证 |
| 21 | [Harbinger Power Electronics Controls Engineer](https://job-boards.greenhouse.io/harbingermotors/jobs/5270193007) | 逆变器控制、C/C++ 与软件硬件集成 |

主要交集是电机/逆变器闭环、基于限值的控制和调试、从有关物理量验证故障前后。区分度来自解释哪个硬件约束在限制电机，而非列出参数名。与本次工程最贴的是 FOC、PWM、DC-link、regenerative braking、fault diagnosis、MATLAB/Simulink 及 validation。嵌入式 C、HiL 和台架测试也常出现在描述里，本项目的证据为开关级模型与软件仿真。

## 工程人员实际遇到的问题

- Siemens 用户报告 G120 在制动时不能按预想完成减速，官方支持给出 Vdc 调节长期保持斜坡可能触发 F07404 的条件。另一个用户报告 F30002 周期性复发，原帖未给出足够证据将该个案归因于回生。[G120 减速保持讨论](https://www.reddit.com/r/PLC/comments/wwbvyf/) · [G120 过压报告](https://click2electro.com/forum/sinamics-g120-drive/how-to-solve-f30002-in-siemens-g120-drive/) · [Siemens G120C Vdc-max 手册](https://support.industry.siemens.com/cs/attachments/49380904/SINAMICS_G120C_en-US.pdf#page=196)
- ODrive 用户记录了刹车时掉驱动与母线过压。PLC 工程讨论还记录了高惯量工位回零反转时的母线电压变化和电阻选型问题。Johnson Controls 服务通告提供工业变频器维护视角。各现场设备及电机身份独立。[ODrive 刹车讨论](https://discourse.odriverobotics.com/t/odrive-cuts-out-when-braking/6638) · [PLC 回零故障讨论](https://www.reddit.com/r/PLC/comments/1hgnbth/) · [Johnson Controls 服务通告](https://resources.vadhvac.com/Service%20Letters/Service%20Tip/st-014-2022%20dc%20bus%20overvoltage.pdf)

转化为验证目标：用正常和快速减速对照；测电机速度、斩波功率、电流和母线；先复现电源无法吸收制动能量导致的电压超限，再确认修复能完成受控停车。最后用已整定且可停车的固定斜坡作时间基准。电源、电阻、采样和上限在对照之间共享。行业价值是降低过压导致的驱动掉线、设备等待停稳和人工复位风险。
