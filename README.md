# Cendrilateur

Support de cendrier adaptable (Ø100 mm) avec aspiration de fumée et filtre à charbon.
**Quasiment tout imprimé en 3D**, 3 modules emboîtables sans outil, le plus silencieux possible.

```
 ------------
(            )  <- couvercle ajouré + charbon      (filter_lid)
 ------------
|            |  <- MODULE 3 : ventilateur + filtre (fan_housing)
|  ~ ~ ~ ~   |
|            |  <- MODULE 2 : tube télescopique À VIS
|   tube     |     = pieds réglables + conduit     (duct_inner / duct_outer)
|            |     (on tourne la molette = hauteur)
(            )  <- MODULE 1 : collier + cône        (ashtray_base)
 ------------
```

## Principe
- **Hauteur réglable** = le conduit d'aspiration est un **tube télescopique à pas de vis imprimé**. On tourne la molette crantée pour monter/descendre (~50 mm de course). Aucune pièce métallique, aucun jeu.
- **Conduit fermé** ashtray → cône → tube → ventilo → filtre : canalise la fumée et améliore l'aspiration.
- **3 modules** qui s'emboîtent par **cônes à friction auto-centrants** : montage/démontage à la main, sans vis.

## 1. Liste de matériel (réduite au minimum)
Tout le reste est imprimé.

| À acheter | Détail |
|---|---|
| **1× ventilateur centrifuge (blower)** | 5V USB ou 12V, ~75×75×30 mm. ⚠️ PAS un ventilo axial de PC (pression statique trop faible pour traverser le charbon). Choisir un modèle **silencieux** / à roulement. |
| **1× variateur PWM** | adapté à la tension du ventilo, avec **potentiomètre** (la molette imprimée se monte dessus). |
| **1× interrupteur** | marche/arrêt. |
| **Alimentation** | câble + bloc USB-C 5V (ou bloc 12V selon ventilo), ou batterie. |
| **Charbon actif** | plaque de filtre de hotte à découper, ou granulés aquarium. |
| **Pré-filtre** | mousse fine / ouate (protège les pales des goudrons). |
| **2–4 vis autotaraudeuses M3** | fixation du ventilo (souvent fournies avec). |
| **1× vis M5 + écrou (ou juste vis)** | serrage du collier cendrier. |
| Fil, gaine thermo, connecteurs | câblage. |

**Pas d'inserts laiton nécessaires** : les vis autotaraudeuses se vissent directement dans les trous pilotes imprimés (ventilo léger, peu démonté). Le gros tube utilise un filetage imprimé.

## 2. Impression (OpenSCAD → STL → Bambu Studio)
Ouvrir `cendrilateur.scad`, régler `part`, **F6** (Render), Export STL. **PETG conseillé**.

> ⚠️ **Imprime D'ABORD les coupons de test** (`thread_test`, `taper_test`, ~10 min chacun).
> Vérifie que le filetage tourne sans forcer et que les cônes s'emboîtent fermes mais
> séparables. Sinon ajuste `clear` (filetage) ou `joint_clear` (cônes) dans le `.scad`.

| `part` | Pièce | Qté | Orientation d'impression |
|---|---|---|---|
| `taper_test` | coupon jeu des cônes | 1 | à plat |
| `thread_test` | coupon jeu du filetage | 1 | debout |
| `ashtray_base` | collier + cône | 1 | collier en bas, fente vers le haut |
| `duct_outer` | tube extérieur (filet femelle) | 1 | debout, téton en bas |
| `duct_inner` | tube intérieur (filet mâle + molette) | 1 | debout, molette en bas |
| `fan_housing` | logement ventilo + filtre | 1 | ouverture vers le haut |
| `filter_lid` | couvercle ajouré | 1 | grille vers le haut |
| `knob` | molette PWM | 1 | face avant en haut |

### À calibrer une fois le ventilo acheté
Mesure ton blower et ajuste dans le `.scad` : `fan_bore_d` (Ø sortie d'air),
`fan_screw_span` (entraxe vis), `fan_screw_d`. La molette suppose un axe de pot
**6 mm à méplat (type D)** — ajuste `shaft_d`/`flat` si différent.

## 3. Câblage PWM
```
[Alim +] -> [Interrupteur] -> [Variateur PWM] -> [Ventilateur +]
[Alim -] ----------------------------------------> [Ventilateur -]
                                  |
                            [Potentiomètre] = vitesse (molette imprimée)
```

## 4. Objectif SILENCE — choix intégrés et conseils
- **Conduit large (Ø62)** : l'air circule lentement → moins de bruit de souffle.
- **Faire tourner le ventilo lentement** via le PWM dès que l'aspiration suffit (gain énorme).
- **Choisir un blower à roulement à billes** (ball bearing), pas à palier lisse.
- **Découplage vibratoire** : les jonctions par cônes à friction amortissent déjà un peu.
  Pour aller plus loin, imprime de petites cales en **TPU** sous le ventilo, ou colle des
  patins mousse, pour éviter que les vibrations passent dans la structure.
- **Transitions arrondies** dans le flux d'air (déjà via le cône) = moins de turbulence.

## 5. Pièges connus / à surveiller
- **Goudron** : le pré-filtre AVANT le ventilo est indispensable, sinon les pales s'encrassent.
- **Chaleur** : garder la braise à ≥3–4 cm du plastique ; un disque inox au fond aide. PETG > PLA.
- **Filtre remplaçable** : le couvercle se déclipse (languette) pour changer le charbon saturé.
- **Étanchéité** : les cônes ne sont pas 100 % étanches ; suffisant pour l'aspiration, pas
  besoin de joint. Si fuite gênante, un tour de mousse adhésive fine sur le cône.
```
