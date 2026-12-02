# Fluxo de navegação real do PausaAtiva

Issue: [#14](https://github.com/yagostn/PausaAtiva/issues/14). Este documento descreve o caminho que o aplicativo faz hoje, tela por tela, para que alguém de fora do código chegue nas mesmas telas no emulador.

## Diagrama

```mermaid
flowchart TD
    A[Abertura: PausaAtiva / Pausas da sua jornada] --> B{Tem sessão?}
    B -- não --> L[Login]
    L -- Criar conta --> C[Cadastro com aceite dos termos]
    L -- Esqueceu? --> R[Recuperar senha: envia o link]
    C -- conta nova --> J[Configuração inicial da jornada]
    L -- conta existente --> T
    B -- sim --> T
    J -- Continuar --> T

    subgraph Abas
      T[Timer]
      AL[Alongar]
      LE[Lembretes]
      RE[Relatório]
    end

    T -- Iniciar / Pausar / Retomar / Encerrar --> T
    T -- Testar lembrete em 10 s --> N[Notificação local]
    T -- ícone de perfil --> P[Perfil]
    N -- Alongar --> S[Sequência: 1 de 4]
    N -- Adiar 10 min --> N2[Um novo aviso em 10 min]
    N -- Dispensar --> T
    AL -- Iniciar sequência --> S
    S -- Próximo / Pular etapa --> S
    S -- Concluir pausa --> H[(Histórico local e Firestore)]
    RE -- Ver histórico de pausas --> HI[Histórico: Hoje, Ontem, dias anteriores]
    RE -- Exportar PDF --> PDF[Compartilhamento do sistema]
    P -- Intervalos e lembretes --> LE
    P -- Sair --> L
    P -- Excluir conta --> L
```

## Passo a passo

1. **Abertura.** Nome do app e a frase "Pausas da sua jornada", por menos de um segundo.
2. **Login ou cadastro.** Sem sessão, abre o Login com e-mail, senha, "Esqueceu?", "Criar conta" e a frase "Não monitoramos seu computador". O primeiro login precisa de internet; depois, a sessão fica no aparelho.
3. **Cadastro.** Nome ("Como podemos te chamar?"), e-mail, senha e o aceite dos termos e da privacidade. Sem o aceite, o botão não segue.
4. **Recuperar senha.** Pede o e-mail e envia o link de redefinição do Firebase. Não há tela de trocar senha no app.
5. **Primeira configuração.** Conta nova abre a aba Lembretes com o botão Continuar: intervalo (30, 45, 60 ou 90 min), duração da pausa (1, 2 ou 3 min), tipo de aviso (silencioso por padrão), expediente e dias ativos. Tocar no chip já grava.
6. **Timer.** Contagem grande, estado em texto (Pronto para iniciar, Em andamento, Pausado), horário da próxima pausa, pausa recomendada e uma dica de postura.
   - **Pausar e retomar** preservam o restante.
   - **Encerrar** abandona a contagem sem gravar pausa.
   - Fechar e abrir o app não zera a contagem.
7. **Notificação.** No horário da pausa, dentro do expediente e dos dias ativos, sai um aviso local, mesmo sem internet. "Testar lembrete em 10 s" dispara um aviso de teste.
   - **Alongar** abre a sequência.
   - **Adiar 10 min** agenda um único aviso novo; ele não tem Adiar de novo.
   - **Dispensar** fecha o aviso; o próximo é o horário seguinte da rotina.
   - Nenhum dos três grava pausa.
8. **Alongar.** Quatro movimentos sentados, com "1 de 4" e countdown por passo. Próximo e Pular etapa só avançam. **Concluir pausa**, no meio ou no fim, registra a pausa com a duração real e o rótulo "Alongamento".
9. **Histórico.** No Relatório, "Ver histórico de pausas" mostra as pausas concluídas em Hoje, Ontem e dias anteriores. Sem editar e sem apagar.
10. **Relatório.** Pausas e tempo total da semana, barras de segunda a domingo, meta opcional e Exportar PDF, que abre o compartilhamento do sistema.
11. **Perfil.** Pelo ícone no Timer: nome, e-mail, atalho para Intervalos e lembretes, privacidade, Sair e Excluir conta (pede a senha e apaga conta, configuração e histórico).

## O que o protótipo desenhou e o app não faz, de propósito

| No protótipo | No app | Motivo |
|---|---|---|
| "Postura 92%" e "3 de 6" na home | Não existe | Estudo de caso (2.3): quem passa atrás da cadeira não lê placar |
| Sequência de dias, horas alongando e troféu | Não existe | Gamificação fica para depois (estudo de caso) |
| Cartão "Relatório anônimo para o RH" | Não existe | Caminho A aprovado na #1 |
| Login com Apple | Não existe | A versão 1 é Android |
| Login com Google | Não existe | A #6 deixou como opcional, depois de e-mail e senha |
| "Sincronizar só no Wi-Fi" | Não existe | Refinamento da #54; o requisito é sincronizar quando houver conexão |
| Respiração guiada e descanso ocular | Não existe | Citados só como exemplo de lista no protótipo |
