# ADR-0031 — Instalador para Windows: outro toolkit de interface, com exceção ao "sem pip install"

- **Status:** Aceito como direção futura. **Não implementado agora** — fica para depois do MVP (M10), por falta de tempo nesta sessão (28/11/2026, antes das 23h).
- **Data:** 28/11/2026
- **Decisor:** o autor. Motivo trazido por ele: a máquina onde o instalador Windows provavelmente vai rodar primeiro é a do **orientador** do TCC, não a do pai do autor. Decisão: "a portabilidade do app é mais importante que as restrições" atuais.

## Contexto

O CLAUDE.md (seção 12, M10) já registrava o instalador Windows como decisão em aberto, com três caminhos: A) GTK 3 + GStreamer empacotados com MSYS2/gvsbuild (mesmo código), B) outro toolkit de interface, reescrevendo `ui/`, C) isolar só o que é específico de Linux. A IA apresentou uma tabela comparando A e B (esforço de código, tamanho do instalador, aparência nativa, acessibilidade, risco de regressão, licença, prazo). O autor escolheu B, sabendo que isso reescreve a `ui/` inteira.

A restrição 3 do CLAUDE.md ("sem dependências novas sem ADR", "só apt", "nada de `pip install` em tempo de execução") foi pensada para o MVP em Linux Mint, a máquina do pai do autor. Um toolkit multiplataforma (ex. Qt/PySide) não vem do apt do Windows — Windows não tem apt — e sim de pacotes PyPI (`pip`) ou de um instalador próprio do toolkit.

## Alternativas

1. **Manter GTK 3 + GStreamer e só mudar o empacotamento (opção A).** Menor esforço e risco, mas a interface no Windows não segue o visual nativo e a acessibilidade (leitor de tela) é mais frágil lá. Rejeitada pelo autor em favor de B.
2. **Trocar a interface por outro toolkit multiplataforma, ex. Qt/PySide (opção B — escolhida).** Reescreve `ui/`, mas dá aparência nativa no Windows e integra melhor com o UI Automation do Windows (acessibilidade). `core/player.py` continua em GStreamer, que tem build oficial para Windows independente do GTK.
3. **Isolar só o código específico de Linux (opção C).** Não resolve por si só o problema de empacotar GTK3/GStreamer no Windows; seria um passo dentro de A ou B, não substitui a escolha do toolkit.

## Decisão

1. **Instalador Windows: opção B.** Quando a implementação começar (pós-MVP, depois do M9), a `ui/` é reescrita num toolkit multiplataforma (candidato: Qt via PySide6, por ser LGPL e compatível com GPL v3). `core/` (sem GTK) e `core/player.py` (GStreamer) continuam os mesmos; GStreamer tem distribuição oficial para Windows, então não é a parte que muda.
2. **Exceção à restrição 3, só para esta frente:** a stack de UI do instalador Windows pode vir de pacotes PyPI (`pip`), empacotados dentro do instalador (como qualquer instalador Windows já embute suas dependências) — **não é `pip install` em tempo de execução pelo usuário final**, e sim uma dependência de build/empacotamento, documentada aqui. **A restrição 3 continua valendo inteira para o MVP em Linux Mint** (único alvo até o M9): nada de `pip install`, só apt.
3. **Sem data definida.** Fica registrado em `docs/pendencias.md` para retomar depois do MVP, junto do M10.

## Consequências

- Quando a implementação começar, abrir um novo ADR para a escolha exata do toolkit (ex. PySide6 vs. outro), confirmar a licença (LGPL) e atualizar a tabela de dependências da seção 6 e o roteiro M10 do CLAUDE.md.
- Até lá, nenhuma linha de código muda: este ADR só registra a decisão e a exceção, para não se perder entre sessões.
- Risco assumido conscientemente: dobrar a manutenção da UI (duas implementações, ou abandonar GTK) e atrasar potencialmente outros marcos se for adiantado demais — por isso fica depois do M9.
- A meta de 20 MB instalado (seção 10) não vale para o instalador Windows; precisa de meta própria quando a implementação começar.
