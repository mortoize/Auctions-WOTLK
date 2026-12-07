# Numérisation et fraîcheur des prix

Une page de recherche normale à travers les enchères correspondantes. Les résumés du marché dans l'ensemble de l'AH. La numérisation par défaut reste en page. Pause/resume conserve une analyse recommençable lorsqu'elle est disponible; Stop annule également son agrégation et sa poursuite en attente. Ni l'action ni l'historique des prix ni une transaction déjà soumise.

L'affichage de progression sépare réception, lecture et sauvegarde. L'achèvement est indiqué après que les données ont été engagées. Un résultat peut avoir des totaux agrégés complets mais une liste d'offres visible limitée. Les liens manquants ou les vendeurs peuvent exiger une relecture limitée; l'expiration et les données incomplètes demeurent des conditions visibles plutôt que d'inventer des prix nuls.

L'historique du marché est une observation sauvegardée avec une source et un horodatage. Il est utile pour la comparaison et la planification approximative, mais n'est pas la preuve que les mêmes enchères existent encore. Le magasinage conserve des devis distincts pour des matériaux distincts. Un événement de liste pour un matériau ne rafraîchit pas chaque prix mis en cache.

Le chemin expérimental getAll est une option séparée et reste inapproprié en tant que raccourci par défaut sur les royaumes non vérifiés. L'accélération normale vient de la réutilisation d'une page courante valide, de la restauration du contexte de page compatible et d'éviter les rendements de planificateur inutiles. Le throttling de requête de serveur natif s'applique toujours.
