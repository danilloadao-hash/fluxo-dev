# Fluxo-Dev

Um padrão sequencial de desenvolvimento de software para o **Claude Code**, da ideia à publicação. Você digita `/fluxo-dev` e ele diz em que fase o projeto está, qual skill aplicar agora e por quê. Com seu aceite, ele roda a skill e registra o progresso.

Você não precisa mais lembrar se é hora de `tdd`, `impeccable critique` ou `security-review`: o fluxo lembra por você.

## Instalação

Com o [`npx skills`](https://github.com/vercel-labs/skills), o comando é um só:

```bash
npx skills add danilloadao-hash/fluxo-dev --skill fluxo-dev
```

Depois, no Claude Code, digite `/fluxo-dev`. No primeiro uso ele confere as dependências e, com seu aceite, instala as que faltam. Isso leva de 1 a 5 minutos.

<details>
<summary>Instalar tudo de uma vez, sem npx</summary>

**Windows (PowerShell):**
```powershell
irm https://raw.githubusercontent.com/danilloadao-hash/fluxo-dev/main/install.ps1 | iex
```

**Mac/Linux:**
```bash
curl -fsSL https://raw.githubusercontent.com/danilloadao-hash/fluxo-dev/main/install.sh | sh
```

Para incluir também o programa do `agent-browser` e o Chrome de automação (~200 MB, requer Node.js), defina `FLUXO_DEV_NAVEGADOR=1` antes de rodar.
</details>

## As 8 fases

| Fase | Etapas | Skills |
|---|---|---|
| **1. Descoberta**: o que construir | 1–2 | `grilling`, `domain-modeling` |
| **2. Arquitetura**: como construir | 3–4 | `captain-software`, `codebase-design` |
| **3. Experiência**: antes de codar telas | 5–7 | `impeccable` (init, shape), `design-everyday-things` |
| **4. Construção** | 8–11 | `init`, `tdd`, `frontend-design`, `impeccable` (document) |
| **5. Qualidade**: a cada funcionalidade | 12–13 | `simplify`, `code-review` |
| **6. Fechamento da interface** | 14–19 | `agent-browser`, `impeccable` (critique, clarify, harden, adapt), `apple-design`, `design-everyday-things` |
| **7. Pré-publicação** | 20–23 | `security-review`, `impeccable` (audit, polish), `agent-browser` |
| **8. Manutenção**: mensal | 24 | `improve-codebase-architecture` |

O progresso fica em um `FLUXO-DEV.md` na raiz de cada projeto. O fluxo também **detecta sozinho** etapas já feitas pelos arquivos existentes (`GLOSSARY.md`, `PRODUCT.md`, `CLAUDE.md`, `DESIGN.md`, testes, commits), então funciona em projetos que já estão no meio do caminho.

## Comandos

| Comando | O que faz |
|---|---|
| `/fluxo-dev` ou `/fluxo-dev status` | Mostra o painel com a fase atual e a próxima etapa |
| `/fluxo-dev proxima` | Mostra o painel e roda a próxima etapa, com aceite |
| `/fluxo-dev fase 6` | Foca numa fase |
| `/fluxo-dev pular 11` | Pula uma etapa, registrando o motivo |
| `/fluxo-dev instalar` | Instala as dependências que faltam |
| `/fluxo-dev atualizar` | Atualiza todas as dependências para a versão mais recente |
| `/fluxo-dev <caminho>` | Roda para um projeto específico |

## Dependências

O Fluxo-Dev **não copia** as skills de outros autores: ele baixa cada uma direto do repositório original, sempre na versão atual.

| Skill | Autor / repositório |
|---|---|
| grilling, grill-me, domain-modeling, codebase-design, tdd, improve-codebase-architecture | [mattpocock/skills](https://github.com/mattpocock/skills) |
| impeccable | [pbakaus/impeccable](https://github.com/pbakaus/impeccable) |
| design-everyday-things | [wondelai/skills](https://github.com/wondelai/skills) |
| apple-design | [emilkowalski/skills](https://github.com/emilkowalski/skills) |
| frontend-design | [anthropics/skills](https://github.com/anthropics/skills) |
| agent-browser | [vercel-labs/agent-browser](https://github.com/vercel-labs/agent-browser) |
| captain-software | este repositório |
| simplify, code-review, security-review, init | já vêm com o Claude Code |

Para verificar manualmente:

```bash
# Windows
powershell -ExecutionPolicy Bypass -File ~/.claude/skills/fluxo-dev/scripts/dependencias.ps1
# Mac/Linux
sh ~/.claude/skills/fluxo-dev/scripts/dependencias.sh
```

## captain-software

Skill incluída neste repositório. Ela atua como arquiteto de software e soluções sênior: diagnostica o problema, explicita trade-offs, separa decisões reversíveis de irreversíveis e registra decisões no formato ADR. Pode ser usada sozinha:

```bash
npx skills add danilloadao-hash/fluxo-dev --skill captain-software
```

## Personalização

O fluxo respeita o que estiver registrado na memória do Claude ou no `CLAUDE.md` do projeto, como a identidade visual da empresa, onde fazer push ou onde publicar. Esses registros valem sobre os textos genéricos da skill.

## Licença

MIT. As skills de terceiros seguem as licenças dos seus autores.
