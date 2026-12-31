# Wrapper no oficial de Warframe para macOS

Juega la versión de Windows de Warframe en una Mac con Apple Silicon, gratis, usando
un motor de Wine compilado del código abierto de CrossOver de CodeWeavers.

> **No oficial.** Este proyecto no está afiliado a, respaldado ni soportado por
> Digital Extremes. Warframe es una marca registrada de Digital Extremes Ltd. Correr
> el juego con Wine no tiene soporte oficial; úsalo bajo tu propio riesgo.

[Read in English](README.md)

![El launcher de Warframe corriendo en macOS con el wrapper](docs/images/launcher.png)

*El launcher de Windows corriendo en una Mac mini M4. Arte © Digital Extremes.*

## Instalar

Abre **Terminal** (Cmd+Espacio, escribe "Terminal"), pega esta línea y dale Enter:

```bash
/bin/bash -c "$(curl -fsSL https://github.com/jgptrd/warframe-macos-wrapper/releases/latest/download/Start.Warframe.Setup.command)"
```

Todo lo demás pasa en diálogos normales de macOS (nombre, gráficos, contador de
FPS): el asistente baja los scripts del proyecto (verificados por checksum), te
manda a warframe.com a descargar tú mismo el instalador oficial, y construye
**Warframe.app**. Al abrirla, el launcher oficial descarga el juego (~40 GB).
Cerca del final macOS pide tu contraseña una vez, para permitir el multijugador en
el firewall (cancelar solo omite ese paso).

**¿Prefieres un archivo de doble clic?** Descarga `Start-Warframe-Setup.zip` del
[último release](https://github.com/jgptrd/warframe-macos-wrapper/releases/latest),
ábrelo y haz doble clic en `Start Warframe Setup.command`. macOS lo bloquea la
primera vez (no está notarizado por Apple): ve a **Ajustes del Sistema →
Privacidad y seguridad**, baja hasta el aviso, pulsa **Abrir igualmente** y vuelve
a hacer doble clic.

Necesitas: una Mac Apple Silicon (M1 o más nueva), macOS 14.6+, unos 60 GB libres y
Rosetta 2 (`softwareupdate --install-rosetta --agree-to-license`).

## Qué hace

Warframe no tiene cliente nativo de macOS. Este proyecto contiene **solo scripts**.
Construyen una `Warframe.app` en tu Mac con piezas descargadas de sus fuentes
oficiales, fijadas y verificadas por checksum:

| Pieza | Fuente |
|---|---|
| Template del wrapper (el cascarón `.app`, DXMT, D3DMetal, MoltenVK) | Releases de GitHub de [Sikarugir](https://github.com/Sikarugir-App/Sikarugir) |
| Motor Wine `WS12WineCX24.0.7_7` (compilado del código abierto de CrossOver 24.0.7) | Releases de Sikarugir Engines |
| Instalador y juego de Warframe | Digital Extremes (`content.warframe.com`) y el launcher oficial |

Nada de Digital Extremes, Apple o Sikarugir se almacena en este repositorio.
Todas las pruebas pasan en una Mac mini M4: instalación completa, login y misiones
a 60 FPS estables en ajustes Medios con DXMT, el default
([docs/TESTING.md](docs/TESTING.md)).

## Desde la terminal

```bash
git clone https://github.com/jgptrd/warframe-macos-wrapper.git
cd warframe-macos-wrapper
./scripts/install.sh
```

Opciones, cambio de gráficos, logs, contador de FPS, firewall y desinstalación:
[docs/COMMANDS.md](docs/COMMANDS.md).

## Más

- [docs/COMMANDS.md](docs/COMMANDS.md) — todos los comandos y opciones.
- [docs/HOW-IT-WORKS.md](docs/HOW-IT-WORKS.md) — el proceso que automatiza el
  instalador y la estructura dentro de la app.
- [docs/TESTING.md](docs/TESTING.md) — resultados de pruebas y los defaults elegidos.
- [THIRD_PARTY.md](THIRD_PARTY.md) — componentes de terceros y marcas.

## Créditos y licencias

Los scripts de este repositorio son MIT ([LICENSE](LICENSE)) y fueron escritos con
la ayuda de un asistente de código con IA ([Claude Code](https://claude.com/claude-code)
de Anthropic), dirigido y probado en Macs reales por el mantenedor. Revisa los
scripts antes de correrlos, como con cualquier código de internet.

Este proyecto solo existe gracias al trabajo de otros: **[Sikarugir](https://github.com/Sikarugir-App)**
(Gcenx y colaboradores) por el template y los motores Wine;
**[CodeWeavers](https://www.codeweavers.com/)** por publicar el código de CrossOver y
el **[proyecto Wine](https://www.winehq.org/)**; **[DXMT](https://github.com/3Shain/dxmt)**
de 3Shain; **Apple** por D3DMetal (Game Porting Toolkit) y el **Khronos Group** por
MoltenVK; **[Mole](https://github.com/tw93/Mole)** de tw93; y **Digital Extremes**
por Warframe.
