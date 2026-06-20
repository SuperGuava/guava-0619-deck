# AI 시대, 배우는 법을 바꿔라 — 슬라이드 덱

한국보건의료정보원 강의(2026-06-19)용 단일 HTML 슬라이드 덱.
바닐라 HTML/CSS/JS, 외부 JS 라이브러리 없음, 오프라인 동작.

## 보기

- **웹**: GitHub Pages 배포본 (Settings → Pages에서 URL 확인)
- **로컬**: `site/index.html`을 브라우저로 열기

### 조작

| 키 | 동작 |
|---|---|
| `→` `←` `Space` `PageUp/Down` | 슬라이드 이동 |
| `F` | 전체화면 |
| `G` + 숫자 / URL `#7` | 슬라이드 점프 |
| `N` | 나레이션 재생/정지 · `C` 자막 토글 |

좌우 클릭존·모바일 스와이프 지원. 하단 프로그레스 바 + `현재/전체` 카운터.

## 구조

```
site/            웹 배포본 (index.html + media/)  ← GitHub Pages가 서빙
docs/            강의 기획·스펙·디자인 문서
scripts/         빌드 스크립트
```

## 두 가지 빌드

| 용도 | 산출물 | 특징 |
|---|---|---|
| **웹 배포** | `site/index.html` (231KB) + `site/media/` | 미디어 외부 파일 → 첫 로딩 빠름 |
| **공유(카톡/메일)** | `output/index.html` (90MB, 로컬) | 모든 미디어 base64 임베드 단일 파일 |

웹 배포본은 임베드 단일파일에서 미디어를 추출해 생성한다:

```bash
node scripts/deembed.js
```

`output/`, `assets/`(원본 231MB), `.env.local`(API 키)은 `.gitignore`로 제외 — 로컬 보관.
