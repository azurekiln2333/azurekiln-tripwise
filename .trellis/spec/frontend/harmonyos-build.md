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

## Scenario: App-Local Image Bridge

### 1. Scope / Trigger

Use this contract when ArkTS copies picker results into the app sandbox, reads
saved images for Flutter, or removes unreferenced files.

### 2. Signatures

- `fs.openSync(path, mode)` returns a `File` object with numeric `File.fd`.
- `fs.readSync(fd, buffer, options)` and `fs.copyFileSync(src, dest)` accept
  numeric descriptors; `fs.closeSync` accepts either a descriptor or `File`.
- The Flutter bridge exchanges safe relative paths such as
  `images/<generated-name>`; bytes stay in the app files directory and ZIP.

### 3. Contracts

- Pass `file.fd` to APIs typed for `number`; do not pass the returned `File`
  object to `readSync` or `copyFileSync`.
- Close every opened descriptor in `finally`.
- When a `catch` must rethrow in ArkTS, throw a concrete `Error`, not the
  caught value whose type may be arbitrary.
- Cleanup receives references from every saved trip and only removes image
  files absent from that set after JSON persistence succeeds.

### 4. Validation & Error Matrix

| Condition | Behavior |
|---|---|
| Image picker is cancelled | Return an empty path list |
| Image path is invalid | Return null/false without accessing outside `images/` |
| File operation fails | Close opened descriptors and return the bridge's failure value |
| Delete sees an already missing file | Treat it as already removed |
| Delete fails while the file remains accessible | Report failure; do not claim cleanup succeeded |

### 5. Good / Base / Bad Cases

- Good: keep descriptors numeric at `readSync` / `copyFileSync` boundaries and
  close them in `finally`.
- Base: the picker returns no images and no files are created.
- Bad: pass `fs.openSync(...)` directly to a numeric API or rethrow an unknown
  caught value.

### 6. Tests Required

- Run `flutter build hap --debug` after changing the bridge.
- On HarmonyOS, verify one image can be picked, read, replaced, and deleted
  after its last saved reference is removed.

### 7. Wrong vs Correct

#### Wrong

```ts
const fd: number = fs.openSync(path, fs.OpenMode.READ_ONLY);
fs.readSync(fd, buffer);
```

#### Correct

```ts
const fd: number = fs.openSync(path, fs.OpenMode.READ_ONLY).fd;
fs.readSync(fd, buffer);
```
