# Curador de Trabalho e Renda na Cidade · ARA 6080

![demo](assets/demo.gif)

[English](README.md) · [Português](README.pt-BR.md) · [Español](README.es.md)

[![CI](https://github.com/allyxzs/ara6080/actions/workflows/ci.yml/badge.svg)](https://github.com/allyxzs/ara6080/actions/workflows/ci.yml)

<img src="assets/logo.svg" width="84" align="right" alt="Curador de Trabalho e Renda na Cidade logo">

**Calculadora de renda e gastos do mês urbano.** Crystal, local-first, trilingual (EN/PT/ES).

## O que faz

Calculadora de renda e gastos do mês urbano. A demo é offline e determinística: mesma entrada, mesma saída, sempre.

- Separe fixo de variável antes de julgar o mês: aluguel e passe são geografia, o gasto semanal é onde as escolhas moram.
- Rode os cenários apertado e intensivo antes do pagamento, não depois — a calculadora é ensaio, não veredito.
- Progresso é informação, não pressão: uma semana mais lenta é dado para o plano, e a vida real dita o ritmo antes de qualquer prazo.
- Tudo fica neste aparelho: exporte um backup JSON local sob seu controle; nada sobre você é enviado a lugar nenhum.

![Screenshot](assets/print.png)

## Como rodar

Você precisa de [Crystal](https://crystal-lang.org/install/) 1.10+ (sem shards, só stdlib).

```sh
make demo     # deterministic demo
make serve    # web UI + API
make check    # format, specs, demo, chart diff, build
```

Depois abra <http://127.0.0.1:60800> — EN por padrão, PT/ES no seletor (preferência salva).

## Exemplo real (demo determinística)

Entradas (veja `exemplo/entrada.json`):

- **Renda mensal (todas as fontes)** = `3200.0`
- **Custos fixos do mês (aluguel, contas, passe)** = `1450.0`
- **Gasto variável por semana (comida, corridas, extras)** = `260.0`
- **Semanas no mês** = `4.0`

Saídas:

- **Sobra após os custos fixos**: `1750.0`
- **Gasto variável no mês**: `1040.0`
- **Sobra no fim do mês**: `710.0`
- **Sobra no fim do mês (%)**: `22.19`

```console
$ ./bin/ara6080 demo
Curador de Trabalho e Renda na Cidade
{"agent": "ara6080", "name": "City Work & Income Curator", "inputs": [3200.0, 1450.0, 260.0, 4.0], "result": [1750.0, 1040.0, 710.0, 22.19]}
$ ./bin/ara6080 calculate 3200.0 1450.0 260.0 4.0 1
```

![Número principal por variante](assets/grafico.svg)

## API

| Route | Description |
|---|---|
| `GET /` | Trilingual web UI |
| `GET /api/health` | `{"ok":true,"agent":"ara6080","port":60800}` |
| `GET /api/demo` | Deterministic demo as JSON |
| `POST /api/calculate` | `{"a":..,"b":..,"c":..,"d":..,"variant":1}` → result JSON |

## Arquitetura

Programa Crystal único: núcleo de cálculo puro, CLI e `HTTP::Server` da stdlib ligado só em `127.0.0.1`. A página trilíngue (EN padrão, PT, ES, preferência salva em `localStorage`) vai embutida no binário; a mesma fórmula roda no navegador, na CLI e em `POST /api/calculate`, e os specs prendem os três aos mesmos números. Rota desconhecida responde JSON 404, método errado em rota conhecida JSON 405, entrada inválida JSON 400.

## Privacidade

Local e privado: sem conta, sem nuvem, sem telemetria, sem requisições externas. Seus dados nunca saem desta máquina; exportar e importar são arquivos JSON locais sob seu controle.

## Limites honestos

Ferramenta educativa e local: sem contas, sem rastreamento, e nenhum dado de renda ou de busca de trabalho sai deste aparelho. Não garante emprego nem renda e não é recomendação financeira personalizada; os números são suas próprias estimativas. Rode os cenários apertado e intensivo antes do pagamento, não depois — a calculadora é ensaio, não veredito.

## Testes

`make check` roda `crystal tool format --check`, `crystal spec` (matemática do núcleo com caso conferido à mão, fator de variante, validação, limites educativos nos três idiomas, export/import local, página trilíngue, exemplo de acessibilidade - link de pular, foco visível, aria-live, movimento reduzido, texto alternativo - READMEs linkados, gráfico determinístico), a demo, diff do gráfico e build limpo.

## Licença

MIT © 2026 allyxzs. Parte da família ARA (60xx · Bairro, Cidade & Vida Urbana).
