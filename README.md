# Aurora Hub

Aplicativo Flutter com autenticacao Firebase, vitrine de produtos e administracao de catalogo via JsonBin.

## Documentacao completa

- `docs/01-visao-geral.md` - visao de produto, stack, arquitetura e fronteiras.
- `docs/02-mapa-de-codigo.md` - mapa de modulos e responsabilidades por arquivo.
- `docs/03-fluxos-funcionais.md` - fluxos de autenticacao, catalogo, checkout e perfil.
- `docs/04-operacao-e-runbook.md` - setup, execucao, qualidade, troubleshooting e runbook.

## Contexto rapido (recuperacao em 5 minutos)

1. Leia `lib/main.dart` e `lib/app.dart` para entender bootstrap, tema e auth gate.
2. Leia `lib/features/home/home_page.dart` para entender navegacao (Loja, Compras, Admin, Perfil).
3. Leia `lib/features/products/product_repository.dart` para o fluxo de dados de produtos (JsonBin).
4. Leia `lib/features/products/products_section.dart` e `lib/features/home/storefront_section.dart` para uso de produtos na UI.
5. Leia `lib/features/auth/register_page.dart` e o bloco de perfil em `home_page.dart` para dados de usuario (Firestore).

## Arquitetura funcional atual

### 1) Inicializacao e sessao

- `main` inicializa Firebase (`Firebase.initializeApp`) e sobe `AuroraApp`.
- `_AuthGate` em `lib/app.dart` observa `FirebaseAuth.instance.authStateChanges()`.
- Usuario autenticado vai para `HomePage`; nao autenticado fica em `LandingPage`.

### 2) Navegacao principal

`HomePage` possui Drawer com 4 secoes:
- **Loja**: `StorefrontSection` (catalogo + compra).
- **Minhas Compras**: `OrdersSection` (historico via estado local).
- **Gerenciar Inventario**: `ProductsSection` (CRUD de produtos).
- **Meu Perfil**: bottom sheet para atualizar dados e senha.

### 3) Produtos (fonte de verdade: JsonBin)

- Repositorio: `lib/features/products/product_repository.dart`.
- Operacoes: `listProducts`, `createProduct`, `updateProduct`, `deleteProduct`.
- Transporte: HTTP GET/PUT em JsonBin.
- Mapeamento do registro JsonBin:
  - `id`
  - `nome`
  - `marca`
  - `descricao`
  - `preco`
  - `imagem`

Importante:
- `AURORA_JSONBIN_MASTER_KEY` e obrigatoria para listar e alterar produtos.
- `AURORA_JSONBIN_ID` e opcional (ha default no codigo), mas recomendada via `--dart-define`.

### 4) Usuarios (Firebase Auth + Firestore)

- Cadastro: cria usuario no Auth e documento em `usuarios/{uid}` no Firestore.
- Perfil: leitura/escrita em `usuarios/{uid}`.
- Alteracao de senha: reautenticacao + `updatePassword` no Firebase Auth.

### 5) Carrinho e pedidos

- Estado em memoria com `Provider` (`CartProvider`).
- Checkout e simulacao local (sem backend de pedidos persistente).

## Estrutura de arquivos (superficies chave)

| Area | Arquivo principal | Responsabilidade |
|------|-------------------|------------------|
| Bootstrap | `lib/main.dart` | Inicializacao Firebase e start do app |
| App shell | `lib/app.dart` | Theme, providers e auth gate |
| Home | `lib/features/home/home_page.dart` | Drawer, secoes, perfil |
| Loja | `lib/features/home/storefront_section.dart` | Grid de produtos e add ao carrinho |
| Admin produtos | `lib/features/products/products_section.dart` | CRUD completo de catalogo |
| Form produto | `lib/features/products/product_form_sheet.dart` | Validacao e payload de produto |
| Repo produto | `lib/features/products/product_repository.dart` | Integracao JsonBin |
| Modelo produto | `lib/features/products/product.dart` | Parse Firestore/JsonBin |
| Cadastro | `lib/features/auth/register_page.dart` | Auth + gravacao inicial no Firestore |
| Compras | `lib/features/orders/orders_section.dart` | Exibicao de pedidos locais |

## Execucao local

```bash
flutter pub get
flutter run -d chrome
```

## Execucao com JsonBin (recomendado)

Com arquivo local de secrets:

```bash
flutter run -d chrome --dart-define-from-file=secrets.local.json
```

Exemplo de `secrets.local.json` (nao versionar):

```json
{
  "AURORA_JSONBIN_ID": "SEU_BIN_ID",
  "AURORA_JSONBIN_MASTER_KEY": "SUA_MASTER_KEY"
}
```

Tambem funciona por linha de comando:

```bash
flutter run -d chrome --dart-define=AURORA_JSONBIN_ID=SEU_BIN_ID --dart-define=AURORA_JSONBIN_MASTER_KEY=SUA_MASTER_KEY
```

## VS Code

Ja existe configuracao pronta em `.vscode/launch.json`:
- `AuroraHub (Chrome + JsonBin)`

Ela executa com `--dart-define-from-file=secrets.local.json`.

## Erros comuns

- **"Defina AURORA_JSONBIN_MASTER_KEY..."**
  - Execucao sem `--dart-define`/`--dart-define-from-file` na sessao atual.
- **PowerShell corta a master key que comeca com `$`**
  - Sempre use aspas ou prefira `--dart-define-from-file`.
- **"No supported devices found with name or id matching 'windows'"**
  - Execute em `chrome` ou habilite toolchain desktop Windows antes.

## Qualidade (comandos do projeto)

```bash
dart format lib test
flutter analyze --no-pub
flutter test --no-pub
flutter build web --no-pub
```
