# KORSAVITSIKA — Descente

Course de parkour 2D originale à travers les hauteurs d'Antananarivo. Une descente
continue en quatre secteurs, avec des cheminements en hauteur et des obstacles
à franchir sans perdre l'élan.

## Lancer la course

Ouvrir `project.godot` dans Godot 4.7+ (rendu GL Compatibility), puis lancer le projet.
Le menu **Course solo** démarre une course locale contre sept adversaires contrôlés par IA.
L'Android en paysage est la plateforme cible ; les commandes tactiles restent disponibles.

| Action | Clavier | Tactile |
|---|---|---|
| Sauter / franchir / grimper | Espace, Haut ou W | SAUT |
| Glisser / préparer une roulade | Bas, S ou Ctrl | GLISSE (maintenir pour rester bas) |
| Figure en l'air | E ou Maj | FIGURE |
| Accélérer | Droite ou D | SPRINT |
| Freiner | Gauche ou A | FREIN |
| Pause | Échap | Menu |

## Circuit

- Hautes terrasses : découverte du relief, obstacles bas, glissade.
- Ruelles en cascade : réceptions, zone d'eau, accélérations.
- Passage des toits : chemin au sol ou parcours optionnel par tremplin, toits et tyrolienne.
- Sprint des remparts : contrôle de l'inertie et descente finale.

La pente augmente l'élan ; celui-ci persiste en l'air, diminue sur terrain plat
et s'interrompt au freinage. Les réceptions propres et figures réussies
récompensent le joueur. Les obstacles ralentissent sans remettre le chrono à zéro.

## Architecture

- `scripts/track/downhill_track.gd` : profil du relief, collision, obstacles et secteurs.
- `scripts/player.gd` : physique, parkour, inertie et récupération.
- `scripts/runner_rig.gd` : silhouette à capuche originale, squelette procédural, appuis de course et poses de parkour. F2 : contraste silhouette.
- `scripts/ai_brain.gd` : adversaires locaux soumis à la même physique.
- `scripts/hud.gd` et `scripts/touch_controls.gd` : interface et commandes.

Le circuit historique reste disponible dans `scenes/zones/z1.tscn`.
Le multijoueur réseau et l'export Android ne font pas partie de cette première
version de la refonte ; ils devront être intégrés et validés séparément.
Les contenus graphiques existants conservent les crédits d'origine (`assets/CREDITS.md`).
