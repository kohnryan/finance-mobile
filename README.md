FINANCE â€“ Aplicativo Inteligente de Controle Financeiro



Sobre o projeto



O FINANCE Ã© um aplicativo de controle financeiro pessoal desenvolvido com o objetivo de auxiliar estudantes universitÃ¡rios na organizaÃ§Ã£o de suas finanÃ§as.



A aplicaÃ§Ã£o permite registrar receitas e despesas, acompanhar o saldo disponÃ­vel, organizar gastos por categorias e estabelecer limites de planejamento financeiro.



O projeto busca oferecer uma interface simples, intuitiva e acessÃ­vel, facilitando o acompanhamento da vida financeira dos estudantes.



Funcionalidades



Cadastro de usuÃ¡rios.



Login e autenticaÃ§Ã£o com JWT.



Dashboard com resumo financeiro.



Cadastro, ediÃ§Ã£o e exclusÃ£o de lanÃ§amentos.



ClassificaÃ§Ã£o de receitas e despesas por categoria.



Planejamento de limites mensais por categoria.



RelatÃ³rios financeiros com grÃ¡ficos.



Perfil do usuÃ¡rio.



Encerramento de sessÃ£o.



Tecnologias utilizadas



Flutter



Dart



Material Design



API REST



Spring Boot



Java 21



PostgreSQL



JWT (JSON Web Token)



Estrutura do aplicativo



lib/

â”œâ”€â”€ login\_page.dart

â”œâ”€â”€ main.dart

â”œâ”€â”€ screens/

â”‚   â”œâ”€â”€ cadastro\_page.dart

â”‚   â”œâ”€â”€ dashboard\_page.dart

â”‚   â”œâ”€â”€ lancamentos\_page.dart

â”‚   â”œâ”€â”€ perfil\_page.dart

â”‚   â”œâ”€â”€ planejamento\_page.dart

â”‚   â””â”€â”€ relatorios\_page.dart

â”œâ”€â”€ services/

â”‚   â””â”€â”€ api\_service.dart

â””â”€â”€ widgets/

&#x20;   â”œâ”€â”€ card\_resumo.dart

&#x20;   â”œâ”€â”€ card\_saldo.dart

&#x20;   â””â”€â”€ menu\_inferior.dart



ExecuÃ§Ã£o do aplicativo



Requisitos



Flutter SDK instalado.



Dart SDK.



Visual Studio Code ou outra IDE compatÃ­vel.



Backend FINANCE em execuÃ§Ã£o.



Passos



Acesse a pasta do projeto.



Instale as dependÃªncias:



flutter pub get



Execute a anÃ¡lise do cÃ³digo:



flutter analyze



Execute os testes:



flutter test



Inicie o aplicativo no navegador:



flutter run -d chrome



Backend



O aplicativo se comunica com uma API REST desenvolvida em Spring Boot.



EndereÃ§o local utilizado durante o desenvolvimento:



http://localhost:8080/api



O backend utiliza PostgreSQL para armazenamento dos dados e JWT para autenticaÃ§Ã£o.



Identidade visual



O aplicativo utiliza uma interface com fundo preto, cartÃµes em tons de cinza escuro, textos brancos e detalhes amarelos.



Objetivo acadÃªmico



Este projeto foi desenvolvido como parte do curso de AnÃ¡lise e Desenvolvimento de Sistemas da Universidade Luterana do Brasil (ULBRA).



FINANCE â€“ Controle financeiro simples e inteligente.
