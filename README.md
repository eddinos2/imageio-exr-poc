# exr-imageio-poc

PoC maison pour le bug ImageIO sur les EXR Apple (corrigé en iOS/macOS 26.5).

## Le bug en deux mots

Dans `EXRReadPlugin::decodeBlockAppleEXR`, la taille du buffer est calculée avec `width * height`. Si le produit déborde en 32 bits signed, tu te retrouves avec une allocation ridiculement petite alors que le fichier contient encore des scanlines entières → heap overflow au moment du décodage.

Ici on force `dataWindow` à 16384×65536 pour que le produit wrap à 0 côté allocateur, tout en gardant assez de données pixel derrière.

## Contenu

| Fichier | Rôle |
|---------|------|
| `gen_exr_trigger.py` | fabrique l'EXR |
| `trigger.exr` | sample déjà généré |
| `exr_parser.m` | harness macOS qui passe par ImageIO |

## Repro (macOS, version vulnérable)

Générer ou régénérer l'image :

```bash
python3 gen_exr_trigger.py
```

Compiler le parser :

```bash
make
```

Lancer (sur une 26.4.x ou équivalent non patché) :

```bash
./exr_parser trigger.exr
```

Tu devrais voir le process crasher côté heap (souvent `EXC_GUARD` avec des `0x41` dans la stack si tu gardes le filler du script).

Ouvrir `trigger.exr` dans Preview fait la même chose : c'est le même chemin ImageIO.

## Notes

- Testé sur macOS 26.4.x. Sur 26.5+ le patch tient le calcul de taille.
- Usage recherche / édu uniquement. Pas de warranty.
- Issues et améliorations : plus tard, le repo est volontairement minimal.

— **eddinos2**
