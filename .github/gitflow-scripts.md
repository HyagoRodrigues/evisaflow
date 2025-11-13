# Configuração do GitFlow - Scripts e Configurações

Este arquivo contém scripts úteis e configurações para facilitar o uso do GitFlow.

## 🚀 Scripts de Automação

### Script de Configuração Inicial
```bash
#!/bin/bash
# setup-gitflow.sh - Configura inicialmente o GitFlow no repositório

echo "🚀 Configurando GitFlow..."

# Configurar aliases do Git
git config alias.co checkout
git config alias.br branch
git config alias.cm commit
git config alias.st status
git config alias.unstage 'reset HEAD --'
git config alias.last 'log -1 HEAD'

# GitFlow aliases
git config alias.feature-start '!sh -c "git checkout develop && git pull && git checkout -b feature/$1"'
git config alias.feature-finish '!sh -c "git checkout develop && git merge --no-ff feature/$1 && git branch -d feature/$1"'
git config alias.release-start '!sh -c "git checkout develop && git pull && git checkout -b release/$1"'
git config alias.hotfix-start '!sh -c "git checkout main && git pull && git checkout -b hotfix/$1"'

echo "✅ Aliases configurados!"
echo "📋 Comandos disponíveis:"
echo "  git feature-start nome-feature"
echo "  git feature-finish nome-feature"
echo "  git release-start x.y.z"
echo "  git hotfix-start nome-hotfix"
```

### Script de Validação de Commits
```bash
#!/bin/bash
# validate-commit.sh - Valida mensagens de commit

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
```

## 📝 Configurações do Git

### .gitconfig Recomendado
```ini
[user]
    name = Seu Nome
    email = seu.email@empresa.com

[core]
    editor = code --wait
    autocrlf = true
    
[push]
    default = simple
    
[pull]
    rebase = false

[alias]
    # Comandos básicos
    co = checkout
    br = branch
    cm = commit -m
    st = status
    unstage = reset HEAD --
    last = log -1 HEAD
    
    # GitFlow simplificado
    feature-start = !sh -c 'git checkout develop && git pull && git checkout -b feature/$1'
    feature-finish = !sh -c 'git checkout develop && git merge --no-ff feature/$1 && git branch -d feature/$1'
    release-start = !sh -c 'git checkout develop && git pull && git checkout -b release/$1'
    hotfix-start = !sh -c 'git checkout main && git pull && git checkout -b hotfix/$1'
    
    # Logs úteis
    lg = log --color --graph --pretty=format:'%Cred%h%Creset -%C(yellow)%d%Creset %s %Cgreen(%cr) %C(bold blue)<%an>%Creset' --abbrev-commit
    recent = log --pretty=format:'%h - %an, %ar : %s' -10
    
    # Status detalhado
    summary = !git lg --all --since="1 week ago"
    
[commit]
    template = ~/.gitmessage

[merge]
    tool = vscode
    
[mergetool "vscode"]
    cmd = code --wait $MERGED
```

### Template de Commit
```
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
```

## 🎨 Cores e Formatação

### Configuração de Cores do Git
```bash
# Habilitar cores
git config --global color.ui auto

# Configurar cores específicas
git config --global color.branch.current "yellow reverse"
git config --global color.branch.local "yellow"
git config --global color.branch.remote "green"
git config --global color.diff.meta "yellow bold"
git config --global color.diff.frag "magenta bold"
git config --global color.diff.func "cyan bold"
git config --global color.diff.old "red"
git config --global color.diff.new "green"
```

## 🔧 Hooks do Git

### Pre-commit Hook
```bash
#!/bin/sh
# .git/hooks/pre-commit

# Rodar linter
if [ -f package.json ]; then
    echo "🔍 Rodando linter..."
    if ! npm run lint; then
        echo "❌ Linting falhou. Corrija os erros antes de commitar."
        exit 1
    fi
fi

# Rodar testes unitários
if [ -f package.json ]; then
    echo "🧪 Rodando testes unitários..."
    if ! npm run test:unit; then
        echo "❌ Testes unitários falharam. Corrija antes de commitar."
        exit 1
    fi
fi

echo "✅ Pre-commit checks passaram!"
```

### Commit-msg Hook
```bash
#!/bin/sh
# .git/hooks/commit-msg

commit_regex='^(feat|fix|docs|style|refactor|test|chore)(\([a-z-]+\))?: .{1,50}$'

if ! grep -qE "$commit_regex" "$1"; then
    echo "❌ Mensagem de commit inválida!"
    echo "Formato esperado: tipo(escopo): descrição"
    echo "Exemplo: feat(auth): adiciona login com Google"
    exit 1
fi
```

## 📋 Checklists

### Antes de Criar um PR
```markdown
### ✅ Pre-PR Checklist
- [ ] Branch está atualizada com develop
- [ ] Commits seguem convenção de mensagens
- [ ] Código está comentado onde necessário
- [ ] Testes foram adicionados/atualizados
- [ ] Documentação foi atualizada
- [ ] Linting passa sem erros
- [ ] Testes passam localmente
- [ ] Mudanças foram testadas manualmente
- [ ] Não há console.logs ou código debug
```

### Antes de Fazer Merge
```markdown
### ✅ Pre-Merge Checklist
- [ ] PR foi revisado e aprovado
- [ ] CI/CD pipeline passou
- [ ] Não há conflitos de merge
- [ ] Branch está atualizada
- [ ] Testes de regressão passaram
- [ ] Impacto foi avaliado
- [ ] Documentação está completa
```

## 🚀 Scripts de Deploy

### Script de Deploy Automatizado
```bash
#!/bin/bash
# deploy.sh - Script de deploy automatizado

set -e

echo "🚀 Iniciando deploy..."

# Verificar branch atual
CURRENT_BRANCH=$(git branch --show-current)

if [ "$CURRENT_BRANCH" != "main" ]; then
    echo "❌ Você deve estar na branch main para fazer deploy"
    exit 1
fi

# Verificar se está atualizado
git fetch origin
git pull origin main

# Rodar testes finais
echo "🧪 Rodando testes finais..."
npm run test:all

# Build de produção
echo "🏗️  Fazendo build de produção..."
npm run build

# Deploy (substitua pelo seu comando de deploy)
echo "📦 Fazendo deploy..."
# npm run deploy:production

echo "✅ Deploy concluído com sucesso!"
```

## 📞 Comandos de Emergência

### Rollback Rápido
```bash
#!/bin/bash
# rollback.sh - Rollback para versão anterior

set -e

echo "🔄 Iniciando rollback..."

# Listar últimas tags
echo "📋 Últimas versões:"
git tag --sort=-version:refname | head -10

# Solicitar versão para rollback
echo "Digite a versão para rollback (ex: v1.2.3):"
read VERSION

# Criar branch de rollback
git checkout -b rollback/$VERSION

# Reverter para a versão especificada
git reset --hard $VERSION

# Forçar push (CUIDADO!)
echo "⚠️  Isso vai forçar o push da versão antiga. Tem certeza? (s/N)"
read CONFIRM

if [ "$CONFIRM" = "s" ]; then
    git push origin rollback/$VERSION --force
    echo "✅ Rollback concluído. Crie um PR para main."
else
    echo "❌ Rollback cancelado."
    git checkout main
    git branch -D rollback/$VERSION
fi
```

## 📚 Referências e Links Úteis

### Documentação Oficial
- [GitFlow Original](https://nvie.com/posts/a-successful-git-branching-model/)
- [Conventional Commits](https://www.conventionalcommits.org/)
- [Git Documentation](https://git-scm.com/doc)

### Ferramentas
- [GitFlow AVH Edition](https://github.com/petervanderdoes/gitflow-avh)
- [Commitizen](https://github.com/commitizen/cz-cli)
- [Husky](https://typicode.github.io/husky/) (Git hooks)
- [Commitlint](https://commitlint.js.org/) (Validação de commits)

### Guias Visuais
- [GitFlow Cheat Sheet](https://danielkummer.github.io/git-flow-cheatsheet/)
- [Interactive GitFlow](https://git-flow.readthedocs.io/en/latest/)

## 🎯 Melhores Práticas Adicionais

### Commits
1. Faça commits pequenos e frequentes
2. Use mensagens descritivas
3. Teste antes de commitar
4. Nunca commite senhas ou dados sensíveis

### Branches
1. Mantenha branches curtas e focadas
2. Atualize frequentemente com develop
3. Use nomes descritivos
4. Delete branches após merge

### Colaboração
1. Comunique mudanças significativas
2. Revise código com carinho
3. Documente decisões importantes
4. Seja proativo em resolver conflitos