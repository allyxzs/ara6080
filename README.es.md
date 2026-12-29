# Curador de Trabajo e Ingresos en la Ciudad · ARA 6080

![demo](assets/demo.gif)

[English](README.md) · [Português](README.pt-BR.md) · [Español](README.es.md)

[![CI](https://github.com/allyxzs/ara6080/actions/workflows/ci.yml/badge.svg)](https://github.com/allyxzs/ara6080/actions/workflows/ci.yml)

<img src="assets/logo.svg" width="84" align="right" alt="Curador de Trabajo e Ingresos en la Ciudad logo">

**Calculadora de ingresos y gastos del mes urbano.** Crystal, local-first, trilingual (EN/PT/ES).

## Qué hace

Calculadora de ingresos y gastos del mes urbano. La demo es offline y determinista: misma entrada, misma salida, siempre.

- Separa lo fijo de lo variable antes de juzgar el mes: alquiler y pase son geografía, el gasto semanal es donde viven las decisiones.
- Prueba los escenarios ajustado e intensivo antes del pago, no después — la calculadora es un ensayo, no un veredicto.
- El progreso es información, no presión: una semana más lenta es un dato para el plan, y la vida real marca el ritmo antes que cualquier plazo.
- Todo queda en este dispositivo: exporta una copia JSON local bajo tu control; nada sobre ti se envía a ningún lugar.

![Screenshot](assets/print.png)

## Cómo ejecutarlo

Necesitas [Crystal](https://crystal-lang.org/install/) 1.10+ (sin shards, solo stdlib).

```sh
make demo     # deterministic demo
make serve    # web UI + API
make check    # format, specs, demo, chart diff, build
```

Luego abre <http://127.0.0.1:60800> — EN por defecto, PT/ES en el selector (preferencia guardada).

## Ejemplo real (demo determinista)

Entradas (ver `exemplo/entrada.json`):

- **Ingresos mensuales (todas las fuentes)** = `3200.0`
- **Costos fijos del mes (alquiler, cuentas, pase)** = `1450.0`
- **Gasto variable por semana (comida, viajes, extras)** = `260.0`
- **Semanas en el mes** = `4.0`

Salidas:

- **Queda tras los costos fijos**: `1750.0`
- **Gasto variable en el mes**: `1040.0`
- **Queda a fin de mes**: `710.0`
- **Queda a fin de mes (%)**: `22.19`

```console
$ ./bin/ara6080 demo
Curador de Trabajo e Ingresos en la Ciudad
{"agent": "ara6080", "name": "City Work & Income Curator", "inputs": [3200.0, 1450.0, 260.0, 4.0], "result": [1750.0, 1040.0, 710.0, 22.19]}
$ ./bin/ara6080 calculate 3200.0 1450.0 260.0 4.0 1
```

![Cifra principal por variante](assets/grafico.svg)

## API

| Route | Description |
|---|---|
| `GET /` | Trilingual web UI |
| `GET /api/health` | `{"ok":true,"agent":"ara6080","port":60800}` |
| `GET /api/demo` | Deterministic demo as JSON |
| `POST /api/calculate` | `{"a":..,"b":..,"c":..,"d":..,"variant":1}` → result JSON |

## Arquitectura

Programa Crystal único: núcleo de cálculo puro, CLI y `HTTP::Server` de la stdlib ligado solo a `127.0.0.1`. La página trilingüe (EN por defecto, PT, ES, preferencia guardada en `localStorage`) va incrustada en el binario; la misma fórmula corre en el navegador, la CLI y `POST /api/calculate`, y los specs fijan los tres a los mismos números. Ruta desconocida responde JSON 404, método incorrecto en ruta conocida JSON 405, entrada inválida JSON 400.

## Privacidad

Local y privado: sin cuenta, sin nube, sin telemetría, sin peticiones externas. Tus datos nunca salen de esta máquina; exportar e importar son archivos JSON locales bajo tu control.

## Límites honestos

Herramienta educativa y local: sin cuentas, sin rastreo, y ningún dato de ingresos o búsqueda de empleo sale de este dispositivo. No garantiza empleo ni ingresos y no es asesoría financiera personalizada; las cifras son tus propias estimaciones. Prueba los escenarios ajustado e intensivo antes del pago, no después — la calculadora es un ensayo, no un veredicto.

## Pruebas

`make check` corre `crystal tool format --check`, `crystal spec` (matemática del núcleo con caso verificado a mano, factor de variante, validación, límites educativos en los tres idiomas, export/import local, página trilingüe, ejemplo de accesibilidad - enlace de salto, foco visible, aria-live, movimiento reducido, texto alternativo - READMEs enlazados, gráfico determinista), la demo, diff del gráfico y build limpio.

## Licencia

MIT © 2026 allyxzs. Parte de la familia ARA (60xx · Barrio, Ciudad y Vida Urbana).
