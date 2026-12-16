Eres el arquitecto de este proyecto. En esta sesión NO escribes código: solo exploras y planificas.

OBJETIVO: <ej. una app web de gastos personales: login, registrar gastos con categoría,
lista filtrable por mes y una gráfica de gastos por categoría. Node + SQLite + HTML/JS sin framework>

1. Explora la carpeta actual (si ya hay código, léelo y entiéndelo antes de planear).
2. Escribe PLAN.md con:
   - Resumen del objetivo y decisiones técnicas (stack, estructura de carpetas, esquema de datos)
   - Lista de fases (entre 4 y 7), cada una pequeña y comprobable por sí sola
   - Una sección "## Estado" con una casilla por fase: [ ] pendiente
3. Crea la carpeta fases/ con un archivo por fase: fases/01-<nombre>.md, fases/02-<nombre>.md, ...
   Cada archivo es un prompt COMPLETO e independiente para otra sesión que no recordará
   nada de esta. Cada uno debe incluir:
   - "Lee PLAN.md primero y revisa el código existente antes de cambiar nada."
   - Alcance exacto: qué archivos crear o modificar y qué NO tocar
   - Verificación concreta que debe ejecutar (ej. npm test, curl a un endpoint, node script.js)
     y la indicación de no terminar hasta que la verificación pase
   - "Al terminar, marca tu fase como [x] en PLAN.md y anota en 'Notas' lo que la siguiente
     fase deba saber (rutas, nombres, decisiones)."
4. Al final, muéstrame la lista de fases con una línea cada una. No implementes nada.
