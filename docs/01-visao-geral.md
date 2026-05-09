# Aurora Hub - Visao Geral

## 1. Objetivo do projeto

O Aurora Hub e um app Flutter orientado a:
- autenticacao de usuarios com Firebase Auth;
- gerenciamento de perfil no Firestore;
- exibicao e administracao de catalogo de produtos com MockAPI;
- experiencia de compra simulada (carrinho e pedidos em memoria).

O foco atual e demonstrar fluxo de produto ponta a ponta (catalogo -> carrinho -> checkout) com uma UI tematica.

## 2. Stack principal

### App
- Flutter (Dart, Material 3)
- Provider para estado de carrinho

### Backend e servicos
- Firebase Auth (login/cadastro/sessao)
- Cloud Firestore (dados de usuario)
- MockAPI (fonte remota do catalogo de produtos)
- Firebase Storage (regras e CORS configurados; uso de produto prioriza MockAPI)

### Bibliotecas relevantes
- `http` (integracao MockAPI)
- `cached_network_image` (imagem remota de produto)
- `mask_text_input_formatter` (telefone/perfil)
- `intl` (datas em pedidos)

## 3. Fronteiras de dados

### Produtos (MockAPI)
- Fonte de verdade: `lib/features/products/product_repository.dart`
- Chaves esperadas:
  - `id`
  - `nome`
  - `marca`
  - `descricao`
  - `preco`
  - `imagem`

### Usuario (Firebase)
- Auth: email/senha
- Firestore: `usuarios/{uid}` com `nome`, `telefone`, `email`, `criadoEm`, `atualizadoEm`

## 4. Fluxo macro da aplicacao

1. `lib/main.dart` inicializa Firebase.
2. `lib/app.dart` monta tema/provider e aplica auth gate.
3. Usuario autenticado entra em `HomePage`.
4. `HomePage` direciona para Loja, Compras, Admin ou Perfil.
5. Catalogo e CRUD de produtos trafegam via MockAPI.
6. Checkout consolida pedido em estado local.

## 5. Estado do projeto hoje

- Catalogo em producao de app esta em MockAPI.
- Firestore continua ativo para identidade/perfil de usuario.
- Carrinho e historico de pedidos sao locais (sem persistencia server-side).
- `README.md` e `AGENTS.md` estao alinhados com esse estado.

## 6. Arquivos de configuracao importantes

- `pubspec.yaml` - dependencias Flutter/Dart.
- `firebase.json` - amarra regras de Firestore e Storage.
- `firestore.rules` - politicas de leitura/escrita de usuarios/produtos.
- `storage.rules` - politicas para arquivos em `/produtos`.
- `cors.json` - politica CORS do bucket.
- `.vscode/launch.json` - launch Chrome com `--dart-define-from-file`.
