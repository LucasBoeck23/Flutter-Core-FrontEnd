# Requirements Document

## Introduction

Este documento descreve os requisitos para um pipeline de CI/CD do projeto Flutter `core_frontend`, executado pelo GitHub Actions. O projeto é um **pacote Flutter** publicado no `pub.dev`, acompanhado de um aplicativo de demonstração em `example/` que é compilado para Flutter Web e hospedado gratuitamente no **GitHub Pages**.

O pipeline tem três objetivos principais:

1. Validar automaticamente cada alteração de código por meio de análise estática, formatação, testes e verificação de prontidão para publicação (`pub publish --dry-run`).
2. Publicar o aplicativo de demonstração (Example_App) em uma URL pública do GitHub Pages a cada push bem-sucedido na `Default_Branch`.
3. Publicar o pacote `core_frontend` no `pub.dev` automaticamente quando uma Release_Tag no formato `vX.Y.Z` for enviada, usando autenticação **OIDC** (sem segredo estático).

A solução visa custo zero (uso exclusivo de tiers gratuitos: GitHub Actions, GitHub Pages, pub.dev), reprodutibilidade dos builds, rastreabilidade dos artefatos e proteção da branch principal.

## Glossary

- **Repository**: Repositório Git hospedado no GitHub que contém o código-fonte do projeto.
- **Package_Directory**: Subdiretório `core_frontend/` na raiz do Repository, onde residem os arquivos do pacote Flutter (`pubspec.yaml`, `lib/`, `test/`, etc.) e que é o diretório de trabalho de todos os comandos `flutter` e `dart` executados pelos pipelines.
- **Package**: Pacote Flutter denominado `core_frontend`, definido pelo `pubspec.yaml` no Package_Directory e destinado à publicação em Pub_Dev_Registry.
- **Example_App**: Aplicativo Flutter Web localizado em `core_frontend/example/`, que consome o Package e serve como demonstração pública hospedada no Web_Host.
- **CI_Pipeline**: Workflow do GitHub Actions responsável por validar o código em cada Pull_Request e push, executando análise estática, verificação de formatação, testes e verificação de publicação (`dart pub publish --dry-run`).
- **CD_Pipeline**: Workflow do GitHub Actions responsável por construir o Web_Build do Example_App, publicá-lo no Web_Host e publicar o Package no Pub_Dev_Registry quando uma Release_Tag é enviada.
- **Default_Branch**: Branch principal do Repository, denominada `main`.
- **Pull_Request**: Solicitação de merge para a Default_Branch aberta no GitHub.
- **Flutter_SDK**: Distribuição do Flutter usada para compilar o projeto, na versão estável compatível com o `environment.sdk` declarado em `pubspec.yaml` (Dart `^3.10.7`).
- **Web_Build**: Conjunto de arquivos estáticos gerados pelo comando `flutter build web --release` executado dentro do diretório do Example_App, gravados em `core_frontend/example/build/web`.
- **Web_Host**: Serviço gratuito de hospedagem estática usado para publicar o Web_Build, definido como **GitHub Pages**.
- **Pages_Artifact**: Artefato de Pages gerado pela action oficial `actions/upload-pages-artifact` a partir do Web_Build e consumido pela action oficial `actions/deploy-pages` para publicação no Web_Host.
- **Public_Web_URL**: URL HTTPS pública servida pelo Web_Host após o deploy do Pages_Artifact, no formato `https://{owner}.github.io/{repo}/`.
- **Pub_Dev_Registry**: Registro oficial de pacotes Dart e Flutter, acessível em `https://pub.dev`.
- **Pub_Dev_URL**: URL pública do Package no Pub_Dev_Registry, no formato `https://pub.dev/packages/core_frontend`.
- **OIDC_Token**: Token OpenID Connect emitido pelo GitHub Actions e usado para autenticar publicações automatizadas no Pub_Dev_Registry, conforme o procedimento descrito em `https://dart.dev/tools/pub/automated-publishing`.
- **GitHub_Release**: Recurso do GitHub usado para registrar uma versão associada a uma Release_Tag.
- **Release_Tag**: Tag Git no formato `vX.Y.Z` (Semantic Versioning) que dispara a publicação do Package no Pub_Dev_Registry e a criação da GitHub_Release.
- **Workflow_File**: Arquivo YAML armazenado em `.github/workflows/` que define um pipeline.
- **GitHub_Secret**: Variável criptografada armazenada nas configurações do Repository, usada para credenciais sensíveis.
- **Build_Artifact**: Saída de uma execução de pipeline (Web_Build, logs ou outros artefatos) anexada à execução do workflow.
- **Status_Check**: Resultado reportado pelo GitHub Actions ao GitHub para uma execução de workflow associada a um commit ou Pull_Request.

## Requirements

### Requirement 1: Validação Automática em Pull Requests

**User Story:** Como desenvolvedor, eu quero que o código de cada Pull_Request seja validado automaticamente, para que eu detecte problemas antes do merge na Default_Branch.

#### Acceptance Criteria

1. WHEN um Pull_Request é aberto ou atualizado contra a Default_Branch, THE CI_Pipeline SHALL executar, no Package_Directory, na ordem: `flutter pub get`, `dart format --output=none --set-exit-if-changed .`, `flutter analyze` e `flutter test`.
2. WHEN um Pull_Request é aberto ou atualizado contra a Default_Branch, THE CI_Pipeline SHALL executar `dart pub publish --dry-run` no Package_Directory após a etapa `flutter test`.
3. IF qualquer comando descrito em 1.1 retornar código de saída diferente de zero, THEN THE CI_Pipeline SHALL reportar Status_Check com estado `failure` ao Pull_Request.
4. IF o comando `dart pub publish --dry-run` descrito em 1.2 retornar código de saída diferente de zero em um Pull_Request, THEN THE CI_Pipeline SHALL registrar a saída completa do comando no log da execução e reportar Status_Check com estado `success` ao Pull_Request.
5. WHEN todos os comandos descritos em 1.1 concluírem com código de saída zero, THE CI_Pipeline SHALL reportar Status_Check com estado `success` ao Pull_Request.
6. THE CI_Pipeline SHALL concluir a execução em até 15 minutos para um Pull_Request que altere apenas arquivos Dart no Package_Directory.

### Requirement 2: Validação Automática em Push para a Branch Principal

**User Story:** Como mantenedor do projeto, eu quero que cada push para a Default_Branch seja validado, para que ela permaneça em estado funcional e pronta para publicação.

#### Acceptance Criteria

1. WHEN um commit é enviado diretamente para a Default_Branch, THE CI_Pipeline SHALL executar, no Package_Directory, na ordem: `flutter pub get`, `dart format --output=none --set-exit-if-changed .`, `flutter analyze`, `flutter test` e `dart pub publish --dry-run`.
2. IF qualquer comando descrito em 2.1 retornar código de saída diferente de zero em um push para a Default_Branch, THEN THE CI_Pipeline SHALL reportar Status_Check com estado `failure` ao commit.
3. WHEN o CI_Pipeline conclui com estado `success` após um push para a Default_Branch, THE CD_Pipeline SHALL ser disparado para gerar o Web_Build do Example_App e publicá-lo no Web_Host.

### Requirement 3: Geração do Web_Build do Example_App

**User Story:** Como desenvolvedor, eu quero que o pipeline gere uma versão Flutter Web do Example_App, para que ela possa ser hospedada no Web_Host.

#### Acceptance Criteria

1. WHEN o CD_Pipeline é disparado por um push bem-sucedido na Default_Branch, THE CD_Pipeline SHALL executar `flutter pub get` no Package_Directory e em seguida `flutter build web --release --base-href "/{repo}/"` no diretório `core_frontend/example/`, usando a versão do Flutter_SDK declarada no Workflow_File.
2. WHEN `flutter build web --release` conclui com código de saída zero, THE CD_Pipeline SHALL gravar o Web_Build no diretório `core_frontend/example/build/web` da máquina executora.
3. WHEN `flutter build web --release` conclui com código de saída zero, THE CD_Pipeline SHALL verificar que o diretório `core_frontend/example/build/web` contém os arquivos `index.html`, `main.dart.js` e `flutter_bootstrap.js` antes de prosseguir.
4. IF o comando `flutter build web --release` retornar código de saída diferente de zero, THEN THE CD_Pipeline SHALL interromper a execução e reportar Status_Check com estado `failure`.
5. IF a verificação descrita em 3.3 não localizar todos os arquivos esperados, THEN THE CD_Pipeline SHALL interromper a execução e reportar Status_Check com estado `failure`.
6. THE CD_Pipeline SHALL anexar o Web_Build como Build_Artifact da execução do workflow, com retenção mínima de 7 dias.

### Requirement 4: Deploy do Example_App no GitHub Pages

**User Story:** Como desenvolvedor, eu quero que o Web_Build do Example_App seja publicado em uma URL pública gratuita após cada push na Default_Branch, para que eu possa testar a aplicação no navegador.

#### Acceptance Criteria

1. WHEN o Web_Build é gerado com sucesso pelo CD_Pipeline, THE CD_Pipeline SHALL gerar um Pages_Artifact a partir do diretório `core_frontend/example/build/web` usando a action `actions/upload-pages-artifact`.
2. WHEN o Pages_Artifact é gerado com sucesso, THE CD_Pipeline SHALL publicar o Pages_Artifact no Web_Host usando a action `actions/deploy-pages`.
3. THE CD_Pipeline SHALL declarar as permissões `pages: write` e `id-token: write` no job responsável pelo deploy no Web_Host.
4. WHEN o deploy no Web_Host conclui com código de saída zero, THE CD_Pipeline SHALL registrar a Public_Web_URL no log da execução do workflow.
5. IF a geração do Pages_Artifact ou o deploy no Web_Host retornar código de saída diferente de zero, THEN THE CD_Pipeline SHALL reportar Status_Check com estado `failure` e preservar o Build_Artifact do Web_Build.
6. THE Public_Web_URL SHALL servir o Web_Build sobre HTTPS.

### Requirement 5: Publicação Automatizada do Package no pub.dev

**User Story:** Como mantenedor do Package, eu quero que cada Release_Tag publique automaticamente uma nova versão do Package no Pub_Dev_Registry, para que eu não precise executar a publicação manualmente.

#### Acceptance Criteria

1. WHEN uma Release_Tag no formato `vX.Y.Z` é enviada para o Repository, THE CD_Pipeline SHALL executar `flutter pub get` e em seguida `dart pub publish --dry-run` no Package_Directory.
2. IF o comando `dart pub publish --dry-run` descrito em 5.1 retornar código de saída diferente de zero, THEN THE CD_Pipeline SHALL interromper a execução, não publicar no Pub_Dev_Registry e reportar Status_Check com estado `failure`.
3. WHEN o comando `dart pub publish --dry-run` conclui com código de saída zero, THE CD_Pipeline SHALL autenticar no Pub_Dev_Registry usando o OIDC_Token emitido pelo GitHub Actions, conforme o procedimento de publicação automatizada documentado em `https://dart.dev/tools/pub/automated-publishing`.
4. THE CD_Pipeline SHALL declarar a permissão `id-token: write` no job responsável pela publicação no Pub_Dev_Registry.
5. WHEN a autenticação OIDC conclui com sucesso, THE CD_Pipeline SHALL executar `dart pub publish --force` no Package_Directory.
6. WHEN o comando `dart pub publish --force` conclui com código de saída zero, THE CD_Pipeline SHALL registrar no log da execução o número da versão publicada (lido do campo `version` do `pubspec.yaml`) e a Pub_Dev_URL correspondente.
7. IF o comando `dart pub publish --force` retornar código de saída diferente de zero, THEN THE CD_Pipeline SHALL reportar Status_Check com estado `failure` e registrar a saída completa do comando no log da execução.
8. THE CD_Pipeline SHALL falhar com mensagem explícita no log se o valor do campo `version` em `pubspec.yaml` não corresponder à parte `X.Y.Z` da Release_Tag que disparou a execução.

### Requirement 6: Publicação de GitHub Release Associada à Release_Tag

**User Story:** Como usuário do Package, eu quero que cada Release_Tag tenha uma GitHub_Release com links para a versão publicada e para a demonstração web, para que eu possa localizar rapidamente os recursos da versão.

#### Acceptance Criteria

1. WHEN o CD_Pipeline conclui com sucesso a publicação descrita no Requirement 5 para uma Release_Tag, THE CD_Pipeline SHALL criar uma GitHub_Release associada à mesma Release_Tag.
2. THE CD_Pipeline SHALL incluir no corpo da GitHub_Release a Pub_Dev_URL apontando para a versão publicada e a Public_Web_URL do Example_App.
3. THE CD_Pipeline SHALL incluir no corpo da GitHub_Release o SHA do commit associado à Release_Tag.
4. THE CD_Pipeline SHALL NOT anexar arquivos binários (incluindo APK ou ZIP do Web_Build) à GitHub_Release.
5. IF a publicação descrita no Requirement 5 falhar para a Release_Tag, THEN THE CD_Pipeline SHALL NOT criar a GitHub_Release.

### Requirement 7: Configuração do Pipeline no Repositório

**User Story:** Como desenvolvedor, eu quero que a configuração do pipeline esteja versionada no Repository, para que alterações sejam rastreáveis e revisáveis.

#### Acceptance Criteria

1. THE CI_Pipeline SHALL ser definido em um Workflow_File localizado em `.github/workflows/ci.yml`.
2. THE CD_Pipeline SHALL ser definido em um Workflow_File localizado em `.github/workflows/cd.yml`.
3. THE Workflow_File do CI_Pipeline SHALL declarar a versão do Flutter_SDK em uma variável única reutilizada por todos os jobs do CI_Pipeline.
4. THE Workflow_File do CD_Pipeline SHALL declarar a versão do Flutter_SDK em uma variável única reutilizada por todos os jobs do CD_Pipeline.
5. THE CI_Pipeline SHALL armazenar em cache o diretório `~/.pub-cache` indexado pelo hash do arquivo `core_frontend/pubspec.lock`.
6. THE CD_Pipeline SHALL armazenar em cache o diretório `~/.pub-cache` indexado pelo hash do arquivo `core_frontend/pubspec.lock`.
7. THE CI_Pipeline SHALL configurar o diretório de trabalho padrão (`working-directory`) dos jobs como `core_frontend`.
8. THE CD_Pipeline SHALL configurar o diretório de trabalho padrão (`working-directory`) dos jobs como `core_frontend`, exceto para etapas que executam ações no Repository inteiro (como `actions/checkout`, `actions/upload-pages-artifact` e `actions/deploy-pages`).

### Requirement 8: Configuração do Package para Publicação no pub.dev

**User Story:** Como mantenedor do Package, eu quero que o `pubspec.yaml` esteja configurado para publicação no Pub_Dev_Registry, para que `dart pub publish` aceite o Package.

#### Acceptance Criteria

1. THE `pubspec.yaml` do Package SHALL NOT conter o campo `publish_to: 'none'`.
2. THE `pubspec.yaml` do Package SHALL declarar um campo `description` com no mínimo 60 e no máximo 180 caracteres.
3. THE `pubspec.yaml` do Package SHALL declarar um campo `repository` apontando para a URL do Repository.
4. THE `pubspec.yaml` do Package SHALL declarar um campo `version` em formato Semantic Versioning (`X.Y.Z`).
5. THE Package_Directory SHALL conter um arquivo `LICENSE` na raiz.
6. THE Package_Directory SHALL conter um arquivo `CHANGELOG.md` na raiz com uma entrada para a versão atual declarada em `pubspec.yaml`.
7. THE Package_Directory SHALL conter um arquivo `README.md` na raiz.

### Requirement 9: Gestão de Credenciais

**User Story:** Como mantenedor, eu quero que credenciais sensíveis sejam protegidas, para que segredos não sejam expostos no Repository ou nos logs.

#### Acceptance Criteria

1. THE CI_Pipeline SHALL ler todas as credenciais exclusivamente a partir de GitHub_Secrets ou de tokens efêmeros emitidos pelo GitHub Actions (`GITHUB_TOKEN` e OIDC_Token).
2. THE CD_Pipeline SHALL ler todas as credenciais exclusivamente a partir de GitHub_Secrets ou de tokens efêmeros emitidos pelo GitHub Actions (`GITHUB_TOKEN` e OIDC_Token).
3. THE CD_Pipeline SHALL NOT ler tokens estáticos do Pub_Dev_Registry de GitHub_Secrets, e SHALL usar o OIDC_Token descrito no Requirement 5 para autenticar a publicação.
4. IF um GitHub_Secret obrigatório referenciado por um Workflow_File estiver ausente, THEN o respectivo pipeline SHALL falhar antes de executar a etapa que depende do segredo e registrar o nome do segredo ausente no log.

### Requirement 10: Disparo Manual do Pipeline de Deploy

**User Story:** Como desenvolvedor, eu quero disparar manualmente o deploy a partir da interface do GitHub, para que eu possa republicar o Example_App sem fazer um novo commit.

#### Acceptance Criteria

1. THE CD_Pipeline SHALL aceitar o evento `workflow_dispatch` do GitHub Actions.
2. THE CD_Pipeline SHALL expor um parâmetro de entrada `target` no evento `workflow_dispatch` com os valores permitidos `web` e `pub-dev`.
3. WHEN um usuário com permissão de escrita no Repository dispara o CD_Pipeline pelo evento `workflow_dispatch` selecionando a Default_Branch e `target` igual a `web`, THE CD_Pipeline SHALL executar as etapas de build e deploy descritas nos Requirements 3 e 4.
4. WHEN um usuário com permissão de escrita no Repository dispara o CD_Pipeline pelo evento `workflow_dispatch` selecionando uma Release_Tag e `target` igual a `pub-dev`, THE CD_Pipeline SHALL executar as etapas descritas nos Requirements 5 e 6.
5. IF o evento `workflow_dispatch` for disparado com `target` igual a `pub-dev` em uma referência que não seja uma Release_Tag no formato `vX.Y.Z`, THEN THE CD_Pipeline SHALL interromper a execução e reportar Status_Check com estado `failure` com mensagem explicando o requisito de Release_Tag.
6. IF qualquer etapa de deploy do CD_Pipeline depender de um Build_Artifact que não foi gerado com sucesso pela etapa de build correspondente, THEN THE CD_Pipeline SHALL interromper a etapa de deploy antes de iniciá-la e reportar Status_Check com estado `failure`.

### Requirement 11: Visibilidade do Status do Pipeline

**User Story:** Como leitor do Repository, eu quero ver o estado atual do pipeline e a versão publicada na página inicial do projeto, para que eu saiba se o Package está em estado funcional e qual é a versão atual.

#### Acceptance Criteria

1. THE Repository SHALL conter no arquivo `README.md` da raiz do Repository um badge gerado pelo GitHub Actions indicando o status da execução mais recente do CI_Pipeline na Default_Branch.
2. THE Repository SHALL conter no arquivo `README.md` da raiz do Repository um badge gerado pelo GitHub Actions indicando o status da execução mais recente do CD_Pipeline na Default_Branch.
3. THE Repository SHALL conter no arquivo `README.md` da raiz do Repository um badge oficial do Pub_Dev_Registry (`https://img.shields.io/pub/v/core_frontend`) indicando a versão mais recente publicada do Package.
4. THE Repository SHALL conter no arquivo `README.md` da raiz do Repository a Public_Web_URL associada à última execução bem-sucedida do CD_Pipeline na Default_Branch.

### Requirement 12: Proteção da Branch Principal

**User Story:** Como mantenedor, eu quero impedir merges que quebrem a Default_Branch, para que ela permaneça sempre em estado funcional.

#### Acceptance Criteria

1. THE Repository SHALL configurar regra de proteção na Default_Branch exigindo que o Status_Check do CI_Pipeline esteja com estado `success` antes de permitir o merge de um Pull_Request.
2. THE Repository SHALL configurar regra de proteção na Default_Branch exigindo que o Pull_Request esteja atualizado com a Default_Branch antes de permitir o merge.
3. WHERE a regra de proteção descrita em 12.1 está ativa e o Status_Check do CI_Pipeline está com estado `failure` ou `pending` para um Pull_Request, THE Repository SHALL impedir o merge do Pull_Request via interface do GitHub.
