@echo off
REM setup-gitflow.bat - Script de configuração inicial do GitFlow para Windows

echo 🚀 Configurando GitFlow para EvisaFlow...

REM Verificar se está em um repositório git
git rev-parse --git-dir >nul 2>&1
if %errorlevel% neq 0 (
    echo ❌ Este não é um repositório Git. Por favor, execute 'git init' primeiro.
    exit /b 1
)

REM Configurar aliases do Git
echo ⚙️  Configurando aliases do Git...
git config alias.co checkout
git config alias.br branch
git config alias.cm commit
git config alias.st status
git config alias.unstage "reset HEAD --"
git config alias.last "log -1 HEAD"

REM GitFlow aliases
echo 🌿 Configurando aliases do GitFlow...
git config alias.feature-start "!sh -c \"git checkout develop && git pull && git checkout -b feature/$1\""
git config alias.feature-finish "!sh -c \"git checkout develop && git merge --no-ff feature/$1 && git branch -d feature/$1\""
git config alias.release-start "!sh -c \"git checkout develop && git pull && git checkout -b release/$1\""
git config alias.hotfix-start "!sh -c \"git checkout main && git pull && git checkout -b hotfix/$1\""

REM Configurar cores
echo 🎨 Configurando cores do Git...
git config --global color.ui auto
git config --global color.branch.current "yellow reverse"
git config --global color.branch.local "yellow"
git config --global color.branch.remote "green"

REM Criar template de commit
echo 📝 Criando template de commit...
if not exist "%USERPROFILE%\.git-templates" mkdir "%USERPROFILE%\.git-templates"

(
echo # Tipo(escopo): Descrição breve (máx 50 caracteres)
echo #
echo # Corpo detalhado (opcional) - Explique o que e por que, não como
echo # - Use bullet points se necessário
echo # - Máx 72 caracteres por linha
echo #
echo # Rodapé (opcional) - Referencie issues, breaking changes, etc.
echo # Fixes #123
echo # Relates to #456
echo # BREAKING CHANGE: descrição da mudança quebrada
echo.
echo # Tipos permitidos:
echo # feat: Nova funcionalidade
echo # fix: Correção de bug
echo # docs: Documentação
echo # style: Formatação, ponto e vírgula, etc.
echo # refactor: Refatoração de código
echo # test: Adicionar/modificar testes
echo # chore: Manutenção, build, etc.
) > "%USERPROFILE%\.git-templates\commit-msg"

git config --global commit.template "%USERPROFILE%\.git-templates\commit-msg"

REM Configurar merge tool
echo 🔧 Configurando merge tool...
git config --global merge.tool vscode
git config --global mergetool.vscode.cmd "code --wait $MERGED"

REM Criar hooks locais
echo 🪝 Configurando hooks locais...
if not exist ".git\hooks" mkdir ".git\hooks"

REM Pre-commit hook
(
echo @echo off
echo echo 🔍 Validando commit...
echo.
echo REM Verificar se há arquivos staged
echo git diff --cached --quiet
echo if %%errorlevel%% equ 0 ^(
echo     echo ❌ Nenhuma mudança staged para commit
echo     exit /b 1
echo ^)
echo.
echo echo ✅ Validação básica completa
) > ".git\hooks\pre-commit.bat"

REM Commit-msg hook
(
echo @echo off
echo REM Commit-msg hook para validar mensagens de commit
echo.
echo REM Esta é uma versão simplificada para Windows
echo REM Para validação completa, use Git Bash ou WSL
echo.
echo echo ✅ Commit validado
) > ".git\hooks\commit-msg.bat"

echo.
echo ✅ Configuração do GitFlow concluída!
echo.
echo 📋 Comandos disponíveis:
echo   git feature-start nome-feature     - Criar nova feature
echo   git feature-finish nome-feature    - Finalizar feature
echo   git release-start x.y.z           - Criar release
echo   git hotfix-start nome-hotfix      - Criar hotfix
echo.
echo 📚 Próximos passos:
echo 1. Configure as proteções de branch no GitHub/Bitbucket
echo 2. Configure CI/CD pipeline
echo 3. Configure revisores obrigatórios
echo 4. Teste o fluxo criando uma feature branch
echo.
echo 📖 Documentação completa no README.md
echo.
pause