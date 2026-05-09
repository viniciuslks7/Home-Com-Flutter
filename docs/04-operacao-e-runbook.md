# Aurora Hub - Operacao e Runbook

## 1. Pre-requisitos

- Flutter SDK compativel com `sdk: ^3.11.0`
- Projeto Firebase configurado (`flutter-boer`)
- Credenciais MockAPI para CRUD de produtos

## 2. Setup local

```bash
flutter pub get
```

## 3. Execucao

### Sem MockAPI (modo sem catalogo remoto completo)
```bash
flutter run -d chrome
```

### Com MockAPI (recomendado)
```bash
flutter run -d chrome
```

(Não requer variáveis de ambiente secretas, a URL do MockAPI já está pré-configurada em `product_repository.dart`).

## 4. VS Code

Arquivo `.vscode/launch.json` ja inclui:
- `AuroraHub (Chrome)` para lançar direto no web.

## 5. Qualidade e validacao

```bash
dart format lib test
flutter analyze --no-pub
flutter test --no-pub
flutter build web --no-pub
```

## 6. Troubleshooting rapido

### Erro: "Nenhum produto listado"
- Confirmar se a tabela `products` existe no MockAPI e se o schema possui os campos corretos.

### Erro: "No supported devices found ... windows"
- Rodar no Chrome ou habilitar toolchain Windows desktop.

### Erro de carregamento de catalogo
- Confirmar conectividade com o `mockapi.io`.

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

1. Confirmar execucao com MockAPI real.
2. Validar login, cadastro, atualizacao de perfil e troca de senha.
3. Validar CRUD de produto (criar, editar, excluir, recarregar).
4. Validar checkout e historico local.
5. Rodar format/analyze/test/build web.
