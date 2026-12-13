# Deftech Vacancies Telegram Bot

[![CI](https://github.com/PetrenkoAnton/deftech-vacancies-tgbot/actions/workflows/ci.yml/badge.svg)](https://github.com/PetrenkoAnton/deftech-vacancies-tgbot/actions/workflows/ci.yml)
[![Go Version](https://img.shields.io/badge/go-1.24-blue)](https://golang.org/)

A Telegram bot that fetches and manages vacancies from [deftech.dou.ua/jobs](https://deftech.dou.ua/jobs) (with database persistence). Features interactive deep links for vacancy and company navigation with automatic message cleanup. Built with SOLID principles and clean architecture.

## Features

- **Job Sources**:
  - [deftech.dou.ua/jobs](https://deftech.dou.ua/jobs) (with database persistence)

- **Commands**:
   - `/get_saved_visible` - Get visible saved vacancies only (from database)
   - `/fetch_newest` - Fetch and post only new deftech vacancies (from first 2 pages, saves to database)
   - `/fetch_latest` - Fetch and display latest deftech vacancies (from first 2 pages, no saving; limited by `LIMIT`, chunked by `COMPANIES_PER_MESSAGE`)
   - `/get_saved_latest` - Get all saved vacancies with hide/show controls
   - `/get_companies` - Show all companies with vacancy counts (company names are clickable deep links)
   - `/hide_all` - Hide all visible vacancies
   - `/clear_saved` - Clear hidden vacancies from database
   - `/build_version` - Show current build version

- **Automatic Posting**:
  - Configurable periodic fetching and posting of **new** deftech vacancies to the admin
  - Also posts each new vacancy as a separate message to a Telegram public/channel when `PUBLIC_CHAT_ID` is set
  - Posts new vacancies and saved vacancies that reappear after `VACANCY_REPOST_THRESHOLD_DAYS`; logs otherwise
  - Set `INTERVAL` in minutes to enable automatic vacancy updates
  - Fetches from the first 2 pages of job listings for comprehensive coverage
  - **New**: Automatic postings now include common action buttons for immediate interaction

- **Message Batching**:
  - Vacancy lists (`/fetch_latest`, `/get_saved_latest`) are split into messages of `COMPANIES_PER_MESSAGE` items
  - Company lists are split into the same configurable chunk size (default 25)
  - Helps manage Telegram's message length limits and improves readability

- **Security**:
  - All bot commands require admin authorization
  - Centralized middleware checks `ADMIN_ID` for all requests
  - Unauthorized users receive access denied messages

- **Architecture**:
  - Built with SOLID principles and clean architecture
  - Dependency injection for testability and maintainability
  - Interface-based design for extensibility
  - Separated concerns into focused services

## Prerequisites

- Go 1.24.0+
- Telegram Bot Token from [@BotFather](https://t.me/BotFather)

## Setup

1. Clone and install:
```bash
git clone https://github.com/PetrenkoAnton/deftech-vacancies-tgbot.git
cd deftech-vacancies-tgbot
go mod download
```

2. Configure `.env`:
```bash
cp .env.example .env
```
```bash
BOT_TOKEN=  # From @BotFather
ADMIN_ID=   # Your Telegram user ID (get from @userinfobot)
INTERVAL=1  # Posting interval in minutes
PUBLIC_CHAT_ID=  # Telegram public/channel chat ID for auto-posting new vacancies (e.g. -1001234567890)
DEFTECH_URL="https://deftech.dou.ua/jobs/?city=%D0%9A%D0%B8%D1%97%D0%B2" # Deftech vacancies URL
DB_NAME="deftech-tgbot.db"
LIMIT=50    # Max vacancies to display in /fetch_latest and saved lists (20-200)
COMPANIES_PER_MESSAGE=25 # Items per message for vacancy and company lists (1-100)
VACANCY_REPOST_THRESHOLD_DAYS=30 # Minimum days before a saved vacancy that reappears can be reposted again (default 30)
```

## Raspberry Pi Deployment

For deploying the bot on a Raspberry Pi (ARM64), follow these steps:

### Prerequisites
- Raspberry Pi with SSH access
- SSH key pair configured for passwordless login
- Go installed on the local machine for cross-compilation

### Configuration
Update the Raspberry Pi connection details in `.env`:
```bash
PI_HOST=       # e.g., "192.168.1.100"
PI_USER=       # e.g., "pi"
PI_KEY=        # e.g., "$HOME/.ssh/id_rsa"
PI_ROOT_PATH=  # e.g., "/home/pi/deftech-tgbot"
PI_LOG_FILE=   # e.g., "deftech-tgbot.log"
PI_BINARY=     # e.g., "deftech-tgbot-rpi"
```

For production deployment, create a `.prod.env` file by copying `.env` and updating it with production values (e.g., production BOT_TOKEN, ADMIN_ID, etc.). The deployment scripts will use `.prod.env` if available, otherwise `.env`.

### Deployment Steps
1. **Build for ARM64**:
   ```bash
   ./_rpi_scripts/build_for_rpi.sh
   ```

2. **Copy binary and environment file to Raspberry Pi**:
   ```bash
   ./_rpi_scripts/copy_bin_to_rpi.sh
   ```

3. **Set up Raspberry Pi (logrotate and auto-start service)**:
   ```bash
   ./_rpi_scripts/setup_rpi.sh
   ```

4. **Start the bot** (initial start, or restart later):
   ```bash
   ./_rpi_scripts/start_bot_on_rpi.sh
   ```

5. **Stop the bot**:
   ```bash
   ./_rpi_scripts/stop_bot_on_rpi.sh
   ```

6. **View logs** (live updates):
   ```bash
   ./_rpi_scripts/view_logs_rpi.sh
   ```

### Database Management
- **Copy database to Pi**:
  ```bash
   ./_rpi_scripts/copy_db_to_rpi.sh
  ```

- **Copy database from Pi to local** (with timestamp prefix):
  ```bash
   ./_rpi_scripts/copy_db_from_rpi.sh
  ```

### Notes
- All scripts source the `.env` file for configuration.
- Ensure SSH key authentication is set up between your local machine and the Raspberry Pi.
- The `setup_rpi.sh` script configures logrotate for 10 MB log limits (using `logrotate.conf` as template) and sets up a systemd service for auto-start on reboot with automatic recovery after failures.
- Logs are written to `deftech-tgbot.log` on the Pi.

For production deployment, create a `.prod.env` file by copying `.env` and updating it with production values (e.g., production BOT_TOKEN, ADMIN_ID, etc.). The deployment scripts will use `.prod.env` if available, otherwise `.env`.

### Deployment Steps
1. **Build for ARM64**:
   ```bash
   ./_rpi_scripts/build_for_rpi.sh
   ```

2. **Copy binary and environment file to Raspberry Pi**:
   ```bash
   ./_rpi_scripts/copy_bin_to_rpi.sh
   ```

3. **Set up Raspberry Pi (logrotate and auto-start service)**:
   ```bash
   ./_rpi_scripts/setup_rpi.sh
   ```

4. **Start the bot** (initial start, or restart later):
   ```bash
   ./_rpi_scripts/start_bot_on_rpi.sh
   ```

5. **Stop the bot**:
   ```bash
   ./_rpi_scripts/stop_bot_on_rpi.sh
   ```

6. **View logs** (live updates):
   ```bash
   ./_rpi_scripts/view_logs_rpi.sh
   ```

### Database Management
- **Copy database to Pi**:
  ```bash
   ./_rpi_scripts/copy_db_to_rpi.sh
  ```

- **Copy database from Pi to local** (with timestamp prefix):
  ```bash
   ./_rpi_scripts/copy_db_from_rpi.sh
  ```

### Notes
- All scripts source the `.env` file for configuration.
- Ensure SSH key authentication is set up between your local machine and the Raspberry Pi.
- The `setup_rpi.sh` script configures logrotate for 10 MB log limits (using `logrotate.conf` as template) and sets up a systemd service for auto-start on reboot with automatic recovery after failures.
- Logs are written to `deftech-tgbot.log` on the Pi.

## Usage

Build and run locally:
```bash
go build -o _bin/deftech-tgbot .
./_bin/deftech-tgbot
```

Or use the convenience script (auto-builds to `_bin/` and tests briefly):
```bash
./build_and_run.sh
```

For Raspberry Pi deployment, see the [Raspberry Pi Deployment](#raspberry-pi-deployment) section.

### Commands

**Note**: All commands require admin authorization. Configure `ADMIN_ID` in your `.env` file.

- `/start` - Welcome message and command overview
- `/help` - Show available commands
- `/get_saved_visible` - Show only visible (non-hidden) saved jobs from database
- `/fetch_newest` - Fetch and post only new DefTech jobs (from first 2 pages) **with common action buttons**
- `/fetch_latest` - Fetch and display latest DefTech jobs without saving (from first 2 pages, limited by `LIMIT`, chunked by `COMPANIES_PER_MESSAGE`)
- `/get_saved_latest` - Fetch all saved jobs with interactive hide/show links (shows total count of all saved vacancies)
- `/get_companies` - Show all companies with vacancy counts
- `/hide_all` - Hide all visible vacancies (admin only)
- `/build_version` - Show current build version
- `/clear_saved` - Clear hidden jobs from database (admin only)

### Automatic Posting

If `INTERVAL` is set in the `.env` file (in minutes), the bot automatically fetches deftech vacancies at the specified interval. A vacancy is new when it has not been seen before. Vacancies are matched by a stable source ID extracted from the vacancy URL, with title plus URL as fallback. Existing vacancies update their source-presence status and are not republished while continuously present in the fetched pages. If a saved vacancy disappears from the source and reappears after `VACANCY_REPOST_THRESHOLD_DAYS` (default 30) since its `last_published_at`, it is treated as reposted and published again. The threshold date is updated after every repost. The `is_hidden` database flag does not affect this rule. If `PUBLIC_CHAT_ID` is set, each new or reposted vacancy is posted to the Telegram public/channel as a separate message (without admin action buttons). If no vacancies need publication, the bot only logs the check.

**New Feature**: Automatic postings now include common action buttons (Hide all, Get saved, etc.) for immediate interaction without needing to send additional commands. The `/get_saved_visible` command can still be used for manual fetching of all visible jobs.

### Admin Authorization

All bot commands require admin authorization. The bot uses centralized middleware to check the `ADMIN_ID` environment variable against the user's Telegram ID for every request:

- **Required**: Set `ADMIN_ID` in your `.env` file to your Telegram user ID
- **How to get your ID**: Send `/start` to [@userinfobot](https://t.me/userinfobot)
- **Access Control**: Unauthorized users will receive "Sorry, you are not authorized to use this bot." messages

### Interactive Navigation

Bot commands include interactive deep links for enhanced navigation:

- **Vacancy Management**: Commands (`/get_saved_latest`, `/fetch_newest`, `/fetch_latest`) include interactive deep links to hide or show individual vacancies. Clicking the [hide] or [show] links will execute the action via `/start` command with appropriate payload and automatically delete the command message to keep the chat clean. Hidden vacancies won't appear in `/get_saved_visible` command results.

- **Company Navigation**: Company names in vacancy lists and the companies list are clickable deep links that navigate directly to that company's vacancy listings, providing seamless browsing between related content.

- **Markdown Safety**: Square brackets in vacancy titles are replaced with parentheses so Telegram Markdown links stay intact.

## Project Structure

```
deftech-vacancies-tgbot/
├── main.go               # Application entry point with environment loading
├── app/bot.go            # Bot logic with SOLID architecture (interfaces & dependency injection)
│   ├── Interfaces:       # Clean architecture with dependency inversion
│   │   ├── MessageFormatter    - Message formatting operations
│   │   ├── VacancyRepository   - Database operations for vacancies
│   │   ├── CompanyRepository   - Database operations for companies
│   │   ├── VacancyFetcher      - HTTP operations for fetching vacancies
│   │   ├── KeyboardBuilder     - UI keyboard creation
│   │   └── MessageService      - Message operations and sending
│   └── Services:         # Concrete implementations
│       ├── DefaultMessageFormatter
│       ├── SQLiteVacancyRepository
│       ├── SQLiteCompanyRepository
│       ├── DefaultVacancyFetcher
│       ├── DefaultKeyboardBuilder
│       └── DefaultMessageService
├── scripts/              # Temporary utility scripts for data management
├── migrations/           # Database schema migrations
│   └── 001_initial.sql   # Initial schema with foreign key constraints
├── _rpi_scripts/         # Raspberry Pi management scripts
│   ├── build_for_rpi.sh
│   ├── copy_bin_to_rpi.sh
│   ├── copy_db_from_rpi.sh
│   ├── copy_db_to_rpi.sh
│   ├── setup_rpi.sh
│   ├── start_bot_on_rpi.sh
│   ├── stop_bot_on_rpi.sh
│   ├── update_rpi.sh
│   └── view_logs_rpi.sh
├── build_and_run.sh      # Build and run script (auto-builds to _bin/)
├── logrotate.conf        # Logrotate configuration for RPi logs
├── .env                  # Dev environment configuration
├── .prod.env             # Production environment configuration
├── .env.example          # Environment configuration template
├── VERSION               # Bot version file
├── go.mod                # Go module dependencies
├── go.sum                # Go module checksums
├── deftech-tgbot.db      # SQLite database (auto-created, configurable via DB_NAME)
└── _bin/                 # Compiled binaries (auto-build location)
```