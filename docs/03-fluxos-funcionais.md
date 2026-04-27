# Aurora Hub - Fluxos Funcionais

## 1. Fluxo de autenticacao

1. Usuario abre app e cai no `_AuthGate` (`lib/app.dart`).
2. Se `authStateChanges` tiver sessao:
   - entra direto em `HomePage`.
3. Se nao tiver sessao:
   - entra em `LandingPage`.
4. Em `LandingPage`:
   - `Entrar` abre `LoginPage`.
   - `Cadastrar` abre `RegisterPage`.

### Cadastro (`RegisterPage`)
1. Valida nome/telefone/email/senha.
2. Cria conta em Firebase Auth.
3. Atualiza displayName do usuario.
4. Grava documento em `usuarios/{uid}` no Firestore.
5. Encerra sessao para forcar login explicito.

### Login (`LoginPage`)
1. Valida email/senha.
2. Autentica em Firebase Auth.
3. Navega para `HomePage` removendo rotas anteriores.

## 2. Fluxo de catalogo e CRUD (JsonBin)

### Leitura de catalogo
1. `StorefrontSection` e `ProductsSection` chamam `ProductRepository.listProducts()`.
2. Repositorio valida `AURORA_JSONBIN_MASTER_KEY`.
3. Faz `GET` no JsonBin.
4. Converte payload para `Product.fromJsonRecord`.

### Criacao de produto
1. Usuario abre formulario (`showProductFormSheet`).
2. UI valida campos obrigatorios e preco > 0.
3. `createProduct` le registros atuais.
4. Adiciona novo item e faz `PUT` no JsonBin.

### Edicao de produto
1. UI abre formulario com dados iniciais.
2. `updateProduct` localiza item por `id`.
3. Substitui registro e faz `PUT`.

### Exclusao de produto
1. UI confirma exclusao.
2. `deleteProduct` remove item por `id`.
3. Regrava bin via `PUT`.

## 3. Fluxo de loja e carrinho

1. `StorefrontSection` renderiza grid de produtos.
2. `CartProvider.addItem` adiciona/incrementa item.
3. `CheckoutSheet` exibe itens, total e parcelas simuladas.
4. `finalizeCheckout` cria `Order` em memoria e limpa carrinho.
5. `OrdersSection` mostra historico com status e previsao.

## 4. Fluxo de perfil de usuario

1. Em `HomePage`, usuario abre `Meu Perfil` (bottom sheet).
2. Tela observa `usuarios/{uid}` com `StreamBuilder`.
3. Salvar perfil:
   - grava `nome`, `telefone`, `email`, `atualizadoEm` no Firestore.
   - sincroniza displayName no Auth quando necessario.
4. Alterar senha:
   - reautentica com credencial atual.
   - chama `updatePassword`.

## 5. Fluxos de erro relevantes

- Falta de chave JsonBin -> `StateError` com mensagem orientativa.
- HTTP nao 2xx no JsonBin -> erro de falha de leitura/escrita.
- Erro de parse no payload -> `FormatException`.
- Erros de Firebase Auth/Firestore -> feedback em SnackBar.

## 6. Limites funcionais conhecidos

- Pedidos nao sao persistidos em backend.
- Catalogo depende da disponibilidade do JsonBin.
- `firebase_options.dart` atual contempla web; outras plataformas exigem `flutterfire configure`.
