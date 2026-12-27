# MCU_dev_setting for VS Code

새 PC 에 VSCode 기반 MCU 펌웨어 개발 환경을 설치하는 도구다. 제조사에 묶이지 않는다. ST, NXP, TI, AMD Zynq PS 와 J-Link 를 같은 방법으로 준비한다.

## 사용법 (Windows)

Git 이나 Python 이 없어도 된다. 명령어를 몰라도 된다.

### 1. 받기

1. 이 페이지 위쪽의 초록색 **Code** 버튼을 누르고 **Download ZIP** 을 누른다.
2. 받은 zip 파일을 오른쪽 클릭하고 **압축 풀기** 를 누른다. 압축을 풀지 않고 zip 안에서 실행하면 동작하지 않는다.

### 2. 설치

1. 푼 폴더 안의 **`setup.bat`** 을 더블클릭한다.
   - `Windows의 PC 보호` 창이 나오면 **추가 정보 > 실행** 을 누른다.
2. Git 과 Python 최신 버전을 먼저 설치한다. 이미 있으면 다음으로 넘어간다.
   - `이 앱이 변경할 수 있도록 허용하시겠어요?` 가 나오면 **예** 를 누른다.
3. 쓰는 제조사의 번호를 적고 Enter 를 누른다. 여러 개면 `1 2` 처럼 띄어 쓴다. ([아래 표](#제조사를-몇-개-쓰는지에-따라-고르기))
4. J-Link 가 있으면 `y`, 없으면 `n` 을 적고 Enter 를 누른다.
5. 끝날 때까지 기다린다. 받는 파일이 커서 시간이 걸린다.

제조사 사이트에서 직접 받아야 하는 도구는 다운로드 페이지가 열린다. 설치한 뒤 `setup.bat` 을 다시 실행한다. 여러 번 실행해도 되고, 있는 것은 건너뛴다.

> 설치 중 winget 패키지와 ST 번들의 사용권에 동의한 것으로 처리한다.

### 제조사를 몇 개 쓰는지에 따라 고르기

쓰는 제조사만 고르면 된다. 순서는 상관없고, 몇 개를 고르든 설치 방법은 같다.

| 경우 | 예 | `setup.bat` 에서 적는 번호 | 명령줄로 할 때 |
|---|---|---|---|
| 하나 | ST | `1` | `.\setup.bat stm32` |
| 둘 | ST, NXP | `1 2` | `.\setup.bat stm32 nxp` |
| 셋 | ST, NXP, TI | `1 2 3` | `.\setup.bat stm32 nxp ti` |
| 전부 | 모든 제조사 | `6` | `.\setup.bat all` |

**J-Link 는 제조사가 아니라 디버거다.** 어느 제조사와 써도 같은 J-Link 소프트웨어 하나만 설치한다. 가지고 있으면 이렇게 더한다.

- `setup.bat` 을 더블클릭했을 때: J-Link 질문에 `y` 를 적는다.
- 명령줄로 할 때: 맨 뒤에 `jlink` 를 붙인다. 예: `.\setup.bat stm32 nxp jlink`
- 전부(`6`, `all`)를 고르면 J-Link 도 들어 있어서 따로 묻지 않는다. C# 용 .NET SDK 도 함께 설치한다.

나중에 제조사가 늘면 `setup.bat` 을 다시 실행해 새 번호만 고른다. 이미 설치한 것은 그대로 둔다.

명령줄에서 쓰는 이름은 `stm32`, `nxp`, `ti`, `zynq` (Zynq-7000), `zynqmp` (Zynq UltraScale+), `jlink` 다.

### 3. 결과 보기

마지막 줄이 `준비 완료.` 면 끝이다. `남은 것:` 이 나오면 거기 적힌 것만 해결하고 다시 실행한다.

### 4. VSCode 에서 쓰기

VSCode 와 터미널을 새로 열고 (환경변수 반영) 펌웨어 프로젝트 폴더를 연다. STM32 프로젝트는 ST 확장이 필요한 툴체인을 받겠다고 물으면 허용한다.

J-Link 로 디버그할 때는 프로젝트의 `.vscode/launch.json` 에 다음과 같이 적는다. `device` 는 [SEGGER 의 장치 이름](https://www.segger.com/supported-devices/)을, `executable` 은 빌드 결과를 적는다.

```json
{
  "version": "0.2.0",
  "configurations": [
    {
      "name": "Debug (J-Link)",
      "type": "cortex-debug",
      "request": "launch",
      "servertype": "jlink",
      "device": "STM32H743ZI",
      "interface": "swd",
      "cwd": "${workspaceFolder}",
      "executable": "${workspaceFolder}/build/app.elf",
      "runToEntryPoint": "main"
    }
  ]
}
```

## 점검만

```bash
python tools/setup_tools.py stm32 jlink    # 무엇이 있고 없는지만 본다
python tools/setup_tools.py --list         # 그룹 목록
```

Linux 와 macOS 는 `python3 tools/setup_tools.py --install <그룹>` 을 쓴다. 툴체인과 OpenOCD 는 받아서 풀고, 나머지는 설치 명령을 알려 준다.

## 그룹

| 그룹 | 자동 설치 | 직접 설치 (페이지를 열어 준다) |
|---|---|---|
| 공통 (항상) | Git, CMake, Ninja, Arm GNU Toolchain 15.2.Rel1, OpenOCD 0.12.0-7, VSCode, `cpptools`, `cortex-debug` | |
| `stm32` | STM32CubeIDE for VSCode 확장 | |
| `jlink` | SEGGER J-Link (제조사와 상관없이 하나) | |
| `nxp` | MCUXpresso for VSCode 확장 | LinkServer (MCU-Link, LPC-Link2) |
| `ti` | | Code Composer Studio (XDS110), UniFlash |
| `zynq` | | Vitis Embedded (Zynq-7000, Cortex-A9) |
| `zynqmp` | `aarch64-none-elf` GCC | Vitis Embedded (Zynq UltraScale+, Cortex-A53) |
| `dotnet` | .NET SDK 10 (C# PC 프로그램용) | |

오른쪽 도구는 winget 에 없고 제조사 사이트에서 받아야 한다. 설치한 뒤 다시 실행하면 찾아낸다.

zip 도구는 `C:\Dev\Tools` 에 푼다. 바꾸려면 `-ToolsDir D:\tools` 를 준다.

## 컴파일러와 프로브

| 대상 | 컴파일러 | 제조사 프로브 | J-Link |
|---|---|---|---|
| STM32 | `arm-none-eabi` | ST-LINK | 가능 |
| NXP LPC, i.MX RT, MCX | `arm-none-eabi` | MCU-Link, LPC-Link2 | 가능 |
| TI MSPM0 | `arm-none-eabi` | XDS110 | 가능 |
| TI C2000, MSP430 | CCS 에 든 TI 컴파일러 (Arm 이 아니다) | XDS110, MSP-FET | 확인하지 않음 |
| Zynq-7000 PS | `arm-none-eabi` (`-mcpu=cortex-a9`) | AMD 케이블 | 가능 (장치 이름을 정확히 고른다) |
| Zynq UltraScale+ PS | `aarch64-none-elf` | AMD 케이블 | 확인하지 않음 |

## 프로젝트에 넣어 쓰기

`tools` 폴더를 펌웨어 저장소에 복사하고 `tools/project.json` 만 고친다. 그러면 새 PC 에서 그룹을 적지 않아도 되고, 설치 뒤 첫 빌드까지 한다.

```json
{
  "groups": ["stm32", "jlink"],
  "cube_project": "Firmware",
  "files": [
    { "url": "https://example.com/MCU.svd", "dest": "Firmware/tools/svd/MCU.svd" }
  ],
  "build": [
    {
      "title": "펌웨어 (Debug)",
      "cwd": "Firmware",
      "commands": [["cmake", "--preset", "Debug"], ["cmake", "--build", "--preset", "Debug"]],
      "output": "Firmware/build/Debug/app.elf"
    }
  ]
}
```

| 항목 | 뜻 |
|---|---|
| `groups` | 그룹을 적지 않았을 때 설치할 것 |
| `cube_project` | STM32 만. STM32CubeIDE for VSCode 의 `.settings` 가 있는 폴더. 거기 적힌 버전 그대로 ST GCC, CubeProgrammer, ST-LINK GDB 서버를 받는다 |
| `files` | 받아 둘 파일 (SVD 등) |
| `build` | 빌드 명령과 결과 파일. `"os": "Windows"` 를 넣으면 그 OS 에서만 빌드한다 |

도구를 더하거나 버전을 올릴 때는 `tools/devtools.json` 을 고친다. zip 도구는 `url` 과 `sha256` 을 함께 바꾼다.

## 막혔을 때

| 증상 | 할 일 |
|---|---|
| `winget 이 없다` | 열린 Microsoft Store 에서 **앱 설치 관리자** 를 설치하고 `setup.bat` 을 다시 실행한다 |
| 설치했는데 `없음` 으로 나온다 | 새 터미널에서 다시 실행한다 |
| `cube 를 찾지 못했다` | VSCode 를 한 번 열어 STM32 확장 설치를 끝낸 뒤 다시 실행한다 |
| `가 이미 있지만 쓸 수 없는 버전이다` | 적힌 폴더의 이름을 바꾼 뒤 다시 실행한다 |
| `SHA-256 이 다르다` | 다시 실행한다. 계속되면 회사 프록시나 백신이 파일을 바꾸는지 확인한다 |

## 확인한 범위

- **Linux**: 빈 환경에서 툴체인, OpenOCD, ST 번들(GCC, CMake, Ninja) 설치와 STM32H7 펌웨어 빌드.
- **Windows (Wine 으로 시험)**: 툴체인과 OpenOCD 설치, PATH 등록, 컴파일러 실행.
- **설치 순서와 번호 메뉴 (PowerShell 7, 가짜 winget 으로 시험)**: Git 과 Python 이 없을 때 설치, 있을 때 건너뛰기, 설치 실패 안내.
- **아직 확인하지 않음**: 실제 Windows PC 에서의 `setup.bat`, winget, VSCode 확장, ST 번들 설치. macOS. 보드 연결과 디버그.
