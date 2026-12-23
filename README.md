# MNS_JoyCon_Control
MATLAB-based magnetic robot rotation and translation control using Joy-Con and a Magnetic Navigation System (MNS).

> MATLAB-based Magnetic Robot Actuation using a Magnetic Navigation System

- **Period** : 2025.02 – 2025.04
- **Organization** : Kwangwoon University, Magnetic Robotics Lab
- **Role** : Research Intern
- **Tech Stack** : MATLAB, Serial Communication, Electromagnetics
  
전자기 코일로 구성된 MNS(Magnetic Navigation System)와 Joy-Con을 활용하여 자기 로봇의 회전 및 병진 운동을 제어하는 프로젝트입니다.

## 1. Overview

자기 로봇은 외부에서 발생시킨 자기장과 자기장 구배를 이용하여 물리적인 연결 없이 구동할 수 있습니다.

본 프로젝트에서는 MATLAB 환경에서 Joy-Con의 입력을 연속적으로 수신하고, 코일의 물리적 특성을 고려하여 인가 전압을 계산하는 제어 알고리즘을 구현하였습니다.

계산된 전압을 시리얼 통신을 통해 전원공급기(PSU)에 전달하여 자기 로봇의 회전 및 병진 운동을 제어합니다.

### Objectives

- 자기장 및 자기장 구배를 이용한 비접촉 구동
- Joy-Con 기반 직관적인 수동 제어
- 전자기학적 모델을 이용한 코일 인가 전압 계산
- MATLAB과 실제 전원공급기 간의 통신 구현
- 회전 및 병진 운동의 독립적인 제어

<p align="center">
  <img src="mns_coordinate.png" width="650">
</p>
<p align="center">
  <em>Experimental MNS platform and XYZ coordinate system</em>
</p>

## 2. My Contributions

- MNS 기초 제어 코드 분석 및 수정
- Joy-Con 입력과 코일 구동 명령 간의 매핑
- 코일 파라미터 기반 전류 및 전압 계산 알고리즘 구현
- 시리얼 통신 기반 다중 채널 전원공급기 제어
- 회전 및 병진 구동 모드의 독립적인 프로그램 구성
- 실제 MNS 장비를 활용한 자기 로봇 구동 실험
- 
## 3. System Architecture

```mermaid
flowchart LR
    A[Joy-Con] --> B[MATLAB]
    B --> C[Voltage Calculation]
    C --> D[Power Supply]
    D --> E[MNS Coils]
    E --> F[Magnetic Robot]
```

| Component | Specification |
|---|---|
| Development Environment | MATLAB |
| Input Device | Joy-Con |
| Power Supply | AMETEK CSW5550 |
| Communication | Serial Communication |
| Baud Rate | 115200 bps |
| Operating Mode | DC |
| Control Method | Manual Open-loop Control |

<p align="center">
  <img src="system_overview.png" width="750">
</p>
<p align="center">
  <em>Reference configuration of the Magnetic Navigation System</em>
</p>

## 4. Magnetic Navigation System

MNS는 균일 자기장과 자기장 구배를 생성하는 코일들로 구성됩니다.

균일 자기장은 자기 로봇의 방향을 제어하는 데 사용되며, 자기장 구배는 자기 로봇에 병진력을 발생시키는 데 사용됩니다.

### 4.1 Coil Configuration

| Coil | Description | Function |
|---|---|---|
| HC | Helmholtz Coil | Uniform Field |
| USCy | Uniform Saddle Coil (Y) | Uniform Field |
| USCz | Uniform Saddle Coil (Z) | Uniform Field |
| MC | Maxwell Coil | Gradient Field |
| GSC | Gradient Saddle Coil | Gradient Field |

현재 제어 프로그램에서는 HC, USCy, MC, GSC의 4개 코일 계통을 사용합니다.

<p align="center">
  <img src="coil_wiring.jpg" width="350">
</p>
<p align="center">
  <em>Coil Wiring and Hardware Connections</em>
</p>

### 4.2 Hardware Specifications

연구실 MNS 제작 자료에 기록된 실제 측정 사양입니다.

| Parameter | HC | USCy | USCz | MC | GSC |
|---|---:|---:|---:|---:|---:|
| Effective Radius [mm] | 200 | 170 | 137.5 | 200 | 168 |
| Resistance [Ω] | 8.4 | 11.1 | 9.2 | 6.3 | 10.4 |
| Inductance [mH] | 250 | 319 | 231 | 123.8 | 198 |

### 4.3 Control Parameters

MATLAB 제어 프로그램에서 전압 계산에 사용한 파라미터입니다.

| Parameter | HC | USCy | MC | GSC |
|---|---:|---:|---:|---:|
| Effective Radius [mm] | 200 | 170 | 200 | 168 |
| Number of Turns | 448 | 370 | 413 | 479 |
| Resistance [Ω] | 8.873 | 8.869 | 8.867 | 8.868 |

제어 코드의 저항 파라미터와 연구실 제작 자료의 실측 저항 사이에는 차이가 있으며, 정밀 제어를 위해서는 실제 구동 장비를 기준으로 추가 보정이 필요합니다.

## 5. Mathematical Model

### 5.1 Magnetic Torque

자기 모멘트를 갖는 자석에 외부 자기장이 인가되면 자기 토크가 발생합니다.

$$
\boldsymbol{\tau} = \mathbf{m} \times \mathbf{B}
$$

- $\boldsymbol{\tau}$ : Magnetic torque [N·m]
- $\mathbf{m}$ : Magnetic moment [A·m²]
- $\mathbf{B}$ : Magnetic flux density [T]

외부 자기장의 방향을 변화시켜 자기 로봇의 회전 운동을 유도합니다.

### 5.2 Magnetic Force

공간적으로 불균일한 자기장 내에서 자기 로봇에 작용하는 힘은 다음과 같습니다.

$$
\mathbf{F} = \nabla(\mathbf{m}\cdot\mathbf{B})
$$

- $\mathbf{F}$ : Magnetic force [N]
- $\nabla$ : Gradient operator

자기장 구배를 변화시켜 자기 로봇의 병진 운동을 유도합니다.

### 5.3 Voltage Calculation

제어 코드에서는 원형 코일 중심의 자기장 관계식을 이용한 근사 모델을 적용하였습니다.

$$
B = \frac{\mu_0 NI}{2r}
$$

목표 자기장에 필요한 전류는 다음과 같이 계산합니다.

$$
I = \frac{2rB}{\mu_0 N}
$$

옴의 법칙을 적용하여 전원공급기에 전달할 전압을 산출합니다.

$$
V = IR
$$

따라서 최종 전압 명령은 다음과 같습니다.

$$
V = \frac{2rRB}{\mu_0 N}
$$

| Symbol | Description | Unit |
|---|---|---|
| $B$ | Magnetic field command | T |
| $\mu_0$ | Vacuum permeability | H/m |
| $N$ | Number of turns | turns |
| $r$ | Effective radius | m |
| $R$ | Coil resistance | Ω |
| $I$ | Current | A |
| $V$ | Voltage | V |

현재 구현에서는 동일한 근사식을 각 코일의 구동 명령 변환에 사용합니다.
코일 형상별 정밀 자기장 모델과 자기장 구배에 대한 별도의 교정은 향후 개선 사항입니다.

## 6. Control Implementation

### 6.1 Rotation Control

**`main_rotation.m`**

Joy-Con의 두 축 입력을 이용하여 HC와 USCy 코일의 자기장 명령을 생성합니다.

```matlab
Bh  = joy(1) * 0.002;
Buy = joy(2) * 0.002;

Ih  = 2*rh*Bh/(mu0*Nh);
Iuy = 2*ruy*Buy/(mu0*Nuy);

Vh  = Rh*Ih;
Vuy = Ruy*Iuy;
```

각 코일에 인가되는 전압의 크기와 부호를 조절하여 평면 내 자기장 방향을 변화시킵니다.

| Power Supply | Channel | Coil |
|---|---|---|
| COM4 | CH1 | HC |
| COM3 | CH1 | USCy |

### 5.2 Translation Control

**`main_translation.m`**

Joy-Con의 나머지 두 축 입력을 이용하여 MC와 GSC 코일을 제어합니다.

```matlab
Bm = joy(3) * 0.01;
Bg = joy(4) * 0.01 - 0.0019925;

Im = 2*rm*Bm/(mu0*Nm);
Ig = 2*rg*Bg/(mu0*Ng);

Vm = Rm*Im;
Vg = Rg*Ig;
```

각 입력을 코일별 전압 명령으로 변환하여 자기 로봇의 병진 운동을 유도합니다.

| Power Supply | Channel | Coil |
|---|---|---|
| COM4 | CH2 | MC |
| COM4 | CH3 | GSC |

### 6.3 Input Processing

버튼을 길게 누를 경우 구동 상태가 반복적으로 전환되는 문제를 방지하기 위해 상승 에지 검출 방식을 적용하였습니다.

```matlab
if before_button == 0 && after_button == 1
    count = count + 1;
end
```

버튼 입력 횟수의 홀짝 여부를 이용하여 전압 명령의 활성화 상태를 결정합니다.

| Input | Function |
|---|---|
| joy(1) | HC control |
| joy(2) | USCy control |
| joy(3) | MC control |
| joy(4) | GSC control |
| B Button | Enable / Disable voltage commands |
| Start Button | Normal shutdown |

## 7. Repository Structure

```text
MNS_JoyCon_Control/
├── main_rotation.m
├── main_translation.m
├── jst.mexw64
└── README.md
```

| File | Description |
|---|---|
| main_rotation.m | 회전 구동 제어 프로그램 |
| main_translation.m | 병진 구동 제어 프로그램 |
| jst.mexw64 | 조이스틱 입력을 위한 MATLAB MEX 인터페이스 |

각 메인 프로그램에 필요한 코일 상수 선언, 통신 초기화, 전압 송신 및 정상 종료 처리를 포함하여 독립적으로 구성하였습니다.

## 8. Experimental Results

실제 MNS 장비를 활용하여 다음 동작을 확인하였습니다.

- Joy-Con 입력에 따른 코일 전압 명령 변화
- 외부 자기장에 의한 자기 로봇의 회전 운동
- 자기장 구배를 이용한 자기 로봇의 병진 운동
- MATLAB과 전원공급기 간의 시리얼 통신

기존 실험에서 구동 동작을 확인하였으며, 현재 저장소에 정리된 독립 실행 버전은 추가적인 하드웨어 검증이 필요합니다.

### 8.1 Real-Time Magnetic Field Command Monitoring

Joy-Con의 조작에 따라 각 코일의 목표 자기장과 인가 전압이
실시간으로 계산되는 과정을 MATLAB에서 확인하였습니다.

- Real-time joystick input acquisition
- Magnetic field command calculation
- Coil voltage calculation
- Real-time monitoring in MATLAB

https://github.com/user-attachments/assets/17c9ae52-51f6-49ad-9add-d26a7c2f363c


## 9. Limitations & Future Work

### Current Limitations

- 수동 개루프 제어에 따른 위치 및 방향 피드백 부재
- 이상적인 코일 근사 모델과 실제 자기장 분포 간의 차이
- 코일별 전기적 특성 및 출력 편차
- 비정상 종료 시 출력 차단 및 전압 제한 처리 보완 필요

### Future Work

- 코일별 실측 자기장 기반 모델 보정
- 단일 카메라 기반 자기 로봇의 위치 및 방향각 추정
- AprilTag 기반 영상 좌표계와 실제 좌표계 간의 변환
- 영상 피드백을 활용한 폐루프 제어
- 목표 경로 기반 자동 궤적 추종


## Acknowledgements

본 프로젝트는 광운대학교 Magnetic Robotics Lab의 연구실 인턴십 과정에서 수행하였습니다.

연구실에서 제공한 MNS 하드웨어, 기초 제어 코드 및 조이스틱 인터페이스를 기반으로 자기 로봇 구동을 위한 MATLAB 제어 프로그램을 구현하였습니다.
