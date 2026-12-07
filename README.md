# PetroAPI Pro

Calculadora Flutter para estimar la gravedad API de crudos a 60 °F a partir de la gravedad específica o la densidad medida. Incluye una corrección térmica aproximada, clasificación del crudo, historial local y exportación de reportes PDF.

## Compilar para web

Con Flutter 3.44.0, ejecuta desde la raíz del proyecto.

```bash
flutter pub get --enforce-lockfile
flutter build web --release --base-href "/PetroAPI/"
```

En GitHub, selecciona **Settings → Pages → Source → GitHub Actions**. El workflow publica los cambios de `main` en [PetroAPI Pro](https://navaadp.github.io/PetroAPI/).
