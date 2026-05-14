# Gemini CLI 프로젝트 컨텍스트 (GEMINI.md)

이 프로젝트는 구글 클라우드 기반 실습 환경(GCP)을 위해 설계된 다중 계층(Multi-tier) 웹 애플리케이션입니다. 표준적인 **WEB-WAS-DB** 아키텍처를 따르며, 확장성 및 부하 분산 테스트를 위한 전용 부하 생성 에이전트(Stress Agent)를 포함하고 있습니다.

## 프로젝트 개요

-   **목적:** 구글 클라우드 부하 분산, systemd를 이용한 백엔드 서비스 관리, 데이터베이스 상호작용 등을 시연하기 위한 클라우드 교육 실습용 데모 애플리케이션입니다.
-   **아키텍처:**
    -   **Web Tier:** 정적 자산을 호스팅하고 API 요청을 위한 역방향 프록시(Reverse Proxy) 역할을 하는 Nginx 서버.
    -   **WAS Tier:** 비즈니스 로직(인증, 사용자 관리 등)을 처리하는 Go 기반 애플리케이션 (`myapp`).
    -   **Stress Agent:** CPU/메모리 부하를 시뮬레이션하는 데 사용되는 별도의 서비스 (`myweb`).
    -   **Database:** WAS 계층에서 사용하는 백엔드 데이터베이스 (기본 IP: `10.0.2.0`).

## 주요 기술 스택

-   **Backend:** Go (컴파일된 바이너리 `myapp`, `myweb`).
-   **Frontend:** HTML5, CSS3, JavaScript (jQuery, FontAwesome).
-   **Server:** Nginx.
-   **OS/Infrastructure:** Linux (Ubuntu), 서비스 오케스트레이션을 위한 systemd.

## 디렉토리 구조

```text
C:\Users\ciel7\Desktop\GCP\labfiles\
├── web/                # 정적 프론트엔드 자산 (HTML, CSS, JS, 이미지)
│   ├── index.html      # 랜딩 페이지 (구글 클라우드 테마) 및 부하 테스트 트리거
│   ├── login.html      # 사용자 로그인 페이지 (GCP 블루 테마)
│   ├── signup.html     # 사용자 회원가입 페이지 (GCP 블루 테마)
│   └── assets/         # CSS, JS 및 웹폰트
├── default             # Nginx 설정 파일
├── myapp               # WAS 백엔드 바이너리 (Go)
├── myweb               # 부하 생성 에이전트 바이너리 (Go)
├── setup_was.sh        # WAS 계층 배포 스크립트
└── setup_web.sh        # Web 계층 배포 스크립트
```

## API 엔드포인트

Nginx 프록시는 요청을 다음과 같이 라우팅합니다:

-   `GET /api/hostname`: 백엔드 인스턴스의 호스트 이름을 반환합니다 (`myapp`으로 라우팅).
-   `GET /api/stress`: 인스턴스에 10분간 부하 테스트를 트리거합니다 (`myweb`으로 라우팅).
-   `POST /api/login`: 사용자 인증을 처리합니다 (`myapp`으로 라우팅).
-   `POST /api/signup`: 신규 사용자 등록을 처리합니다 (`myapp`으로 라우팅).

## 빌드 및 실행 방법

### Web 계층 설정
웹 서버 및 부하 생성 에이전트를 설정하려면:
```bash
bash setup_web.sh
```
이 스크립트는 다음 작업을 수행합니다:
1.  기존 `myweb` 서비스를 정리합니다.
2.  정적 파일들을 `/var/www/html`로 복사합니다.
3.  `default` 파일을 사용하여 Nginx를 설정합니다.
4.  `myweb`을 systemd 서비스로 등록합니다.

### WAS 계층 설정
백엔드 애플리케이션을 설정하려면:
```bash
bash setup_was.sh
```
이 스크립트는 다음 작업을 수행합니다:
1.  기존 `myapp` 서비스를 정리합니다.
2.  `myapp`을 위한 systemd 서비스 파일을 생성합니다.
3.  `DB_HOST` 환경 변수를 통해 데이터베이스 호스트를 설정합니다 (기본값: `10.0.2.0`).
4.  서비스를 시작하고 활성화합니다.

## 개발 컨벤션 및 참고 사항

-   **배포:** Ubuntu 인스턴스 배포 시 제공된 `.sh` 스크립트를 사용하십시오.
-   **설정:** Nginx 설정은 `default` 파일을 통해 관리됩니다. 토폴로지가 변경되면 `proxy_pass` 지시어를 내부 IP에 맞게 업데이트하십시오.
-   **로깅:**
    -   `myapp` 로그는 `app.log`에 저장됩니다.
    -   Nginx 로그는 `/var/log/nginx/`에 저장됩니다.
-   **UI 테마:** 모든 프론트엔드 문구와 테마는 구글 클라우드(GCP) 수업에 맞춰 업데이트되었습니다 (Compute Engine, Cloud SQL, Cloud Storage 등).
-   **업데이트:** 이 파일은 프로젝트의 구조나 기능이 변경될 때마다 자동으로 갱신됩니다.
