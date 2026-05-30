# linuxLab 설계 문서

- 작성일: 2026-05-30
- 목표: **안드로이드에서 Claude Code를 돌릴 수 있는, 가장 경량화된 리눅스 환경**을 만든다.

## 1. 접근 방식

별도 리눅스 배포판(proot-distro)을 띄우지 않고 **Termux에 Node.js를 직접
설치**해서 Claude Code를 실행한다.

| 방식 | 디스크 | 성능 | 호환성 |
| --- | --- | --- | --- |
| **Termux + Node 직접 (채택)** | 가장 작음(~150MB) | 가장 빠름(proot 오버헤드 0) | 일부 glibc 도구 제약 |
| Alpine(proot) | 작음(~50MB 베이스) | proot 오버헤드 | musl 제약 |
| Debian(proot) | 큼(~500MB+) | proot 오버헤드 | 최고 |
| 독립 APK | - | - | 빌드/유지보수 부담 큼 |

가장 가볍고 빠른 **Termux + Node 직접** 방식을 채택한다. 단점인 glibc 호환성
제약은 ripgrep 우회 처리(아래 3-③)로 해소한다.

## 2. 산출물 구성

```
linuxLab/
├── setup.sh        # 한 줄 실행 자동 설치 스크립트
├── README.md       # 사전 준비 + 사용법 + 트러블슈팅 + 보안 안내
├── .gitignore      # 로컬 산출물/비밀파일 실수 커밋 방지
└── docs/
    └── DESIGN.md   # 이 문서
```

## 3. `setup.sh` 동작 흐름

1. **환경 확인** — Termux 여부, CPU 아키텍처 감지. 아니면 안내 후 종료.
2. **패키지 갱신** — `pkg update && pkg upgrade -y`.
3. **Node.js + 도구 설치** — `pkg install -y nodejs-lts git ripgrep`.
   - 함정: Claude Code가 번들한 ripgrep은 glibc 바이너리라 Termux(bionic)에서
     동작하지 않을 수 있다 → Termux용 `ripgrep`을 따로 설치하고
     `USE_BUILTIN_RIPGREP=0` 환경변수로 시스템 ripgrep을 쓰게 한다.
4. **Claude Code 설치** — `npm install -g @anthropic-ai/claude-code`.
5. **환경 설정** — 환경변수를 `~/.bashrc`에 멱등하게 추가(마커 블록으로 중복 방지).
6. **다음 단계 안내** — `claude` 실행 → OAuth URL로 Pro/Max 로그인 안내 출력.

**멱등성**: 여러 번 실행해도 안전하다(이미 설치/설정된 건 건너뜀).

## 4. 인증 방식

- **구독 로그인(Pro/Max, OAuth)** 을 사용한다.
- 스크립트는 설치만 하고, 인증은 **첫 실행(`claude`) 시 사용자가 직접** 한다.
- 따라서 **저장소에 어떤 비밀값도 들어가지 않는다.** OAuth 토큰은 기기의
  `~/.claude`에만 저장되며 저장소와 무관하다.

## 5. 제약 / 보안 원칙

- 이 저장소는 **공개(public)** 이다. 문서를 누구나 따라할 수 있게 작성한다.
- **개인정보·API 키·인증 토큰은 절대 커밋하지 않는다.** `.gitignore`로 사고를
  방지하고, 인증은 OAuth 첫 실행에 위임해 비밀값이 저장소에 들어갈 여지를 없앤다.
