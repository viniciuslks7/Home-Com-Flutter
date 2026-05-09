# Aurora Hub - Mapa de Codigo

## 1. Entry points e bootstrap

| Arquivo | Papel |
|---|---|
| `lib/main.dart` | Inicializa binding, Firebase e sobe `AuroraApp`. |
| `lib/app.dart` | Define tema, providers globais e auth gate (`_AuthGate`). |
| `lib/firebase_options.dart` | Opcoes Firebase por plataforma (web configurado). |

## 2. Core compartilhado

| Arquivo | Papel |
|---|---|
| `lib/core/theme/app_theme.dart` | Tema light/dark e componentes visuais base. |
| `lib/core/theme/glassmorphism.dart` | Container reutilizavel com efeito glass. |
| `lib/core/utils/form_utils.dart` | Regex/sanitizacao/formatter de formularios. |

## 3. Modulo de autenticacao

| Arquivo | Papel |
|---|---|
| `lib/features/auth/landing_page.dart` | Tela inicial com CTA de entrar/cadastrar. |
| `lib/features/auth/login_page.dart` | Login por email/senha no Firebase Auth. |
| `lib/features/auth/register_page.dart` | Cadastro Auth + gravacao de perfil em Firestore. |

## 4. Modulo home e navegacao

| Arquivo | Papel |
|---|---|
| `lib/features/home/home_page.dart` | Drawer principal, troca de secoes e perfil. |
| `lib/features/home/storefront_section.dart` | Grid de produtos na loja + adicao ao carrinho. |

## 5. Modulo de produtos

| Arquivo | Papel |
|---|---|
| `lib/features/products/product.dart` | Modelo de dominio e parse Firestore/MockAPI. |
| `lib/features/products/product_repository.dart` | Integracao HTTP com MockAPI (listar/criar/editar/excluir). |
| `lib/features/products/products_section.dart` | Tela admin com CRUD e operacoes de catalogo. |
| `lib/features/products/product_form_sheet.dart` | Formulario de produto e validacoes de payload. |

## 6. Modulo de compras

| Arquivo | Papel |
|---|---|
| `lib/features/cart/cart_provider.dart` | Estado de carrinho e pedidos (mock em memoria). |
| `lib/features/cart/checkout_sheet.dart` | Fluxo de pagamento simulado e fechamento de pedido. |
| `lib/features/orders/orders_section.dart` | Listagem de pedidos finalizados pelo carrinho. |

## 7. Testes e qualidade

| Arquivo | Papel |
|---|---|
| `test/widget_test.dart` | Smoke tests de navegacao inicial (Landing -> Entrar/Cadastrar). |
| `analysis_options.yaml` | Lints do projeto (`flutter_lints`). |

## 8. Integracoes e contratos tecnicos

### MockAPI
- Endpoint de leitura: `GET /v3/b/{BIN_ID}/latest`
- Endpoint de escrita: `PUT /v3/b/{BIN_ID}`
- Header obrigatorio: `X-Master-Key`

### Firestore
- Colecao de usuario: `usuarios/{uid}`
- Regras restringem escrita ao proprio UID autenticado

### Storage
- Leitura publica em `/produtos/**`
- Escrita permitida somente para usuario autenticado
