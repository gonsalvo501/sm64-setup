# Instalador Automático: Super Mario 64 Coop Deluxe (Online)

Instalador automático en una línea para **Windows** que descarga el port de PC con el mod online (**`sm64coopdx`** desde GitHub oficial), busca tu archivo ROM (`.z64`) ya descargado, lo prepara como `baserom.us.z64` y lanza el juego listo para jugar online.

## Requisitos previos
- Tener el archivo ROM (`Super Mario 64 (USA).z64` o `baserom.us.z64`) guardado en tu PC (por ejemplo en **Descargas**, **Descargas\roms** o **Escritorio**). *(Este repositorio no incluye ni distribuye ROMs).*

## Instalación en una línea (PowerShell)

Abre **PowerShell** en Windows, pega esta línea y pulsa **"Sí"**:

```powershell
irm https://raw.githubusercontent.com/sanjurjogon-crypto/sm64coopdx-autoinstaller/main/instalar.ps1 | iex
```

*(O si prefieres descargar el repositorio, descomprime el ZIP y haz doble clic en **`Instalar.bat`**).*

## Qué hace automáticamente
1. Descarga `sm64coopdx_Windows.zip` desde los *Releases* oficiales de [`coop-deluxe/sm64coopdx`](https://github.com/coop-deluxe/sm64coopdx) y lo extrae en `%USERPROFILE%\sm64coopdx`.
2. Busca automáticamente tu `.z64` en Descargas, `Descargas\roms`, Escritorio, Documentos o `roms` (y si está en otra carpeta, te abre una ventana para seleccionarlo).
3. Lo copia como `%USERPROFILE%\sm64coopdx\baserom.us.z64`.
4. Inicia `sm64coopdx.exe` listo para **Crear** o **Unirse** a una partida online (**CoopNet** o **Conexión Directa**).
