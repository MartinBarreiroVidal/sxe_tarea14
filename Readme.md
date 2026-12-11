## Tarea 14 SXE - Martín Barreiro

### 1. 

Realizamos una copia completa en formato ZIP (incluyendo el filestore) de demo y la restauramos como demo_rest marcándola como copia:
![alt text](<capturas/Captura desde 2026-12-11 09-57-01.png>)

Ejecutamos el recuento de contactos, facturas y adjuntos (`sql/00_recuento.sql`) en `demo` y en `demo_rest`, comprobando que devuelven exactamente los mismos valores:
![alt text](<capturas/Captura desde 2026-12-11 12-49-13.png>)

### 2. Archivo `sql/C2.sql` + Comprobación en Odoo

Consultamos las personas de contacto (no empresas) junto con su correo, el nombre de su empresa y el país (`sql/C1.sql`):
![alt text](<capturas/Captura desde 2026-12-11 13-41-38.png>)

Consultamos los clientes con más de dos facturas de venta confirmadas, sumando sus importes sin IVA y con IVA y los días desde la última factura (`sql/C2.sql`):
![alt text](<capturas/Captura desde 2026-12-11 13-16-32.png>)

Comprobamos en Odoo (Facturación → Clientes → Facturas agrupadas por Socio) que Acme Corporation (3 facturas, 98.375,00 $) y "OpenWood" (4 facturas, 5.024,00 $) coinciden exactamente con `C2`:
![alt text](<capturas/Captura desde 2026-12-11 13-29-39.png>)

Listamos las empresas que no tienen ninguna factura emitida ni recibida (`sql/C3.sql`):
![alt text](<capturas/Captura desde 2026-12-11 13-35-03.png>)


Listamos todos los productos con su referencia, nombre en español y precio de venta ordenados del más caro al más barato (`sql/C4.sql`):
![alt text](<capturas/Captura desde 2026-12-11 13-49-30.png>)


Creamos la vista `v_mejores_clientes` a partir de `C2` y la consultamos filtrando los clientes con facturación superior a 5.000 (`sql/V1.sql`):
![alt text](<capturas/Captura desde 2026-12-11 14-01-34.png>)

**Preguntas sobre el modelo de datos:**
- **Tres tablas con las que se relaciona `account_move`:** `res_partner` (a través de `partner_id`), `res_company` (a través de `company_id`) y `res_currency` (a través de `currency_id`).
- **Columna que enlaza una persona con su empresa:** `parent_id` en la tabla `res_partner` (clave foránea que referencia al `id` de la empresa padre).



