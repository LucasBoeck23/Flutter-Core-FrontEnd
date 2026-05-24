# Design Document

## Overview

Esta feature entrega um pipeline de CI/CD completo, gratuito e versionado para o pacote Flutter `core_frontend`, hospedado em monorepo no GitHub. O design contempla três fluxos de trabalho coordenados:

1. **CI** (`.github/workflows/ci.yml`): valida cada Pull Request e cada push para `main` executando análise estática, formatação, testes e `pub publish --dry-run`.
2. **CD Web** (job dentro de `.github/workflows/cd.yml`): em cada push bem-sucedido para `main`, gera o build Flutter Web do `example/` e publica no GitHub Pages via OIDC.
3. **CD pub.dev** (job dentro de `.github/workflows/cd.yml`): em cada tag `vX.Y.Z`, valida a versão, autentica via OIDC com pub.dev e executa `dart pub publish --force`. Em seguida cria a GitHub Release.

O design adota duas decisões estruturais:

- **Pacote em subdiretório (`core_frontend/`)**, não na raiz do repositório. Isso isola o `pubspec.yaml`, `pubspec.lock`, código e testes do pacote, mantendo `.github/`, `README.md` (com badges) e a configuração do repositório na raiz. Todos os jobs declaram `defaults.run.working-directory: core_frontend` para evitar prefixos repetidos.
- **OIDC ponta-a-ponta** para tudo que envolve credencial externa (pub.dev e GitHub Pages). Não há tokens de longa duração armazenados como `GitHub_Secret`. A única credencial usada é o `GITHUB_TOKEN` efêmero injetado pelo runner.

### Pesquisa e fontes

Os fluxos foram desenhados com base na documentação oficial:

- [Automated publishing of packages to pub.dev (dart.dev)](https://dart.dev/tools/pub/automated-publishing) — define o uso de `dart-lang/setup-dart/.github/workflows/publish.yml` e a configuração do "Publishing automation" em pub.dev com `Repository`, `Tag-pattern` e `Require environment`.
- [actions/deploy-pages (GitHub)](https://github.com/actions/deploy-pages) — exige `pages: write` + `id-token: write` e o ambiente `github-pages`. Trabalha em par com `actions/upload-pages-artifact`.
- [subosito/flutter-action](https://github.com/subosito/flutter-action) — action mantida pela comunidade Flutter para instalar o SDK e expor `dart` e `flutter` no `PATH`. Suporta `cache: true` para o SDK; o cache do `~/.pub-cache` é gerenciado separadamente via `actions/cache`.
- [Securing deployments to environments (GitHub)](https://docs.github.com/en/actions/deployment/targeting-different-environments/using-environments-for-deployment) — base para usar o environment `pub.dev` com proteção opcional.

Conteúdo das fontes resumido para conformidade de licenciamento.

## Architecture

### Visão de alto nível

```mermaid
flowchart LR
    subgraph Dev[Desenvolvedor]
        PR[Abrir/atualizar PR]
        Push[Push para main]
        Tag[Push tag vX.Y.Z]
        Manual[workflow_dispatch]
    end

    subgraph CI[CI Pipeline - ci.yml]
        Validate[Job validate<br/>format + analyze + test + dry-run]
    end

    subgraph CD[CD Pipeline - cd.yml]
        BuildWeb[Job build_web]
        DeployPages[Job deploy_pages]
        PublishPub[Job publish_pubdev]
        Release[Job github_release]
    end

    subgraph External[Serviços externos]
        Pages[(GitHub Pages)]
        PubDev[(pub.dev)]
        GHRel[(GitHub Releases)]
    end

    PR --> Validate
    Push --> Validate
    Validate -->|sucesso em main| BuildWeb
    BuildWeb --> DeployPages --> Pages
    Tag --> PublishPub --> PubDev
    PublishPub --> Release --> GHRel
    Manual -->|target=web| BuildWeb
    Manual -->|target=pub-dev| PublishPub
```

### Estrutura do repositório após a feature

```
Flutter-Core-FrontEnd/
├── .github/
│   └── workflows/
│       ├── ci.yml
│       └── cd.yml
├── README.md                  # raiz: badges + link para demo + descrição
├── LICENSE                    # opcional na raiz (espelho do pacote)
└── core_frontend/             # = Package_Directory
    ├── pubspec.yaml           # publish_to removido, version, description, repository
    ├── pubspec.lock           # commitado (boa prática para apps; aceitável para pacote)
    ├── analysis_options.yaml
    ├── lib/
    ├── test/
    ├── example/               # = Example_App
    │   ├── pubspec.yaml
    │   ├── lib/
    │   └── web/
    ├── README.md              # consumido por pub.dev
    ├── CHANGELOG.md           # consumido por pub.dev
    └── LICENSE                # consumido por pub.dev
```

A raiz do repositório carrega o `README.md` "da página inicial do GitHub" com os badges (Requirement 11). O `core_frontend/README.md` é o que pub.dev exibe na página do pacote — pode ter conteúdo diferente, focado no consumidor do pacote.

### Disparo dos workflows

| Evento                      | `ci.yml` (job `validate`) | `cd.yml` `build_web` + `deploy_pages` | `cd.yml` `publish_pubdev` + `github_release` |
| --------------------------- | ------------------------- | ------------------------------------- | -------------------------------------------- |
| `pull_request` para `main`  | ✅                        | ❌                                     | ❌                                            |
| `push` para `main`          | ✅                        | ✅ (encadeado via `workflow_run`)      | ❌                                            |
| `push` tag `v*.*.*`         | ❌                        | ❌                                     | ✅                                            |
| `workflow_dispatch` web     | ❌                        | ✅                                     | ❌                                            |
| `workflow_dispatch` pub-dev | ❌                        | ❌                                     | ✅ (apenas se ref = tag `vX.Y.Z`)             |

**Encadeamento CI → CD Web:** o job `build_web` em `cd.yml` é disparado por `workflow_run` (com filtro `conclusion: success` e `branch: main`) sobre o workflow `CI`. Isso satisfaz o Requirement 2.3 (CD só roda se CI passou) sem duplicar a validação dentro do CD.

**Tags não disparam CI**: o `ci.yml` é restrito a `pull_request` e `push` em `main`. A validação que protege a publicação no pub.dev é o `dart pub publish --dry-run` executado **dentro** do job `publish_pubdev` (Requirement 5.1), não o CI.

## Components and Interfaces

### Componente 1: `ci.yml`

**Responsabilidade:** validar mudanças via análise estática, formatação, testes e dry-run de publicação.

**Triggers:**

```yaml
on:
  pull_request:
    branches: [main]
  push:
    branches: [main]
```

**Estrutura:**

```yaml
name: CI

on:
  pull_request:
    branches: [main]
  push:
    branches: [main]

env:
  FLUTTER_VERSION: "3.38.0"   # estável compatível com Dart ^3.10.7

defaults:
  run:
    working-directory: core_frontend

jobs:
  validate:
    name: Validate package
    runs-on: ubuntu-latest
    timeout-minutes: 15
    steps:
      - name: Checkout
        uses: actions/checkout@v4

      - name: Cache pub
        uses: actions/cache@v4
        with:
          path: ~/.pub-cache
          key: pub-${{ runner.os }}-${{ hashFiles('core_frontend/pubspec.lock') }}
          restore-keys: |
            pub-${{ runner.os }}-

      - name: Setup Flutter
        uses: subosito/flutter-action@v2
        with:
          flutter-version: ${{ env.FLUTTER_VERSION }}
          channel: stable
          cache: true

      - name: Install dependencies
        run: flutter pub get

      - name: Verify formatting
        run: dart format --output=none --set-exit-if-changed .

      - name: Static analysis
        run: flutter analyze

      - name: Run tests
        run: flutter test

      - name: Publish dry-run
        # Em PR: sempre roda mas falha não derruba o status (Requirement 1.4).
        # Em push para main: derruba o status se falhar (Requirement 2.1).
        continue-on-error: ${{ github.event_name == 'pull_request' }}
        run: dart pub publish --dry-run
```

**Interface com o GitHub:**
- Reporta `status check` ao commit/PR via API do Actions automaticamente.
- O nome do status check exposto à branch protection rule é `Validate package` (campo `name` do job).

### Componente 2: `cd.yml`

**Responsabilidade:** orquestrar três jobs encadeados condicionais ao evento.

**Triggers:**

```yaml
on:
  workflow_run:
    workflows: ["CI"]
    types: [completed]
    branches: [main]
  push:
    tags: ["v*.*.*"]
  workflow_dispatch:
    inputs:
      target:
        description: "O que publicar"
        type: choice
        required: true
        options: [web, pub-dev]
```

**Jobs e dependências:**

```mermaid
flowchart TB
    Trigger{Trigger}
    Trigger -->|workflow_run success| BuildWeb
    Trigger -->|workflow_dispatch target=web| BuildWeb
    Trigger -->|push tag vX.Y.Z| ValidateTag
    Trigger -->|workflow_dispatch target=pub-dev| ValidateTag

    ValidateTag --> PublishPub
    BuildWeb --> DeployPages
    PublishPub --> Release
    DeployPages -.opcional.-> Release
```

**Job `validate_tag` (gate para pub.dev):**

```yaml
validate_tag:
  if: |
    (github.event_name == 'push' && startsWith(github.ref, 'refs/tags/v')) ||
    (github.event_name == 'workflow_dispatch' && inputs.target == 'pub-dev')
  runs-on: ubuntu-latest
  outputs:
    version: ${{ steps.extract.outputs.version }}
  steps:
    - name: Verify ref is a vX.Y.Z tag
      run: |
        REF="${GITHUB_REF}"
        if [[ ! "$REF" =~ ^refs/tags/v[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
          echo "::error::Esperava tag vX.Y.Z, recebi $REF"
          exit 1
        fi
    - uses: actions/checkout@v4
    - id: extract
      name: Compare tag with pubspec version
      working-directory: core_frontend
      run: |
        TAG="${GITHUB_REF#refs/tags/v}"
        PUB=$(grep '^version:' pubspec.yaml | awk '{print $2}')
        if [ "$TAG" != "$PUB" ]; then
          echo "::error::Tag v$TAG difere de pubspec version $PUB"
          exit 1
        fi
        echo "version=$TAG" >> "$GITHUB_OUTPUT"
```

**Job `publish_pubdev`:** segue a documentação oficial do Dart usando o workflow reusável `dart-lang/setup-dart/.github/workflows/publish.yml@v1`, que internamente:

1. Faz checkout
2. Configura `dart` com OIDC
3. Roda `dart pub publish --force`
4. Falha caso o token OIDC não case com a configuração feita em pub.dev

```yaml
publish_pubdev:
  needs: validate_tag
  permissions:
    id-token: write       # OIDC (Requirement 5.4)
    contents: read
  uses: dart-lang/setup-dart/.github/workflows/publish.yml@v1
  with:
    working-directory: core_frontend
    environment: pub.dev  # opcional: ativa o environment "pub.dev" do GitHub
```

**Alternativa "manual" (caso queiramos controle fino, ex.: dry-run separado e log da Pub_Dev_URL — Requirement 5.6):**

```yaml
publish_pubdev:
  needs: validate_tag
  runs-on: ubuntu-latest
  environment: pub.dev
  permissions:
    id-token: write
    contents: read
  defaults:
    run:
      working-directory: core_frontend
  steps:
    - uses: actions/checkout@v4
    - uses: actions/cache@v4
      with:
        path: ~/.pub-cache
        key: pub-${{ runner.os }}-${{ hashFiles('core_frontend/pubspec.lock') }}
    - uses: dart-lang/setup-dart@v1
    - run: dart pub get
    - run: dart pub publish --dry-run
    - name: Authenticate via OIDC
      run: |
        # setup-dart já injeta PUB_TOKEN via OIDC quando id-token: write
        # está ativo e Repository/Tag-pattern conferem em pub.dev.
        echo "OIDC token configurado pelo setup-dart"
    - name: Publish
      run: dart pub publish --force
    - name: Log published version
      run: |
        VER="${{ needs.validate_tag.outputs.version }}"
        echo "Published core_frontend $VER"
        echo "URL: https://pub.dev/packages/core_frontend/versions/$VER"
```

O design recomenda a forma manual para garantir o log explícito da `Pub_Dev_URL` exigido pelo Requirement 5.6.

**Job `build_web`:**

```yaml
build_web:
  if: |
    (github.event_name == 'workflow_run' && github.event.workflow_run.conclusion == 'success') ||
    (github.event_name == 'workflow_dispatch' && inputs.target == 'web')
  runs-on: ubuntu-latest
  defaults:
    run:
      working-directory: core_frontend
  steps:
    - uses: actions/checkout@v4
      with:
        ref: ${{ github.event.workflow_run.head_sha || github.ref }}
    - uses: actions/cache@v4
      with:
        path: ~/.pub-cache
        key: pub-${{ runner.os }}-${{ hashFiles('core_frontend/pubspec.lock') }}
    - uses: subosito/flutter-action@v2
      with:
        flutter-version: ${{ env.FLUTTER_VERSION }}
        channel: stable
        cache: true
    - run: flutter pub get
    - name: Build web
      working-directory: core_frontend/example
      run: flutter build web --release --base-href "/${{ github.event.repository.name }}/"
    - name: Verify build artifacts
      working-directory: core_frontend/example
      run: |
        for f in index.html main.dart.js flutter_bootstrap.js; do
          test -f "build/web/$f" || { echo "::error::Missing $f"; exit 1; }
        done
    - uses: actions/upload-artifact@v4
      with:
        name: web-build
        path: core_frontend/example/build/web
        retention-days: 7
    - uses: actions/upload-pages-artifact@v3
      with:
        path: core_frontend/example/build/web
```

**Job `deploy_pages`:**

```yaml
deploy_pages:
  needs: build_web
  runs-on: ubuntu-latest
  permissions:
    pages: write
    id-token: write
  environment:
    name: github-pages
    url: ${{ steps.deployment.outputs.page_url }}
  steps:
    - id: deployment
      uses: actions/deploy-pages@v4
    - name: Log Public_Web_URL
      run: echo "Deployed to ${{ steps.deployment.outputs.page_url }}"
```

**Job `github_release`:**

```yaml
github_release:
  needs: publish_pubdev
  runs-on: ubuntu-latest
  permissions:
    contents: write
  steps:
    - uses: actions/checkout@v4
    - name: Create GitHub Release
      env:
        GH_TOKEN: ${{ github.token }}
        VER: ${{ needs.validate_tag.outputs.version }}
        REPO: ${{ github.repository }}
        SHA: ${{ github.sha }}
      run: |
        OWNER="${REPO%/*}"
        NAME="${REPO#*/}"
        BODY=$(cat <<EOF
        ## core_frontend v$VER

        - 📦 pub.dev: https://pub.dev/packages/core_frontend/versions/$VER
        - 🌐 Demo: https://$OWNER.github.io/$NAME/
        - 🔗 Commit: $SHA
        EOF
        )
        gh release create "v$VER" --title "v$VER" --notes "$BODY"
```

### Componente 3: pub.dev OIDC trust setup

Procedimento manual a ser feito **uma única vez** pelo administrador do pacote em pub.dev:

1. Publicar a primeira versão do pacote manualmente via `dart pub publish` (com login interativo). pub.dev só permite configurar publicação automatizada após existir o pacote.
2. Acessar `https://pub.dev/packages/core_frontend/admin` (precisa estar autenticado como uploader).
3. Na seção **Automated publishing**, ativar **Enable publishing from GitHub Actions**.
4. Preencher:
   - **Repository:** `<owner>/Flutter-Core-FrontEnd`
   - **Tag-pattern:** `v{{version}}`
   - **Require environment:** marcado, valor `pub.dev` (deve casar com `environment:` declarado no job `publish_pubdev`).
5. Salvar.

A partir desse ponto, qualquer execução do workflow que rode `dart pub publish --force` em um ref que case com `vX.Y.Z` e venha do environment `pub.dev` é autenticada via OIDC. Nenhum segredo é necessário.

**Configuração do environment `pub.dev` no GitHub:**

1. Repositório → Settings → Environments → New environment → nome `pub.dev`.
2. (Opcional) Adicionar **Required reviewers** (1 mantenedor) para revisão manual antes de cada publish.
3. (Opcional) Restringir o environment a tags `v*.*.*` em **Deployment branches and tags** → "Selected branches and tags" → adicionar `v*.*.*`.

### Componente 4: GitHub Pages configuration

Configuração manual única:

1. Repositório → Settings → Pages.
2. **Source:** `GitHub Actions` (não "Deploy from a branch").
3. Após o primeiro deploy bem-sucedido, a `Public_Web_URL` aparece em Settings → Pages e nos logs do job `deploy_pages` via `steps.deployment.outputs.page_url`.

O environment `github-pages` é criado automaticamente pelo GitHub na primeira execução do `deploy-pages`. O `--base-href "/{repo}/"` no `flutter build web` é necessário para que os assets resolvam corretamente sob o subpath de Pages.

### Componente 5: Caching strategy

Dois níveis de cache, ambos gratuitos e gerenciados pelo runner:

| Cache         | Path                                                                            | Chave                                                  | Vida útil        |
| ------------- | ------------------------------------------------------------------------------- | ------------------------------------------------------ | ---------------- |
| Flutter SDK   | gerenciado por `subosito/flutter-action@v2` (`cache: true`)                     | versão do Flutter + canal                              | até invalidação  |
| pub.dev cache | `~/.pub-cache`                                                                  | `pub-${{ runner.os }}-${{ hashFiles('core_frontend/pubspec.lock') }}` | LRU 7 dias / 10 GB |

Restore-keys do pub-cache permitem hit parcial quando `pubspec.lock` muda mas a maioria das dependências permanece. Não há cache do build do Flutter Web — ele roda do zero a cada deploy para garantir reprodutibilidade.

### Componente 6: Secret management

| Credencial                   | Origem                                | Uso                                  | Onde é declarado                  |
| ---------------------------- | ------------------------------------- | ------------------------------------ | --------------------------------- |
| `GITHUB_TOKEN`               | Injetado pelo runner                  | `actions/deploy-pages`, `gh release` | Implícito                         |
| OIDC token (Pages)           | Emitido pelo runner com `id-token: write` | Autenticar `actions/deploy-pages`    | Permission no job                 |
| OIDC token (pub.dev)         | Emitido pelo runner com `id-token: write` | Autenticar `dart pub publish`        | Permission no job                 |
| **Nenhum `GitHub_Secret`**   | —                                     | —                                    | —                                 |

O Requirement 9 é satisfeito por construção: como nenhum segredo estático é declarado, não há possibilidade de vazamento e não há "segredo ausente" para checar (o que invalida o Requirement 9.4 por vacuidade — o pipeline só usa tokens efêmeros).

### Componente 7: Tag/version validation logic

Implementado pelo job `validate_tag` descrito acima. Lógica:

```mermaid
flowchart TD
    Start[Trigger: tag ou workflow_dispatch pub-dev] --> CheckRef{Ref casa<br/>refs/tags/vX.Y.Z?}
    CheckRef -->|não| Fail1[Falha + msg]
    CheckRef -->|sim| ExtractTag[TAG = ref sem 'refs/tags/v']
    ExtractTag --> ReadPub[PUB = grep version: pubspec.yaml]
    ReadPub --> Compare{TAG == PUB?}
    Compare -->|não| Fail2[Falha + msg]
    Compare -->|sim| OK[output version=TAG]
    OK --> Pub[publish_pubdev]
```

Falhas explícitas (Requirements 5.8 e 10.5) usando `::error::` para destacar no log e exit 1.

### Componente 8: Branch protection setup

Configuração manual única (Repositório → Settings → Branches → Branch protection rules → Add rule):

- **Branch name pattern:** `main`
- **Require a pull request before merging:** ✅ (1 approval)
- **Require status checks to pass before merging:** ✅
  - **Require branches to be up to date before merging:** ✅ (Requirement 12.2)
  - **Status checks required:** `Validate package` (Requirement 12.1)
- **Restrict deletions:** ✅
- **Block force pushes:** ✅

A regra é aplicada via UI; alternativamente pode ser declarada via Terraform/`gh api` em melhoria futura (não escopada aqui).

### Componente 9: README e badges

**README.md da raiz** (`Flutter-Core-FrontEnd/README.md`):

```markdown
# core_frontend

[![CI](https://github.com/<owner>/Flutter-Core-FrontEnd/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/<owner>/Flutter-Core-FrontEnd/actions/workflows/ci.yml)
[![CD](https://github.com/<owner>/Flutter-Core-FrontEnd/actions/workflows/cd.yml/badge.svg?branch=main)](https://github.com/<owner>/Flutter-Core-FrontEnd/actions/workflows/cd.yml)
[![pub package](https://img.shields.io/pub/v/core_frontend.svg)](https://pub.dev/packages/core_frontend)

Flutter package for ...

- 📦 **Package:** https://pub.dev/packages/core_frontend
- 🌐 **Live demo:** https://<owner>.github.io/Flutter-Core-FrontEnd/
- 📂 **Source:** [`core_frontend/`](./core_frontend)

...
```

**README.md do pacote** (`core_frontend/README.md`): mantém o conteúdo focado em uso da API. É este README que pub.dev exibe.

`<owner>` é resolvido para o owner real no momento da edição manual; os badges não usam variáveis de template.

### Componente 10: Package configuration changes

Mudanças no `core_frontend/pubspec.yaml`:

```yaml
name: core_frontend
description: >-
  A Flutter package providing reusable UI components, theming primitives and
  utility widgets for building product front-ends with a consistent look.
version: 0.1.0
repository: https://github.com/<owner>/Flutter-Core-FrontEnd
issue_tracker: https://github.com/<owner>/Flutter-Core-FrontEnd/issues
homepage: https://<owner>.github.io/Flutter-Core-FrontEnd/

environment:
  sdk: ^3.10.7
  flutter: ">=3.38.0"

dependencies:
  flutter:
    sdk: flutter

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^6.0.0

flutter:
  uses-material-design: true
```

Mudanças explícitas vs. estado atual:

- ❌ Remover `publish_to: 'none'` (Requirement 8.1).
- ✏️ Reescrever `description` para 60–180 caracteres (Requirement 8.2). O atual `"A new Flutter project."` tem 23 caracteres.
- ➕ Adicionar `repository` (Requirement 8.3).
- ➕ Adicionar `issue_tracker` e `homepage` (recomendado, sobe o pub score).
- ✅ Manter `version: 0.1.0` (Requirement 8.4 — já em SemVer).

Arquivos novos no `core_frontend/`:

- `LICENSE` — recomendado MIT ou BSD-3-Clause; alinhado com o ecossistema Flutter.
- `CHANGELOG.md` — entrada inicial:
  ```markdown
  ## 0.1.0

  - Initial release.
  ```
- `README.md` — já existe; será revisado para conteúdo focado em consumidores do pacote.

## Data Models

Esta feature não modela dados de runtime. Os "modelos" relevantes são estruturas declarativas:

### Modelo: Workflow YAML schema

| Campo                        | Tipo               | Notas                                                                 |
| ---------------------------- | ------------------ | --------------------------------------------------------------------- |
| `name`                       | string             | Nome humano do workflow                                               |
| `on`                         | object             | Triggers (push, pull_request, workflow_dispatch, workflow_run, push.tags) |
| `env.FLUTTER_VERSION`        | string             | Versão única reusada por todos os jobs (Requirements 7.3, 7.4)         |
| `defaults.run.working-directory` | string         | `core_frontend` (Requirements 7.7, 7.8)                                |
| `permissions`                | object             | `id-token: write`, `pages: write`, `contents: write` por job conforme necessário |
| `jobs.<id>.if`               | expression         | Gating condicional por evento                                          |
| `jobs.<id>.needs`            | string[]           | Dependência entre jobs                                                 |
| `jobs.<id>.environment`      | object             | `github-pages` ou `pub.dev`                                            |
| `jobs.<id>.outputs`          | map<string,string> | Ex.: `version` exportada por `validate_tag`                            |

### Modelo: pubspec.yaml (campos relevantes para publicação)

| Campo            | Obrigatório? | Validação                                  | Origem do requisito |
| ---------------- | ------------ | ------------------------------------------ | ------------------- |
| `name`           | sim          | Já presente                                | —                   |
| `description`    | sim          | 60–180 caracteres                          | Req 8.2             |
| `version`        | sim          | Regex `^\d+\.\d+\.\d+$`                    | Req 8.4             |
| `repository`     | sim          | URL HTTPS válida                           | Req 8.3             |
| `publish_to`     | ausente      | Não pode existir no arquivo                | Req 8.1             |
| `environment.sdk`| sim          | Já `^3.10.7`                               | —                   |

### Modelo: GitHub Release body

```
## core_frontend v{X.Y.Z}

- 📦 pub.dev: https://pub.dev/packages/core_frontend/versions/{X.Y.Z}
- 🌐 Demo: https://{owner}.github.io/{repo}/
- 🔗 Commit: {sha}
```

Sem anexos binários (Requirement 6.4).

## Error Handling

### Estratégia geral

Todos os erros são tratados pela própria semântica do GitHub Actions: passo que falha (`exit != 0`) → job falha → workflow falha → status check `failure`. O design adiciona três camadas explícitas:

1. **Mensagens `::error::`** em verificações customizadas (validate_tag, verify build artifacts) para que apareçam no Summary.
2. **`continue-on-error: true`** apenas no passo `dart pub publish --dry-run` quando o evento é `pull_request` (Requirement 1.4): a saída completa fica no log, mas o status do PR não cai.
3. **`needs:` entre jobs** evita "deploy órfão": `deploy_pages` só roda se `build_web` passou; `github_release` só roda se `publish_pubdev` passou (Requirements 6.5, 10.6).

### Tabela de cenários de falha

| Cenário                                                  | Comportamento esperado                                                          | Requisito           |
| -------------------------------------------------------- | ------------------------------------------------------------------------------- | ------------------- |
| Formatação incorreta em PR                               | `dart format --set-exit-if-changed` retorna ≠ 0 → job falha → status `failure`  | 1.3                 |
| Lint quebrado em PR                                      | `flutter analyze` ≠ 0 → status `failure`                                        | 1.3                 |
| Teste quebrado em PR                                     | `flutter test` ≠ 0 → status `failure`                                           | 1.3                 |
| `dart pub publish --dry-run` falha em PR                 | Step falha mas `continue-on-error: true` → log preservado, status `success`     | 1.4                 |
| `dart pub publish --dry-run` falha em push para main     | Step falha → job falha → status `failure`                                        | 2.2                 |
| `flutter build web` falha                                | Job `build_web` falha → `deploy_pages` não roda                                 | 3.4, 4.5            |
| Arquivos do build ausentes                               | Step de verificação falha com `::error::Missing <file>`                         | 3.5                 |
| `actions/upload-pages-artifact` ou `deploy-pages` falham | Job falha → artefato `web-build` preservado por 7 dias para diagnóstico         | 4.5                 |
| Tag fora do formato `vX.Y.Z`                             | `validate_tag` falha com `::error::Esperava tag vX.Y.Z, recebi <ref>`           | 10.5                |
| `version` em pubspec ≠ tag                               | `validate_tag` falha com mensagem explicando ambos os valores                   | 5.8                 |
| OIDC trust não configurado em pub.dev                    | `dart pub publish --force` falha com erro do servidor → status `failure`        | 5.7                 |
| `publish_pubdev` falha por qualquer motivo               | `github_release` não roda (gated por `needs:`)                                  | 6.5                 |
| `workflow_dispatch` `target=pub-dev` em ref não-tag      | `validate_tag.if` ainda casa, mas verificação de regex falha                    | 10.5                |
| `workflow_run` com `conclusion: failure`                 | Job `build_web` não roda (gated por `if: ... == 'success'`)                     | 2.3 (negativo)      |

### Idempotência e retry

- **Pages deploy:** `actions/deploy-pages` é idempotente — re-rodar substitui a versão atual sem efeito colateral.
- **pub.dev publish:** **não é idempotente**. Tentar republicar a mesma versão falha com erro do servidor. O design lida com isso via `validate_tag` (mesma versão = mesma tag = não dispara duas vezes a menos que se delete e reaplique a tag manualmente, o que é uma ação consciente).
- **GitHub Release:** se já existir uma release para a tag, `gh release create` falha. Em caso de re-execução manual, o operador deve deletar a release anterior antes (ou trocaremos por `gh release create --notes ... || gh release edit ...` em iteração futura se for um problema recorrente).

## Testing Strategy

### Aplicabilidade de Property-Based Testing

**PBT não se aplica a esta feature.** A entrega consiste em:

- Configuração declarativa de GitHub Actions (YAML).
- Configuração de plataformas externas (pub.dev OIDC trust, GitHub Pages source, branch protection).
- Edição de arquivos de pacote (`pubspec.yaml`, `LICENSE`, `CHANGELOG.md`, `README.md`).

Não há função pura sobre cuja saída se possa formular um "for all X, P(X)". Os comportamentos são triggerados por eventos discretos do GitHub e validados por execução real do pipeline. Por isso a seção *Correctness Properties* foi omitida deste documento, conforme a regra do workflow para casos IaC/configuração.

### Estratégias de teste adotadas

#### 1. Smoke tests (one-shot)

Executados manualmente uma única vez após a primeira configuração:

- **CI smoke:** abrir um PR de mudança trivial (ex.: corrigir typo no README) e confirmar que o status check `Validate package` aparece e fica verde.
- **CI red-path smoke:** abrir um PR que introduz erro de formatação propositalmente, confirmar status `failure`, depois corrigir e confirmar que vira `success`.
- **CD Web smoke:** mergear um PR para `main` e confirmar que o site fica disponível em `https://<owner>.github.io/Flutter-Core-FrontEnd/`.
- **CD pub.dev smoke:** após configurar o OIDC trust, fazer push da tag `v0.1.0` e confirmar:
  - Pacote aparece em `https://pub.dev/packages/core_frontend/versions/0.1.0`.
  - GitHub Release criada com link correto.

#### 2. Integration tests (1–3 exemplos representativos)

Cobrem comportamentos que dependem de serviço externo e cuja resposta não varia com input:

- **Pages logging:** verificar via job log que `Public_Web_URL` foi impressa (Requirement 4.4).
- **Tag mismatch:** push de tag `v9.9.9` quando pubspec está em `0.1.0` → confirmar que o job `validate_tag` falha com a mensagem esperada (Requirement 5.8).
- **Manual dispatch com ref errada:** disparar `workflow_dispatch` com `target=pub-dev` em `main` (não-tag) → confirmar falha (Requirement 10.5).

#### 3. Schema/lint validation

Antes de merge, validações automáticas locais e via CI:

- **`actionlint`** (opcional, recomendado): validar sintaxe e referências de actions nos workflows. Pode ser adicionado como passo extra do CI em iteração futura.
- **`dart pub publish --dry-run`** já é a "schema validation" do pubspec — roda no CI a cada PR.
- **Inspeção visual do plano:** revisar `cd.yml` em PR contra `main`, com 1 reviewer (a própria branch protection garante).

#### 4. Snapshot/manual checks para configuração externa

Estado de configuração que o pipeline não controla diretamente, mas precisa estar correto:

| Item                                  | Como verificar                                                       |
| ------------------------------------- | -------------------------------------------------------------------- |
| pub.dev "Automated publishing" ativo  | Visualmente em `pub.dev/packages/core_frontend/admin`                |
| GitHub Pages source = "GitHub Actions"| Settings → Pages                                                     |
| Branch protection rule em `main`      | Settings → Branches                                                  |
| Environment `pub.dev` existe          | Settings → Environments                                              |
| Environment `github-pages` existe     | Criado automaticamente; Settings → Environments após primeiro deploy |

Esses itens podem ser auditados via `gh api` em scripts de melhoria futura (não escopado aqui).

#### 5. Cobertura por requisito

| Requisito | Coberto por                                            |
| --------- | ------------------------------------------------------ |
| 1.1–1.6   | Smoke CI + execução real em todo PR                    |
| 2.1–2.3   | Smoke CD Web + workflow_run gating                     |
| 3.1–3.6   | Step `Verify build artifacts` + smoke + upload-artifact |
| 4.1–4.6   | Smoke CD Web + log do `page_url`                       |
| 5.1–5.8   | Smoke CD pub.dev + integration test de tag mismatch    |
| 6.1–6.5   | Smoke CD pub.dev (verificar Release criada)            |
| 7.1–7.8   | Inspeção do diff dos workflows em PR                   |
| 8.1–8.7   | `dart pub publish --dry-run` no CI + smoke pub.dev     |
| 9.1–9.4   | Inspeção: nenhum `secrets.*` referenciado              |
| 10.1–10.6 | Smoke `workflow_dispatch` com cada combinação          |
| 11.1–11.4 | Inspeção visual do README após merge                   |
| 12.1–12.3 | Verificar via UI tentando merge de PR sem CI verde     |

### Limitações

Não é possível testar automaticamente a configuração em pub.dev (tela admin) nem a regra de branch protection sem gh CLI tokens com escopo elevado, o que vai contra o princípio "zero segredo". Esses itens ficam como verificação manual de checklist na primeira configuração e em revisões periódicas.
