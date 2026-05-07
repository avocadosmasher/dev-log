# dev-log

Claude Code 바이브 코딩 작업 기록 사이트.

**라이브:** https://avocadosmasher.github.io/dev-log/

---

## 사용 언어

| 언어 | 쓰이는 곳 |
|---|---|
| Markdown + YAML | 실제 로그 데이터 (`src/content/projects/*.md`) |
| TypeScript | 콘텐츠 스키마 정의 (`src/content.config.ts`) |
| Astro | 페이지 컴포넌트 (`.astro` 파일) |
| CSS | 스타일링 (`src/styles/global.css`) |
| PowerShell | 로그 추가 헬퍼 스크립트 |
| YAML | GitHub Actions 워크플로우 정의 |

---

## 패키지 / 모듈

**Astro v5** — 핵심 프레임워크.
- 마크다운 파일을 웹 페이지로 변환하는 데 특화
- 빌드 결과가 순수 HTML/CSS/JS (JavaScript 런타임 불필요)
- 콘텐츠 사이트에서 Next.js보다 훨씬 단순

**`astro:content` + `astro/loaders`** — Astro 내장 콘텐츠 시스템.
- `glob` 로더가 `src/content/projects/*.md` 파일들을 자동으로 읽음
- `content.config.ts`에서 각 마크다운의 frontmatter 필드 타입을 정의 (TypeScript 타입 자동 생성)
- `getCollection('projects')`로 페이지에서 모든 프로젝트 데이터를 가져옴

**Pretendard 폰트** (CDN) — 한국어에 최적화된 폰트. 로컬 설치 없이 CDN으로 로드.

**GitHub Actions** — push할 때마다 자동 빌드·배포. 별도 서버 불필요.

---

## 전체 워크플로우

```
마크다운 파일 편집
        ↓
  git push (main)
        ↓
GitHub Actions 실행
  npm ci         ← 패키지 설치
  npm run build  ← Astro가 마크다운 → HTML 변환
        ↓
  dist/ 폴더 → GitHub Pages 배포
        ↓
https://avocadosmasher.github.io/dev-log/ 업데이트
```

Astro 빌드가 하는 일:

1. `src/content/projects/*.md` 파일을 전부 읽음
2. frontmatter에 `draft: true`가 있으면 목록에서 제외
3. `src/pages/index.astro` → `/index.html` (프로젝트 카드 목록)
4. `src/pages/projects/[slug].astro` → `/projects/<slug>/index.html` (각 프로젝트 로그 페이지)
5. 결과물을 `dist/` 폴더에 정적 파일로 출력

---

## 관리 방법

### 새 프로젝트 시작할 때

```powershell
cd C:\Users\user\Desktop\dev-log
.\scripts\new-entry.ps1
# → [n] 선택 → 슬러그/이름/태그 입력 → 새 .md 파일 생성
```

### 기존 프로젝트에 오늘 작업 기록할 때

```powershell
.\scripts\new-entry.ps1
# → 번호 선택 → 오늘 날짜 템플릿 자동 추가 → VS Code로 열림
```

생성되는 템플릿:

```markdown
## 2026-05-07

**한 것:** 
**배운 것:** 
**다음에 할 것:** 
```

### 공개 / 비공개 전환

```yaml
# 숨기고 싶으면
draft: true

# 사이트에 공개하려면
draft: false
```

### 프로젝트 상태 변경

`src/content/projects/<slug>.md` frontmatter에서:

```yaml
status: active      # 진행중
status: completed   # 완료
status: paused      # 중단
```

### 배포

```powershell
git add .
git commit -m "작업 내용 요약"
git push  # → 자동 배포 (~40초)
```

---

## 로컬 개발

```powershell
npm run dev      # 개발 서버 시작 (localhost:4321)
npm run build    # 프로덕션 빌드
npm run preview  # 빌드 결과 로컬 미리보기
```

---

## 프로젝트 구조

```
dev-log/
├── src/
│   ├── content/
│   │   └── projects/          ← 프로젝트 로그 마크다운 파일
│   ├── content.config.ts      ← 콘텐츠 스키마 정의
│   ├── pages/
│   │   ├── index.astro        ← 프로젝트 목록 대시보드
│   │   └── projects/
│   │       └── [slug].astro   ← 개별 프로젝트 로그 페이지
│   ├── layouts/
│   │   └── Layout.astro       ← 공통 레이아웃
│   └── styles/
│       └── global.css         ← 다크 테마 스타일
├── scripts/
│   └── new-entry.ps1          ← 새 로그 항목 추가 스크립트
├── .github/
│   └── workflows/
│       └── deploy.yml         ← GitHub Pages 자동 배포
└── .claude/
    └── settings.json          ← Claude Code 세션 종료 훅
```

> 마크다운 파일이 데이터베이스, Astro가 렌더러, GitHub Actions가 배포 파이프라인.
> 코드 없이 마크다운만 편집하고 push하면 사이트가 자동으로 업데이트된다.
