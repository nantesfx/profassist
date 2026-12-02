# ProfAssist

Aplicativo mobile em **Flutter** de apoio à rotina do professor.
Projeto semestral – Programação para Dispositivos Móveis (USCS).

## Funcionalidades
| Área | O que faz | Dados |
|------|-----------|-------|
| **Início** | Painel com resumo (turmas, alunos, lembretes pendentes) e atalhos | Local |
| **Turmas** | Cadastro de turmas e alunos, **chamada diária** com frequência em %, **diário de classe** por data, relatório de frequência copiável e **modelos de comunicado para os pais** | Local (SharedPreferences) |
| **Lembretes** | Provas, entregas, planejamento e reuniões, com filtro, conclusão e desfazer ao excluir | Local (SharedPreferences) |
| **Escolas** | Cadastra escola e preenche o endereço pelo CEP | API [ViaCEP](https://viacep.com.br) |
| **Calendário letivo** | Feriados nacionais do ano, com destaque do próximo | API [BrasilAPI](https://brasilapi.com.br) |
| **Sugestões de leitura** | Busca livros por tema/disciplina e guarda favoritos em "Meus materiais" | API [Open Library](https://openlibrary.org/developers/api) |

Os dados do professor ficam salvos no aparelho e continuam ao fechar o app.

## Como executar
```bash
flutter create . --project-name profassist --platforms=android,ios,web
flutter pub get
flutter run
```
> Mantenha o projeto e o SDK do Flutter em pastas **sem acentos ou espaços** (ex.: `C:\dev`, `C:\src\flutter`).

## Estrutura
```
lib/
  main.dart            # tema e inicialização
  models.dart          # Turma, Lembrete, Escola
  state/app_state.dart # estado global + persistência
  services/            # acesso às APIs
  screens/             # telas
  widgets.dart         # componentes visuais reutilizáveis
```

## Justificativa
Tema escolhido com base em pesquisa de campo com profissionais de educação.
Questionário, planilha de tabulação e vídeo de demonstração em `pesquisa/`.

## Integrantes
- Erick Teixeira
- Fabricio Bucardi
- Fernando Domingues
- Kauã Nantes
- Murilo Mandelli

