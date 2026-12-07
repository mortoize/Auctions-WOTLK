# Listes d'achats et de courses

Sélectionnez une offre et utilisez Buyout ou Enchérir.  Examiner la quantité et le prix total de l'ensemble de la pile : l'AH native vend une pile complète d'enchères.  Chaque achat a besoin d'un vrai clic. L'intention de soumissionner uniquement vérifie l'offre actuelle et l'offre minimale; un rachat peut demeurer valide après une modification d'une offre si son prix de rachat, le vendeur, la variante d'article et la taille de la pile correspondent encore.

La page native actuelle est cochée en premier.  Plusieurs piles planifiées sur cette page peuvent être préparées sans autre requête après la suppression de l'achat précédent. Si une offre est déplacée, une requête et une page originales compatibles sont essayées avant les pages voisines et un retour complet.  Une offre préparée expirée est à nouveau vérifiée.

AUCTION_ITEM_LIST_UPDATE signale un changement à la page actuelle. Il ne confirme pas un achat et ne met pas à jour le prix de chaque matériau sur le marché. La reconnaissance du serveur séparé avance la file d'attente d'achat.  Une ligne achetée identique encore visible dans la liste ne peut pas être achetée de nouveau jusqu'à ce que la suppression ou une nouvelle réponse de requête.

Sur les listes, choisissez ou créez une liste, fixez des quantités cibles et des plafonds de prix, puis scannez les prix.  Choisissez le budget d'achat autorisé avant de commencer l'approvisionnement. Le planificateur choisit des piles entières en quantité, surachat, prix et limites budgétaires. Les quantités achetées en attente de paiement sont comptées en fonction de la demande non réglée. Si le stock, une cible de métier ou l'offre change, la file d'attente peut sauter une pile inutile ou s'arrêter avec une explication.
