## 🔧 Configuração de Branch Protection

Este documento descreve as configurações de proteção de branches recomendadas para o GitFlow.

## 🛡️ Proteções de Branch

### **main** (Produção)
```yaml
branches:
  - name: main
    protection:
      required_pull_request_reviews:
        required_approving_review_count: 2
        dismiss_stale_reviews: true
        require_code_owner_reviews: true
        dismissal_restrictions:
          users: []
          teams: [tech-leads]
      enforce_admins: true
      required_status_checks:
        strict: true
        contexts:
          - "ci/tests"
          - "ci/lint"
          - "ci/security-scan"
          - "ci/build"
      restrictions:
        users: []
        teams: [dev-team]
      allow_force_pushes: false
      allow_deletions: false
      required_linear_history: true
```

### **develop** (Desenvolvimento)
```yaml
branches:
  - name: develop
    protection:
      required_pull_request_reviews:
        required_approving_review_count: 1
        dismiss_stale_reviews: true
        require_code_owner_reviews: false
        dismissal_restrictions:
          users: []
          teams: [senior-devs]
      enforce_admins: false
      required_status_checks:
        strict: true
        contexts:
          - "ci/tests"
          - "ci/lint"
          - "ci/build"
      restrictions:
        users: []
        teams: [dev-team]
      allow_force_pushes: false
      allow_deletions: false
      required_linear_history: false
```

## 🔐 Configurações de Segurança

### Regras de Merge
1. **Apenas squash merge** para feature branches
2. **Merge commits** para releases e hotfixes
3. **Rebase merge** desabilitado

### Aprovações
- **main**: Mínimo 2 aprovadores (incluindo 1 tech lead)
- **develop**: Mínimo 1 aprovador
- **Branches de suporte**: Requer revisão, mas pode ser auto-aprovada em emergências

### Status Checks Obrigatórios
- ✅ CI/CD pipeline completo
- ✅ Testes unitários (>80% cobertura)
- ✅ Testes de integração
- ✅ Linting e formatação
- ✅ Análise de segurança (SAST)
- ✅ Build bem-sucedido
- ✅ Documentação atualizada

## 🚨 Processo de Emergência

### Hotfix Rápido
1. Criar branch `hotfix/critical-fix` a partir da `main`
2. Implementar correção
3. Criar PR com label `urgent`
4. Solicitar aprovação imediata via Slack/email
5. Após aprovação, fazer merge imediato
6. Aplicar mesmo fix na `develop`

### Bypass de Proteções
Apenas administradores podem fazer bypass em casos de:
- Falha crítica do sistema
- Correção de segurança urgente
- Problemas de infraestrutura

**Nota**: Todo bypass deve ser documentado e revisado post-mortem.

## 📊 Monitoramento

### Métricas de Branches
- Tempo médio de vida de feature branches
- Taxa de merge/rejeição de PRs
- Tempo de revisão
- Conflitos de merge frequentes

### Alertas
- PRs abertos por mais de 7 dias
- Branches sem atualização por mais de 30 dias
- Merges diretos sem revisão
- Falhas frequentes em status checks

## 📝 Configuração no GitHub

### Via Interface Web
1. Vá para Settings → Branches
2. Adicione regras de proteção para `main` e `develop`
3. Configure as opções conforme descrito acima
4. Habilite "Require pull request reviews before merging"
5. Habilite "Require status checks to pass before merging"

### Via API do GitHub
```bash
# Configurar proteção para main
curl -X PUT \
  -H "Authorization: token SEU_TOKEN" \
  -H "Accept: application/vnd.github.v3+json" \
  https://api.github.com/repos/OWNER/REPO/branches/main/protection \
  -d '{
    "required_status_checks": {
      "strict": true,
      "contexts": ["ci/tests", "ci/lint", "ci/build"]
    },
    "enforce_admins": true,
    "required_pull_request_reviews": {
      "required_approving_review_count": 2,
      "dismiss_stale_reviews": true,
      "require_code_owner_reviews": true
    },
    "restrictions": null,
    "allow_force_pushes": false,
    "allow_deletions": false,
    "required_linear_history": true
  }'
```

## 🔍 Auditoria

### Logs de Auditoria
- Todos os merges devem ser logados
- Bypass de proteções devem ser registrados
- Mudanças em configurações devem ser aprovadas

### Revisão Periódica
- Revisar configurações mensalmente
- Avaliar eficácia das proteções
- Ajustar conforme necessidade do time
- Documentar exceções e motivos