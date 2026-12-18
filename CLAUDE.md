# Korsavitsika (jeu Godot)

## Projet
- Nouveau jeu Godot 4.7.2, dossier D:\KORSAVITSIKA. Jeu 2D de course à pied et parkour, fusion des concepts Vector et Downhill. En ligne, multijoueur (course jusqu'à 8 joueurs). Références visuelles : modele.png (circuit Rova d'Antananarivo en 4 zones, bibliothèque d'obstacles) et obstacle.png (écran de jeu : classement, chrono, bonus, commandes tactiles). Plateforme : Android. Pur jeu de course en ligne : pas de poursuite ni de menace derrière le joueur, pas de mort qui renvoie au départ (une chute ne fait que ralentir).
- Langages : GDScript (gameplay, mouvements, parkour, combats, collisions, animations) ; C# (systèmes complexes, logique alternative) ; GLSL (shaders 2D, effets lumineux, ombres, effets visuels) ; JavaScript (services web, interfaces externes) ; SQL (comptes, statistiques, classements).
- Ce projet est séparé du jeu ADY (D:\GGM). Ne jamais toucher à D:\GGM.

## Règles de travail (ce PC)
- Godot 4.7.2 (console) : C:\Users\MG012128\AppData\Local\Microsoft\WinGet\Packages\GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe\Godot_v4.7.2-stable_win64_console.exe
- PC avec peu de mémoire (15 Go) : un seul gros processus à la fois (pas d'import Godot pendant un export). Caches et fichiers temporaires sur D: (TEMP et TMP = D:\ady-build-cache\tmp).
- Pas de tests automatiques sauf si je le demande. Vérifier seulement la syntaxe (Godot headless --quit-after 300).
- Le réseau passe par un pare-feu Fortinet qui intercepte le HTTPS : en cas d'erreur de certificat, me le dire au lieu de contourner.
- Windows PowerShell : System32 n'est pas dans le PATH, utiliser les chemins complets (C:\Windows\System32\...).

## Sécurité et Git
- Aucun secret dans git (mots de passe, clés, .env). Ne jamais afficher le contenu d'un .env.
- Pas de push, pas de force-push, pas de suppression de branche sans mon accord.
- Commits petits, avec un message clair en français.

## Style
- Réponses courtes, en français.
- Proposer un plan et attendre ma validation avant tout gros changement.
