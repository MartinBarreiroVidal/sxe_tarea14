## Tarea 14 SXE - Martín Barreiro

### 1. 

Realizamos una copia completa en formato ZIP (incluyendo el filestore) de demo y la restauramos como demo_rest marcándola como copia:
![alt text](<capturas/Captura desde 2026-12-11 09-57-01.png>)

Ejecutamos el recuento de contactos, facturas y adjuntos (`sql/00_recuento.sql`) en `demo` y en `demo_rest`, comprobando que devuelven exactamente los mismos valores:
![alt text](<capturas/Captura desde 2026-12-11 12-49-13.png>)

### 2. Archivo `sql/C2.sql` + Comprobación en Odoo

Consultamos las personas de contacto (no empresas) junto con su correo, el nombre de su empresa y el país (`sql/C1.sql`):
![alt text](<capturas/Captura desde 2026-12-11 13-41-38.png>)

Consultamos los clientes con más de dos facturas de venta confirmadas, sumando sus importes sin IVA y con IVA y los días desde la última factura:
![alt text](<capturas/Captura desde 2026-12-11 13-16-32.png>)

Comprobamos en Odoo (Facturación → Clientes → Facturas agrupadas por Socio) que Acme Corporation (3 facturas, 98.375,00 $) y "OpenWood" (4 facturas, 5.024,00 $) coinciden exactamente con C2:
![alt text](<capturas/Captura desde 2026-12-11 13-29-39.png>)

Listamos las empresas que no tienen ninguna factura emitida ni recibida:
![alt text](<capturas/Captura desde 2026-12-11 13-35-03.png>)


Listamos todos los productos con su referencia, nombre en español y precio de venta ordenados del más caro al más barato:
![alt text](<capturas/Captura desde 2026-12-11 13-49-30.png>)


Creamos la vista "v_mejores_clientes" a partir de "C2" y la consultamos filtrando los clientes con facturación superior a 5.000:
![alt text](<capturas/Captura desde 2026-12-11 14-01-34.png>)

Preguntas sobre el modelo de datos:
- Tres tablas con las que se relaciona "account_move": "res_partner" (a través de partner_id), res_company (a través de company_id) y "res_currency" (a través de currency_id).
- Columna que enlaza una persona con su empresa: "parent_id" en la tabla "res_partner" (clave foránea que referencia al id de la empresa padre).



### 3. Modificación

Sobre la base restaurada demo_rest, creamos la tabla visitas_comerciales con clave primaria autonumérica y clave foránea a res_partner(id), insertamos tres visitas, marcamos una como pedido_conseguido = TRUE con UPDATE y borramos otra con DELETE:
![alt text](<capturas/Captura desde 2026-12-15 09-15-19.png>)


Al intentar insertar una visita con cliente_id = 999999 (inexistente en res_partner), PostgreSQL rechaza la operación por violación de clave foránea:
![alt text](<capturas/Captura desde 2026-12-15 09-18-26.png>)

Mediante un único UPDATE con replace(), actualizamos el dominio de correo de la empresa Azure Interior (id = 15) y de todas sus personas de contacto (WHERE id = 15 OR parent_id = 15), comprobando en Odoo (demo_rest) que el cambio se refleja en sus fichas:
![alt text](<capturas/Captura desde 2026-12-15 09-22-47.png>)

### 4. Rendimiento

Creamos en demo_rest la tabla prueba_ventas con 5 millones de filas (sql/R1.sql), que tardó 7 s 902 ms en ejecutarse, monitorizando en paralelo el consumo de recursos con docker stats:
![alt text](<capturas/Captura desde 2026-12-15 09-25-02.png>)
![alt text](<capturas/Captura desde 2026-12-15 09-25-34.png>)

Ejecutamos EXPLAIN ANALYZE buscando las ventas del cliente 1234 en los últimos 90 días sin índice, obligando a PostgreSQL a recorrer la tabla completa (Parallel Seq Scan):
![alt text](<capturas/Captura desde 2026-12-15 09-33-56.png>)

Creamos el índice compuesto idx_prueba_ventas_cliente_fecha ON prueba_ventas (cliente, fecha) (que tardó X s Y ms) y repetimos el mismo EXPLAIN ANALYZE con índice, comprobando que usa Bitmap Index Scan y reduce drásticamente el tiempo de ejecución:
![alt text](<capturas/Captura desde 2026-12-15 09-36-51.png>)

### Medición de Rendimiento:

| Escenario | Tipo de recorrido | Execution Time |
| :--- | :--- | :---: |
| Sin índice | Parallel Seq Scan (lectura secuencial completa) |97,684 ms|
| Con índice (idx_prueba_ventas_cliente_fecha) | Bitmap Heap Scan / Bitmap Index Scan | 1,475 ms |

- Tiempo de creación de R1.sql (5.000.000 filas): 7 s 902 ms.
- Tiempo de CREATE INDEX: 2s a 441 ms.
- Conclusión: El contenedor que más CPU y memoria usó al cargar los datos fue odoo19-db-1 (PostgreSQL), porque es el que genera y guarda todas las filas. El índice hace que la búsqueda vuele (de 97,684 ms a 1,475 ms), pero a cambio ocupa más espacio en disco y hace que insertar o modificar datos cueste un poco más.

### Declaración de Uso de IA:

- Herramienta: Gemini.
- Para qué se usó: Ayuda para revisar la sintaxis de algunas consultas SQL (JOIN, NOT EXISTS, replace()) y entender cómo leer el plan de ejecución de EXPLAIN ANALYZE.
- Qué se cambió: Tuve que adaptar las consultas a los IDs de empresa, categorías y nombres de bases reales de mi entorno (tarea14_sxe y demo_rest), además de añadir DROP TABLE IF EXISTS en mis pruebas para evitar errores al repetir ejecuciones.
- Organización de proyecto general y estructura del readme.