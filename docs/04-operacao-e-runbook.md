# Aurora Hub - Operacao e Runbook

## 1. Pre-requisitos

- Flutter SDK compativel com `sdk: ^3.11.0`
- Projeto Firebase configurado (`flutter-boer`)
- Credenciais JsonBin para CRUD de produtos

## 2. Setup local

```bash
flutter pub get
```

## 3. Execucao

### Sem JsonBin (modo sem catalogo remoto completo)
```bash
flutter run -d chrome
```

### Com JsonBin (recomendado)
```bash
flutter run -d chrome --dart-define-from-file=secrets.local.json
```

Exemplo de `secrets.local.json`:

```json
{
  "AURORA_JSONBIN_ID": "SEU_BIN_ID",
  "AURORA_JSONBIN_MASTER_KEY": "SUA_MASTER_KEY"
}
```

## 4. VS Code

Arquivo `.vscode/launch.json` ja inclui:
- `AuroraHub (Chrome + JsonBin)` com `--dart-define-from-file=secrets.local.json`.

## 5. Qualidade e validacao

```bash
dart format lib test
flutter analyze --no-pub
flutter test --no-pub
flutter build web --no-pub
```

## 6. Troubleshooting rapido

### Erro: "Defina AURORA_JSONBIN_MASTER_KEY..."
- Rodar app com `--dart-define` ou `--dart-define-from-file`.

### Erro no PowerShell com chave iniciando em `$`
- Usar aspas na chave ou preferir arquivo de secrets.

### Erro: "No supported devices found ... windows"
- Rodar no Chrome ou habilitar toolchain Windows desktop.

### Erro de carregamento de catalogo
- Confirmar BIN_ID, Master Key e conectividade com `api.jsonbin.io`.

### Erro de login/cadastro
- Validar providers de email/senha no Firebase Auth.
- Conferir regras e permissao de escrita em `firestore.rules`.

## 7. Regras e seguranca

- `firestore.rules`
  - `usuarios/{userId}`: escrita apenas pelo proprio usuario autenticado.
  - `produtos/{produtoId}`: leitura publica, escrita autenticada.
- `storage.rules`
  - leitura publica em `/produtos/**`
  - escrita apenas para usuario autenticado.
- `secrets.local.json` deve permanecer fora de commit.

## 8. Checklist operacional antes de release

1. Confirmar execucao com JsonBin real.
2. Validar login, cadastro, atualizacao de perfil e troca de senha.
3. Validar CRUD de produto (criar, editar, excluir, recarregar).
4. Validar checkout e historico local.
5. Rodar format/analyze/test/build web.
