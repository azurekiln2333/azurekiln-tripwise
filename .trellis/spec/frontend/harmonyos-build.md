# HarmonyOS Build Verification

## 1. Scope / Trigger

This contract applies when validating the Flutter HarmonyOS target or changing
`ohos/hvigorw.bat`. The wrapper is part of the Flutter build boundary and must
resolve the local DevEco Studio toolchain before application code is assessed.

## 2. Signatures

- Wrapper: `ohos/hvigorw.bat <hvigor task and options>`
- Flutter validation: `flutter build hap --debug`
- Direct smoke check: `cmd /c ohos\hvigorw.bat --help`

## 3. Contracts

- Optional environment key: `TRIPWISE_DEVECO_HOME`.
- Default DevEco root: `D:\ProgramFiles\Huawei\DevEco Studio`.
- Node executable: `%IDE_ROOT%\tools\node\node.exe`.
- Hvigor entrypoint: `%IDE_ROOT%\tools\hvigor\bin\hvigorw.js`.
- The wrapper must prepend `tools\ohpm\bin`, `tools\node`, and
  `tools\hvigor\bin` to `PATH` before invoking Hvigor.

## 4. Validation & Error Matrix

| Condition | Expected result |
| --- | --- |
| Default DevEco installation exists | `hvigorw.bat --help` exits successfully |
| `TRIPWISE_DEVECO_HOME` points to another valid installation | The override is used |
| Node or Hvigor path is missing | The wrapper exits with the tool error; it must not report an app-code failure |
| Full debug build succeeds | A signed debug HAP is produced under `build/ohos/hap/` |

## 5. Good / Base / Bad Cases

- Good: preserve backslashes in the batch file and quote paths containing spaces.
- Base: use the default local DevEco path when no override is configured.
- Bad: write `D:ProgramFiles...` or allow `\tools\node` to become tab/newline
  control characters; this produces misleading `ode` or invalid-path errors.

## 6. Tests Required

- Run `cmd /c ohos\hvigorw.bat --help` and assert Hvigor usage output.
- Run `flutter analyze` and `flutter test --no-pub` for Dart changes.
- Run `flutter build hap --debug` when the wrapper or HarmonyOS bridge changes.

## 7. Wrong vs Correct

### Wrong

```bat
set "IDE_ROOT=D:ProgramFilesHuaweiDevEco Studio"
set "NODE_EXE=!IDE_ROOT!\tools\node\node.exe"
```

### Correct

```bat
set "IDE_ROOT=D:\ProgramFiles\Huawei\DevEco Studio"
set "NODE_EXE=%IDE_ROOT%\tools\node\node.exe"
```
