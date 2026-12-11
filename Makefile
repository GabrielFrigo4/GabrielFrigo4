.POSIX:
.SILENT:

MAKEFLAGS += --no-print-directory -s

# ----------------------------------------------------------------
# Makefile: GitHub Institutional Profile & BIOS
# ----------------------------------------------------------------

.PHONY: actions actions-audit actions-logs actions-logs-all actions-rerun actions-cancel all help format prettier lint hooks ci clean

all: help

ACTIONS_REPOS = .
UI            = sh .scripts/ui.sh

### ================================
### HELP & DOCUMENTATION
### ================================
help:
	. ./.scripts/ui.sh; \
	printf "\n  Gabriel Frigo — Perfil Institucional & README BIOS\n"; \
	_ui_help_sec "Qualidade & Governança:"; \
	_ui_help_cmd "format"         "Formata todo o Markdown com Prettier"; \
	_ui_help_cmd "prettier"       "Formata arquivos Markdown com Prettier"; \
	_ui_help_cmd "lint"           "Valida conformidade de formatação com Prettier"; \
	_ui_help_cmd "hooks"          "Configura e ativa os quality gates locais (.githooks)"; \
	_ui_help_cmd "ci"             "Executa pipeline local de validação de qualidade"; \
	_ui_help_cmd "clean"          "Remove caches e ambientes virtuais (.venv)"; \
	_ui_help_sec "CI/CD & GitHub Actions:"; \
	_ui_help_cmd "actions"          "Resumo enxuto dos últimos runs de CI/CD (via gh)"; \
	_ui_help_cmd "actions-audit"    "Auditoria estruturada de CI/CD (jobs, falhas e sinais)"; \
	_ui_help_cmd "actions-logs"     "Exibe logs de falha dos últimos runs (via gh)"; \
	_ui_help_cmd "actions-logs-all" "Exibe log completo de todos os últimos runs (via gh)"; \
	_ui_help_cmd "actions-rerun"    "Re-executa apenas jobs falhos/cancelados"; \
	_ui_help_cmd "actions-cancel"   "Cancela todos os runs ativos/travados"; \
	printf '\n'

### ================================
### FORMATTING & LINTING
### ================================
format: prettier
	$(UI) ok "Formatação concluída!"
prettier:
	$(UI) step "Formatando arquivos com Prettier..."
	if command -v prettier > "/dev/null" 2>&1; then \
		prettier --write "**/*.{md,json,jsonc,yml,yaml,html,css}" 2> "/dev/null" || true; \
	elif command -v npx > "/dev/null" 2>&1; then \
		npx --yes prettier --write "**/*.{md,json,jsonc,yml,yaml,html,css}" 2> "/dev/null" || true; \
	fi

lint:
	$(UI) step "Validando formatação com Prettier..."
	if command -v prettier > "/dev/null" 2>&1; then \
		prettier --check "**/*.{md,json,jsonc,yml,yaml,html,css}"; \
	elif command -v npx > "/dev/null" 2>&1; then \
		npx --yes prettier --check "**/*.{md,json,jsonc,yml,yaml,html,css}"; \
	fi

### ================================
### GIT HOOKS & PERMISSIONS
### ================================
hooks:
	echo "⚓ Configurando permissões e ativando .githooks..."
	chmod 0755 .githooks/* 2> "/dev/null" || true
	git config core.hooksPath .githooks 2> "/dev/null" || true
	$(UI) ok "Profile: core.hooksPath -> .githooks"

### ================================
### CI PIPELINE
### ================================
ci: lint
	$(UI) ok "Quality Gate CI concluído com sucesso!"
### ================================
### CLEANUP
### ================================
clean:
	$(UI) step "Limpando artefatos, caches e ambientes virtuais..."
	rm -rf .venv bin/ build/ dist/ .tmp/ *.log
	find . -type d -name "__pycache__" -exec rm -rf {} + 2> "/dev/null" || true
	$(UI) ok "Workspace limpo!"

### ================================
### GITHUB ACTIONS CLI
### ================================
actions:
	PYTHONDONTWRITEBYTECODE=1 python3 .scripts/actions.py summary $(ACTIONS_REPOS)

actions-audit:
	PYTHONDONTWRITEBYTECODE=1 python3 .scripts/actions.py audit $(ACTIONS_REPOS)

actions-logs:
	PYTHONDONTWRITEBYTECODE=1 python3 .scripts/actions.py logs-failed $(ACTIONS_REPOS)

actions-logs-all:
	PYTHONDONTWRITEBYTECODE=1 python3 .scripts/actions.py logs-all $(ACTIONS_REPOS)

actions-rerun:
	PYTHONDONTWRITEBYTECODE=1 python3 .scripts/actions.py rerun $(ACTIONS_REPOS)

actions-cancel:
	PYTHONDONTWRITEBYTECODE=1 python3 .scripts/actions.py cancel $(ACTIONS_REPOS)
