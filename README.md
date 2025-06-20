# Projet PRBD 2425 - Groupe g01 - Tricount

## Notes de version

Par rapport à la première session, la partie front-end est désormais beaucoup plus fonctionnelle. Globalement, toutes les fonctionnalités demandées ont été implémentées et sont opérationnelles. L’interface utilisateur est complète, avec un menu et des boutons qui fonctionnent correctement.

Côté back-end, tous les endpoints nécessaires ont été créés. Des contraintes au niveau des tables ainsi que des triggers en base de données ont été mis en place afin de garantir le respect des règles métier, notamment concernant les droits d’accès, la cohérence des données et les validations spécifiques (par exemple : validité des IBAN, unicité des participations, contrôle des rôles, etc.).


### Liste des utilisateurs et mots de passes

| email                 | password     | rôle         |
|-----------------------|--------------|--------------|
| `boverhaegen@epfc.eu` | `Password1,` | `basic_user` |
| `bepenelle@epfc.eu`   | `Password1,` | `basic_user` |
| `xapigeolet@epfc.eu`  | `Password1,` | `basic_user` |
| `mamichel@epfc.eu`    | `Password1,` | `basic_user` |
| `gedielman@epfc.eu`   | `Password1,` | `basic_user` |
| `admin@epfc.eu`       | `Password1,` | `admin`      |

### Liste des bugs connus

Certaines contraintes manquent ou ne fonctionnent pas correctement.
De plus, certains triggers provoquent des erreurs ou des comportements inattendus, comme la fonction check_operation_has_repartition(), qui empêche la réinitialisation et la sauvegarde des opérations de fonctionner correctement.

### Liste des fonctionnalités supplémentaires

Aucune.

### Divers

...