#!/bin/bash
# setup-gitflow.sh - Script de configuração inicial do GitFlow

echo "🚀 Configurando GitFlow para EvisaFlow..."

# Verificar se está em um repositório git
if ! git rev-parse --git-dir > /dev/null 2>&1; then
    echo "❌ Este não é um repositório Git. Por favor, execute 'git init' primeiro."
    exit 1
fi

# Configurar aliases do Git
echo "⚙️  Configurando aliases do Git..."
git config alias.co checkout
git config alias.br branch
git config alias.cm commit
git config alias.st status
git config alias.unstage 'reset HEAD --'
git config alias.last 'log -1 HEAD'

# GitFlow aliases
echo "🌿 Configurando aliases do GitFlow..."
git config alias.feature-start '!sh -c "git checkout develop && git pull && git checkout -b feature/$1"'
git config alias.feature-finish '!sh -c "git checkout develop && git merge --no-ff feature/$1 && git branch -d feature/$1"'
git config alias.release-start '!sh -c "git checkout develop && git pull && git checkout -b release/$1"'
git config alias.hotfix-start '!sh -c "git checkout main && git pull && git checkout -b hotfix/$1"'

# Configurar cores
echo "🎨 Configurando cores do Git..."
git config --global color.ui auto
git config --global color.branch.current "yellow reverse"
git config --global color.branch.local "yellow"
git config --global color.branch.remote "green"

# Criar template de commit
echo "📝 Criando template de commit..."
mkdir -p ~/.git-templates
cat > ~/.git-templates/commit-msg << 'EOF'
# Tipo(escopo): Descrição breve (máx 50 caracteres)
#
# Corpo detalhado (opcional) - Explique o que e por que, não como
# - Use bullet points se necessário
# - Máx 72 caracteres por linha
#
# Rodapé (opcional) - Referencie issues, breaking changes, etc.
# Fixes #123
# Relates to #456
# BREAKING CHANGE: descrição da mudança quebrada

# Tipos permitidos:
# feat: Nova funcionalidade
# fix: Correção de bug
# docs: Documentação
# style: Formatação, ponto e vírgula, etc.
# refactor: Refatoração de código
# test: Adicionar/modificar testes
# chore: Manutenção, build, etc.
EOF

git config --global commit.template ~/.git-templates/commit-msg

# Configurar merge tool
echo "🔧 Configurando merge tool..."
git config --global merge.tool vscode
git config --global mergetool.vscode.cmd 'code --wait $MERGED'

# Criar hooks locais
echo "🪝 Configurando hooks locais..."
mkdir -p .git/hooks

# Pre-commit hook
cat > .git/hooks/pre-commit << 'EOF'
#!/bin/sh
# Pre-commit hook para validação básica

echo "🔍 Validando commit..."

# Verificar se há arquivos staged
if git diff --cached --quiet; then
    echo "❌ Nenhuma mudança staged para commit"
    exit 1
fi

echo "✅ Validação básica completa"
EOF

chmod +x .git/hooks/pre-commit

# Commit-msg hook
cat > .git/hooks/commit-msg << 'EOF'
#!/bin/sh
# Commit-msg hook para validar mensagens de commit

commit_regex='^(feat|fix|docs|style|refactor|test|chore)(\([a-z-]+\))?: .{1,50}$'

if ! grep -qE "$commit_regex" "$1"; then
    echo "❌ Mensagem de commit inválida!"
    echo ""
    echo "Formato esperado: tipo(escopo): descrição"
    echo "Tipos: feat, fix, docs, style, refactor, test, chore"
    echo ""
    echo "Exemplos:"
    echo "  feat(auth): adiciona login com Google"
    echo "  fix(dashboard): corrige bug no gráfico"
    echo "  docs(readme): atualiza instruções"
    echo ""
    echo "Sua mensagem: $(cat $1)"
    exit 1
fi
EOF

chmod +x .git/hooks/commit-msg

echo ""
echo "✅ Configuração do GitFlow concluída!"
echo ""
echo "📋 Comandos disponíveis:"
echo "  git feature-start nome-feature     - Criar nova feature"
echo "  git feature-finish nome-feature    - Finalizar feature"
echo "  git release-start x.y.z           - Criar release"
echo "  git hotfix-start nome-hotfix      - Criar hotfix"
echo ""
echo "📚 Próximos passos:"
echo "1. Configure as proteções de branch no GitHub/Bitbucket"
echo "2. Configure CI/CD pipeline"
echo "3. Configure revisores obrigatórios"
echo "4. Teste o fluxo criando uma feature branch"
echo ""
echo "📖 Documentação completa no README.md"