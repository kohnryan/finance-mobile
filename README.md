# FINANCE – Aplicativo Inteligente de Controle Financeiro

## Sobre o projeto

O FINANCE é um aplicativo de controle financeiro pessoal desenvolvido com o objetivo de auxiliar estudantes universitários na organização de suas finanças.

A aplicação permite registrar receitas e despesas, acompanhar o saldo disponível, organizar gastos por categorias e estabelecer limites de planejamento financeiro.

O projeto busca oferecer uma interface simples, intuitiva e acessível, facilitando o acompanhamento da vida financeira dos estudantes.

## Funcionalidades

- Cadastro de usuários.
- Login e autenticação com JWT.
- Dashboard com resumo financeiro.
- Cadastro, edição e exclusão de lançamentos.
- Classificação de receitas e despesas por categoria.
- Planejamento de limites mensais por categoria.
- Relatórios financeiros com gráficos.
- Perfil do usuário.
- Encerramento de sessão.

## Tecnologias utilizadas

- Flutter
- Dart
- Material Design
- API REST
- Spring Boot
- Java 21
- PostgreSQL
- JWT (JSON Web Token)

## Estrutura do aplicativo

```text
lib/
├── login_page.dart
├── main.dart
├── screens/
│   ├── cadastro_page.dart
│   ├── dashboard_page.dart
│   ├── lancamentos_page.dart
│   ├── perfil_page.dart
│   ├── planejamento_page.dart
│   └── relatorios_page.dart
├── services/
│   └── api_service.dart
└── widgets/
    ├── card_resumo.dart
    ├── card_saldo.dart
    └── menu_inferior.dart
```

## Execução do aplicativo

### Requisitos

- Flutter SDK instalado.
- Dart SDK.
- Visual Studio Code ou outra IDE compatível.
- Backend FINANCE em execução.

### Passos

Acesse a pasta do projeto.

Instale as dependências:

```powershell
flutter pub get
```

Execute a análise do código:

```powershell
flutter analyze
```

Execute os testes:

```powershell
flutter test
```

Inicie o aplicativo no navegador:

```powershell
flutter run -d chrome
```

## Backend

O aplicativo se comunica com uma API REST desenvolvida em Spring Boot.

Endereço local utilizado durante o desenvolvimento:

`http://localhost:8080/api`

O backend utiliza PostgreSQL para armazenamento dos dados e JWT para autenticação.

Repositório do backend:

https://github.com/kohnryan/finance-api

## Identidade visual

O aplicativo utiliza uma interface com fundo preto, cartões em tons de cinza escuro, textos brancos e detalhes amarelos.

## Objetivo acadêmico

Este projeto foi desenvolvido como parte do curso de Análise e Desenvolvimento de Sistemas da Universidade Luterana do Brasil (ULBRA).

**FINANCE – Controle financeiro simples e inteligente.**
