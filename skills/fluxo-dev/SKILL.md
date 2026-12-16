---
name: fluxo-dev
description: Padrão sequencial de desenvolvimento de software, da ideia à publicação, em 8 fases e 24 etapas que orquestram skills consagradas (grilling, tdd, impeccable, apple-design e outras). Detecta em que fase o projeto está, indica a próxima skill, instala as dependências que faltarem e registra o progresso em FLUXO-DEV.md. Use ao iniciar um projeto novo, ao retomar um projeto, quando o usuário perguntar "qual o próximo passo" ou "em que fase estamos", ou digitar /fluxo-dev.
argument-hint: "[status | proxima | fase N | pular N | instalar | atualizar | <caminho do projeto>]"
---

# Fluxo-Dev — padrão de desenvolvimento

Orquestra skills instaladas numa sequência fixa para que o usuário não precise lembrar qual aplicar. **Esta skill não substitui as outras: ela indica e dispara a próxima, uma de cada vez, sempre pedindo aceite antes de rodar.**

## Etapa 0 — Dependências (antes de qualquer coisa)

O fluxo usa 12 skills de terceiros mais 4 que já vêm com o Claude Code (`simplify`, `code-review`, `security-review`, `init`). O script `scripts/dependencias` (nesta pasta da skill) verifica e instala as que faltam, baixando sempre a versão atual direto do repositório de cada autor.

- Windows: `powershell -NoProfile -ExecutionPolicy Bypass -File "<pasta-da-skill>/scripts/dependencias.ps1" [-Instalar] [-Atualizar] [-ComNavegador]`
- Mac/Linux: `sh "<pasta-da-skill>/scripts/dependencias.sh" [--instalar] [--atualizar] [--com-navegador]`

`<pasta-da-skill>` é a pasta que contém este SKILL.md.

1. **Na primeira invocação da sessão**, rode o script **sem opções** (só verifica, não altera nada).
2. Se faltar alguma, mostre a lista e **peça aceite** para instalar. Com aceite, rode com `-Instalar` / `--instalar` (leva de 1 a 5 minutos).
3. A skill `agent-browser` também precisa de um programa e de um Chrome de automação (~200 MB, requer Node.js). **Pergunte à parte**; com aceite, rode com `-ComNavegador` / `--com-navegador`.
4. Após instalar, avise que é preciso **abrir uma nova sessão** do Claude Code para as skills novas carregarem. Enquanto isso, as etapas que só dependem de skills já carregadas podem seguir.
5. Se o usuário recusar, siga assim mesmo: ao chegar numa etapa cuja skill falta, avise e ofereça instalar ou pular.

Argumentos: `instalar` = roda a Etapa 0 instalando o que falta; `atualizar` = reinstala todas as dependências na versão mais recente (com aceite).

## Como agir ao ser invocada

1. **Etapa 0** (acima), uma vez por sessão.
2. **Localize o projeto.** Use o argumento se for um caminho; senão, o diretório atual.
3. **Leia `FLUXO-DEV.md`** na raiz do projeto. Se não existir, crie-o a partir do modelo abaixo (projeto novo ou existente sem registro).
4. **Detecte o estado real** pelos artefatos (tabela "Evidências"), não só pelo que está marcado — se um artefato existe mas a etapa está desmarcada, marque-a como feita e avise.
5. **Mostre um painel curto**: fase atual, etapas feitas/pendentes da fase, e a **próxima etapa** com a skill e o porquê em uma linha.
6. **Pergunte se pode rodar a próxima etapa.** Com aceite, invoque a skill correspondente e, ao final, atualize `FLUXO-DEV.md` (marcar `[x]`, data, observação de uma linha).
7. Se o usuário pedir para **pular** uma etapa, marque `[-]` com o motivo. Nunca pule em silêncio.

Argumentos: `status` = só o painel; `proxima` = painel + roda a próxima após aceite; `fase N` = foca na fase N; `pular N` = marca a etapa N como pulada (pedir motivo).

## A sequência

### Fase 1 — Descoberta (o que construir)
1. **grilling** (`/grill-me`) — fechar o escopo sem suposições.
2. **domain-modeling** — `GLOSSARY.md` + ADRs das decisões de negócio.

### Fase 2 — Arquitetura (como construir)
3. **captain-software** — stack, banco, offline, deploy, trade-offs → ADRs.
4. **codebase-design** — módulos e seams (fronteiras testáveis).

### Fase 3 — Experiência (antes de codar telas)
5. **impeccable** `init` — `PRODUCT.md` (quem usa, onde, em que dispositivo).
6. **impeccable** `shape` — fluxos e telas planejados.
7. **design-everyday-things** — o fluxo é intuitivo para um usuário não técnico?

### Fase 4 — Construção
8. **init** — `CLAUDE.md` do projeto.
9. **tdd** — combinar os seams a testar e construir test-first a lógica crítica (cálculos, regras, permissões).
10. **frontend-design** — telas seguindo a identidade visual do projeto ou da empresa (se houver uma registrada, use-a).
11. **impeccable** `document` — `DESIGN.md`.

### Fase 5 — Qualidade do código (repetir a cada funcionalidade)
12. **simplify** — limpar duplicação e complexidade.
13. **code-review** — caçar bugs (`high` em regras críticas). Depois: commit + push.

### Fase 6 — Fechamento do full stack (interface)
14. **agent-browser** — usar o app e registrar o "antes".
15. **impeccable** `critique` — diagnóstico com notas.
16. **impeccable** `clarify` + `harden` — textos, erros, estados vazios, offline.
17. **impeccable** `adapt` — celular e tablet.
18. **apple-design** — resposta, toque, movimento.
19. **design-everyday-things** — nota final de intuitividade (0–10).

### Fase 7 — Pré-publicação
20. **security-review** — autenticação, permissões, exposição de dados.
21. **impeccable** `audit` — acessibilidade, desempenho, responsividade.
22. **agent-browser** — teste de ponta a ponta dos fluxos principais.
23. **impeccable** `polish` — acabamento final → publicar.

### Fase 8 — Manutenção (mensal ou antes de uma versão grande)
24. **improve-codebase-architecture** — atritos acumulados.

**Apps pequenos** podem pular 4, 11 e 24 (marcar `[-] app pequeno`).

## Evidências (detecção automática)

| Etapa | Considera feita se existir |
|---|---|
| 2 | `GLOSSARY.md` |
| 3 | `docs/adr/` com ao menos um ADR de arquitetura |
| 5 | `PRODUCT.md` |
| 8 | `CLAUDE.md` |
| 9 | arquivos de teste (`*.test.*`, `*.spec.*`, `tests/`) |
| 11 | `DESIGN.md` |
| 13 | repositório git com commits |

As demais etapas só contam como feitas quando marcadas em `FLUXO-DEV.md`.

## Modelo de `FLUXO-DEV.md`

```markdown
# Fluxo-Dev — <nome do app>

Iniciado: <AAAA-MM-DD> · Fase atual: 1

Legenda: [ ] pendente · [x] feito · [-] pulado (motivo)

## Fase 1 — Descoberta
- [ ] 1 grilling
- [ ] 2 domain-modeling
## Fase 2 — Arquitetura
- [ ] 3 captain-software
- [ ] 4 codebase-design
## Fase 3 — Experiência
- [ ] 5 impeccable init
- [ ] 6 impeccable shape
- [ ] 7 design-everyday-things (fluxo)
## Fase 4 — Construção
- [ ] 8 init (CLAUDE.md)
- [ ] 9 tdd
- [ ] 10 frontend-design
- [ ] 11 impeccable document
## Fase 5 — Qualidade (por funcionalidade)
- [ ] 12 simplify
- [ ] 13 code-review + commit/push
## Fase 6 — Fechamento da interface
- [ ] 14 agent-browser (antes)
- [ ] 15 impeccable critique
- [ ] 16 impeccable clarify + harden
- [ ] 17 impeccable adapt
- [ ] 18 apple-design
- [ ] 19 design-everyday-things (nota final)
## Fase 7 — Pré-publicação
- [ ] 20 security-review
- [ ] 21 impeccable audit
- [ ] 22 agent-browser (ponta a ponta)
- [ ] 23 impeccable polish → publicar
## Fase 8 — Manutenção
- [ ] 24 improve-codebase-architecture

## Registro
- <AAAA-MM-DD> — etapa N — observação curta
```

## Regras

- Uma etapa por vez; sempre pedir aceite antes de invocar uma skill ou instalar algo.
- Fase 5 é cíclica: a cada funcionalidade concluída, voltar a 12–13 antes de seguir.
- Mudança grande de escopo no meio do caminho → voltar à etapa 1 (grilling) para a parte afetada.
- Preferências do usuário registradas em memória ou no `CLAUDE.md` (identidade visual, onde fazer push, onde publicar) valem sobre os textos genéricos acima.
