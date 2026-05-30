# linuxLab

**안드로이드에서 가장 가볍게 [Claude Code](https://www.anthropic.com/claude-code)를 돌리는 방법.**

별도 리눅스 배포판(proot) 없이 **Termux에 Node.js를 직접 설치**해서 Claude Code를
실행합니다. proot 오버헤드가 없어 가장 빠르고, 디스크 사용량도 가장 작습니다(~150MB 내외).

> 🔒 이 저장소에는 **어떤 API 키·인증 토큰도 들어있지 않습니다.** 인증은 설치 후
> 첫 실행 때 구독(Pro/Max) OAuth 로그인으로 진행되며, 토큰은 기기의 `~/.claude`
> 에만 저장됩니다.

---

## 1. 사전 준비

### Termux 설치 (중요)

**반드시 [F-Droid](https://f-droid.org/packages/com.termux/) 또는
[GitHub Releases](https://github.com/termux/termux-app/releases) 버전을 설치하세요.**

> ⚠️ **Google Play 스토어의 Termux는 사용하지 마세요.** 오래되어 패키지 설치가
> 깨지고 Node.js 설치가 실패합니다.

설치 후 Termux를 한 번 실행해 둡니다.

### (선택) 기기 저장소 접근

Claude Code로 다운로드 폴더 등 기기 파일을 다루고 싶다면:

```bash
termux-setup-storage
```

---

## 2. 설치 (한 줄)

Termux 안에서 아래 한 줄을 실행하세요:

```bash
curl -fsSL https://raw.githubusercontent.com/GeneBaik9/linuxLab/main/setup.sh | bash
```

또는 저장소를 클론해서 실행:

```bash
pkg install -y git
git clone https://github.com/GeneBaik9/linuxLab.git
bash linuxLab/setup.sh
```

설치 스크립트는 **여러 번 실행해도 안전**합니다.

---

## 3. 실행 / 로그인

```bash
source ~/.bashrc   # 설치 직후 1회 (환경변수 적용)
claude             # Claude Code 실행
```

처음 실행하면 **OAuth 로그인 URL**이 표시됩니다. 그 URL을 브라우저로 열어
**Claude Pro/Max 구독 계정**으로 로그인하면 됩니다.

- URL이 자동으로 안 열리면: `termux-open-url <URL>` 또는 URL을 직접 복사해 브라우저에 붙여넣기.

로그인은 한 번만 하면 되고, 토큰은 `~/.claude`에 저장됩니다.

---

## 4. `setup.sh`가 하는 일

| 단계 | 내용 |
| --- | --- |
| 1. 환경 확인 | Termux 여부와 CPU 아키텍처 감지 |
| 2. 패키지 갱신 | `pkg update && pkg upgrade` |
| 3. 도구 설치 | `nodejs-lts`, `git`, `ripgrep` |
| 4. Claude Code | `npm install -g @anthropic-ai/claude-code` |
| 5. 환경 설정 | `~/.bashrc`에 `USE_BUILTIN_RIPGREP=0` 추가 (멱등) |
| 6. 안내 | 로그인 다음 단계 출력 |

> **왜 `USE_BUILTIN_RIPGREP=0`?** Claude Code가 번들한 ripgrep은 glibc용
> 바이너리라 Termux(bionic libc)에서 동작하지 않을 수 있습니다. 그래서 Termux용
> `ripgrep`을 따로 설치하고, Claude Code가 그 시스템 ripgrep을 쓰도록 합니다.

---

## 5. 트러블슈팅

**`claude: command not found`**
새 셸을 열거나 `source ~/.bashrc`를 실행하세요. npm 전역 bin 경로가 Termux PATH에
포함되어 있어야 합니다.

**검색(grep) 관련 에러 / ripgrep 오류**
`USE_BUILTIN_RIPGREP=0`이 적용됐는지 확인: `echo $USE_BUILTIN_RIPGREP` → `0`.
안 되어 있으면 `source ~/.bashrc`.

**Node 버전 에러**
Claude Code는 Node 18+ 가 필요합니다. `node --version` 확인 후 낮으면
`pkg upgrade nodejs-lts`.

**`pkg` 설치가 자꾸 실패**
Play 스토어 버전 Termux일 가능성이 큽니다. 위 [사전 준비](#1-사전-준비)대로
F-Droid/GitHub 버전으로 재설치하세요.

**OAuth 로그인 URL이 안 열림**
`termux-open-url <URL>`을 쓰거나, URL을 길게 눌러 복사해 브라우저에 붙여넣으세요.

---

## 6. 보안

- 이 저장소에는 **개인정보·API 키·인증 토큰이 일절 포함되지 않습니다.**
- 인증은 OAuth 첫 실행에 위임하므로 비밀값이 저장소에 들어갈 여지가 없습니다.
- `.gitignore`가 `.claude/`, `.env`, 키 파일 등을 무시해 실수 커밋을 방지합니다.

---

## 라이선스 / 기여

설계 배경은 [`docs/DESIGN.md`](docs/DESIGN.md) 참고. 이슈/PR 환영합니다.

---

<details>
<summary>English summary</summary>

**The lightest way to run Claude Code on Android.** Installs Node.js directly in
[Termux](https://github.com/termux/termux-app) (no proot distro) and then Claude Code.

1. Install Termux from **F-Droid or GitHub** (NOT Google Play — it's outdated).
2. In Termux, run:
   ```bash
   curl -fsSL https://raw.githubusercontent.com/GeneBaik9/linuxLab/main/setup.sh | bash
   ```
3. `source ~/.bashrc` then `claude`, and log in via the OAuth URL with your Claude
   Pro/Max account.

No API keys or tokens are stored in this repo; auth lives only in `~/.claude` on your
device. The script sets `USE_BUILTIN_RIPGREP=0` so Claude Code uses Termux's ripgrep
instead of its bundled glibc binary.

</details>
