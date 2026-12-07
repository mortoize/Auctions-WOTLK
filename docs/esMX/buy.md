# Compras y listas de compras

Seleccione una oferta y use Buyout o Bid. Revise la cantidad total de personal y el precio total: el nativo AH vende una pila completa de subastas. Cada compra necesita un clic real. La intención sólo tiene que comprobar la oferta actual y la oferta mínima; un buyout puede permanecer válido después de que una oferta cambie si su precio de compra, vendedor, variante del artículo y tamaño de pila todavía coinciden.

La página nativa actual se comprueba primero. Varias pilas planificadas en esa página se pueden preparar sin otra consulta después de que la compra anterior sea eliminada. Si una oferta se mueve, una consulta original y página compatibles son probados antes de las páginas vecinas y el retroceso completo. Una oferta preparada caducada se revisa de nuevo.

AUCTION_ITEM_LIST_UPDATE informa de un cambio a la página actual. No confirma una compra y no actualiza el precio de mercado de cada material. El reconocimiento del servidor separado anticipa la cola de compra. Una fila idéntica comprada todavía visible en la lista no se puede comprar de nuevo hasta la eliminación o una respuesta de consulta fresca.

En listas, seleccione o cree una lista, establezca cantidades de destino y precios, luego escanee precios. Elija el presupuesto de compra permitido antes de comenzar la adquisición. El planificador elige pilas enteras dentro de la cantidad, overbuy, precio y límites presupuestarios. Las cantidades compradas esperando el recuento de correo hacia una demanda pendiente. Si el stock, un objetivo artesanal o la oferta cambia, la cola puede saltar una pila innecesaria o parar con una explicación.
