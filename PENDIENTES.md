# Pendientes

Cosas anotadas para una próxima versión.

## Hecho

### Textos de cantidades (plurales) — ✅

Se corrigió el uso de "venta(s)" y "unidades" para que respeten el singular
y el plural: `1 venta`, `4 ventas`, `1 unidad`, `12 unidades`.

Se aplicó en Reportes, Inicio (Ventas de hoy / Cuentas por cobrar), Ventas
(historial) y Cuentas por cobrar, usando el helper `TextoPlural`
(`lib/core/utils/texto_plural.dart`) y su prueba en
`test/texto_plural_test.dart`.

### Lector de código de barras por cámara — ✅

- Botón de escanear en el buscador del POS: agrega el producto al carrito.
- Botón de escanear en el formulario de producto.
- Formatos: EAN-13, EAN-8, UPC-A/E, Code 128/39/93, ITF, Codabar y QR.
- Requiere permiso de cámara (se pide al abrir el lector).

### Impresión térmica Bluetooth — ✅

- Ticket ESC/POS de 58 mm u 80 mm por Bluetooth.
- Ajustes → Impresora térmica: elegir impresora emparejada, ancho de papel
  y ticket de prueba.
- Botón "Imprimir ticket" al terminar una venta y en el detalle de venta.
- Requiere emparejar la impresora desde los ajustes de Android.

### Carga rápida de productos — ✅

- Chips de categorías sugeridas (Alimentos, Bebidas, Lácteos, etc.) más las
  categorías que ya usaste.
- SKU automático por categoría (`ALI-0001`) si se deja vacío.
- Aviso si se repite el código de barras o el SKU.
- Botón "Guardar y agregar otro" para cargar varios productos seguidos.

### Emulador en ventana cómoda — ✅

- `tools/abrir-emulador.ps1` abre `NovusTablet` y fija la ventana en
  1050×690 (ajustable con `-Ancho` y `-Alto`).

### Anulación de ventas — ✅

- Botón "Anular venta" en el detalle de la venta, con motivo opcional.
- Devuelve el stock y registra el movimiento `anulacion`.
- La venta deja de sumar en caja, reportes, inicio y cuentas por cobrar.
- Se anula el fiado asociado. No se permite si la cuenta ya tiene abonos.
- El historial marca la venta como "Anulada".

### Límite de crédito por cliente — ✅

- Campo "Límite de crédito (USD)" en el formulario de cliente.
- El diálogo de cobro muestra saldo actual, límite y saldo después del fiado.
- Bloquea el cobro si el fiado supera el límite (también se valida al guardar).
- El detalle de la cuenta muestra el límite y avisa si está excedido.

### Enviar estado de cuenta por WhatsApp — ✅

- Botón "Enviar cuenta por WhatsApp" en el detalle de la cuenta del cliente.
- Abre WhatsApp con el mensaje escrito: negocio, cliente, detalle de cuentas,
  total fiado, abonos y saldo pendiente.
- Normaliza el teléfono a formato internacional (`0412…` → `58412…`).
- Avisa si el cliente no tiene teléfono o si WhatsApp no está instalado.

### Editar datos del cliente — ✅

- Ícono de lápiz en la lista de Clientes y en el detalle de la cuenta.
- Permite cambiar nombre, cédula/RIF, teléfono, dirección y límite de crédito.
- Mantiene la validación de cédula/RIF duplicada.

### Datos de pago en WhatsApp — ✅

- Interruptor "Mostrar datos de pago" en Ajustes → Cobranza y datos de pago.
- Campos: banco, cuenta, titular, cédula/RIF, teléfono de Pago Móvil y nota.
- Solo se agregan al estado de cuenta y al recordatorio si el interruptor está
  activo y hay al menos un dato cargado.

### Vencimiento de fiados y cobranza — ✅

- Plazo configurable en días (`0` = sin vencimiento). Se guarda por cuenta.
- Pestaña **Cobranza** con vencidas y por vencer, monto total y días de atraso.
- Recordatorio por WhatsApp con un toque y marca de último recordatorio.
- El inicio avisa cuando hay cuentas vencidas.
- Se puede cambiar o quitar el vencimiento desde el detalle de la cuenta.

### Devoluciones parciales por producto — ✅

- Botón "Devolver productos" en el detalle de la venta.
- Devuelve el importe proporcional (con IVA y descuento) de cada línea.
- Repone el stock y registra el movimiento `devolucion`.
- En fiados se abona a la cuenta; en ventas pagadas se elige la forma de
  reembolso.
- Reportes y caja restan las devoluciones; el historial marca la venta.
- No se puede anular una venta con devoluciones registradas.

### Panel remoto de solo consulta — ✅

- La tablet sube solo los cambios a Supabase (`sync_queue` con triggers).
- Sincroniza al abrir, cada 10 minutos, al volver a la app, tras una venta o
  abono y con el botón **Sincronizar ahora**.
- Panel web con Inicio, Ventas, Cuentas, Inventario, Caja y Equipo.
- Login con la cuenta del dueño y permisos por fila (RLS).
- Pestaña **Equipo**: usuarios, rol y permisos efectivos de cada uno.
- La tablet sigue siendo la única que vende y edita.

### Importar inventario desde Excel — ✅

- Plantilla `.xlsx` descargable con encabezados y ejemplos.
- Vista previa con filas listas y errores (nombre, precio, stock, duplicados).
- Crea productos nuevos y actualiza existentes por código de barras, SKU o
  nombre.
- El stock se ajusta con un movimiento `ajuste` (trazabilidad).
- Los datos se replican al panel en la siguiente sincronización.

### Usuarios, PIN y roles (modo equipo) — ✅

- Interruptor en Ajustes; apagado la app funciona como antes.
- Administrador y cajero, con PIN de 4 a 6 dígitos cifrado en la tablet.
- El cajero solo ve Inicio, Vender, su historial y Caja.
- Ventas, abonos y turnos de caja quedan asociados al usuario.
- **Permisos por usuario**: el administrador puede activar o quitar vender,
  historial completo, devoluciones, anulaciones, caja, inventario, cuentas,
  reportes, ajustes y usuarios. El rol sirve como base.
- Código de recuperación para restablecer el PIN del administrador.
- Los PIN nunca se sincronizan al panel.

### Reportes y caja por vendedor — ✅

- Reportes muestra ventas por vendedor: cantidad, neto y devoluciones.
- Caja permite filtrar los cierres por vendedor y muestra el total del filtro.
- El turno abierto indica quién lo abrió.

## Pendiente

- Actualizar las capturas de la demo al tema oscuro.
- Edición remota de catálogo y precios (siguiente fase del panel).
- Sincronización en tiempo real entre varias cajas.
- Entradas y ajustes de inventario con historial.
- Gastos del negocio y compras a proveedores.
- Notificaciones de cobranza en segundo plano.
- Respaldo automático.
- Impresión por USB/red (hoy solo Bluetooth).
- Exportar inventario a Excel/CSV (la importación ya está).
