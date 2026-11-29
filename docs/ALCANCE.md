# Alcance funcional acordado

## Problema escolar

El equipo quiere mostrar cómo una aplicación puede usar conteos previos para estimar cuántas personas visitarían una cafetería en una hora seleccionada. El objetivo de evaluación es demostrar el recorrido técnico completo; no se afirma que el prototipo genere ganancias ni que prediga con precisión una cafetería real.

## Roles

- **Cliente:** inicia sesión, captura conteos horarios y consulta los registros que capturó.
- **Administrador:** inicia sesión, consulta una tabla y una gráfica globales, revisa usuarios y promueve una cuenta cliente.
- El backend es la autoridad de permisos. La pantalla de Flutter no sustituye la validación del servidor.
- La cafeteria conserva como máximo un conteo total por fecha y hora para evitar duplicarlo entre varias cuentas.

## Datos de cada captura

- Fecha local de operación (`AAAA-MM-DD`).
- Hora de inicio del periodo (0-23).
- Personas contadas durante la hora siguiente (0-500).
- Cuenta que hizo la captura.
- Origen (`captura` o `demostracion`).

## Predicción

Entrada: fecha y hora seleccionadas. Salida: personas estimadas, variables usadas, número de registros de entrenamiento y validación, MAE del modelo y MAE de la referencia.

Las cuentas de prueba y los registros sintéticos son exclusivamente material de demostración. Para representar mediciones reales, el usuario debe capturarlas desde la app.

Los documentos leidos desde Atlas se revisan de nuevo en la API. Un documento manualmente alterado no se incluye en listas, estadisticas ni entrenamiento; una consulta individual devuelve un error controlado.
