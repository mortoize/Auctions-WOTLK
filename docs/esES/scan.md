# Escaneo y frescura de precios

Una página de búsqueda normal a través de las subastas que coinciden. Resúmenes del mercado de los registros de escaneo completos a través del AH. El escaneo de página predeterminado sigue siendo. Pause/resume conserva un escaneo resumible donde esté disponible; Stop también cancela su agregación y continuación pendientes. Ninguna acción borra la historia del precio o una transacción ya presentada.

La pantalla de progreso separa recibir, leer y guardar. La finalización se informa después de que los datos han sido comprometidos. Un resultado puede tener totales agregados completos, pero una lista de ofertas visible atada. Los enlaces o vendedores perdidos pueden requerir relectura atada; el tiempo libre y los datos incompletos siguen siendo condiciones visibles en lugar de inventar precios cero.

La historia del mercado es una observación guardada con fuente y temporizador. Es útil para comparación y planificación aproximada, pero no es prueba de que las mismas subastas todavía existen. Compras conserva citas separadas para materiales separados. Un evento de lista para un material no refresca cada precio caché.

El camino de getAll experimental es una opción separada y sigue siendo inadecuado como un atajo predeterminado en reinos no verificados. La aceleración normal viene de reutilizar una página actual válida, restaurar el contexto de página compatible y evitar rendimientos innecesarios del planificador. La consulta de servidores nativos aún se aplica.
