// =====================================================================
//  CENDRILATEUR v2 — support cendrier + aspiration + filtre charbon
//  Tout imprimé. 3 modules emboîtables sans outil.
//  OpenSCAD (gratuit : https://openscad.org)
//
//  MODULES (vue de bas en haut) :
//   1. ashtray_base  : serre le cendrier Ø100 + cône qui canalise la fumée
//   2. duct_outer + duct_inner : TUBE TÉLESCOPIQUE À VIS = pieds réglables
//                                + conduit d'aspiration. On tourne pour
//                                régler la hauteur (molette crantée).
//   3. fan_housing + filter_lid : ventilateur centrifuge + lit de charbon
//
//   knob : molette pour le potentiomètre du variateur PWM (bouton d'ampli)
//
//  ASSEMBLAGE sans outil : les modules s'emboîtent par cônes à friction.
//  Le poids du module ventilo maintient le tout en place ; on tire pour
//  démonter.
//
//  UTILISATION :
//   1. Imprime D'ABORD les coupons de test (part="taper_test" et
//      "thread_test") pour valider les jeux sur ta machine. Ajuste
//      'clear' / 'joint_clear' si trop serré ou trop lâche.
//   2. Choisis 'part', F6 (Render), Export STL, slice dans Bambu Studio.
//   3. Filament PETG conseillé (chaleur/fumée).
// =====================================================================

part = "preview";
//  ["preview","ashtray_base","duct_outer","duct_inner","fan_housing","filter_lid","knob","taper_test","thread_test"]

$fn = 96;

// ============================ PARAMÈTRES ============================
// --- cendrier ---
ashtray_dia   = 100;   // diamètre du cendrier à serrer
clamp_clear   = 2;
clamp_h       = 22;
clamp_gap     = 3;     // fente du collier
clamp_screw_d = 2.6;   // perçage vis de serrage M5 (taraude le plastique)

// --- conduit d'air ---
bore_r        = 31;    // rayon du passage d'air (Ø62 : gros = air lent = SILENCIEUX)
wall          = 3;

// --- filetage télescopique (pieds réglables) ---
core_r        = 34.5;  // rayon du corps du tube intérieur (sous le filet)
thread_depth  = 2.5;   // profondeur du filet
thread_pitch  = 6;     // pas : 6 mm par tour (réglage fin de hauteur)
thread_len    = 70;    // longueur filetée -> ~50 mm de course de réglage
clear         = 0.45;  // JEU du filetage (à valider avec thread_test)

// --- jonctions coniques entre modules (sans outil) ---
joint_r       = 34;    // rayon du téton mâle
joint_h       = 16;    // hauteur d'emboîtement
joint_taper   = 0.8;   // rétreint sur la hauteur (auto-centrage)
joint_clear   = 0.35;  // JEU des cônes (à valider avec taper_test)

// --- module ventilateur / filtre ---
hous_r        = 60;    // rayon intérieur du logement
filter_h      = 30;    // épaisseur du lit de charbon
fan_zone_h    = 38;    // hauteur réservée au blower
ledge         = 5;     // rebord qui retient le filtre

// --- ventilateur : À MESURER une fois acheté, puis ajuster ---
fan_bore_d     = 50;   // Ø de la sortie d'air du blower
fan_screw_span = 60;   // entraxe des vis (carré)
fan_screw_d    = 2.9;  // trou pilote pour vis autotaraudeuse M3 (pas de jeu)

// ====================================================================
// =========================== HELPERS ================================
// ====================================================================

// ---- Filetage hélicoïdal (profil = corps + une nervure) ----
module thread_profile_2d(cr, depth, ang=55) {
    step = 3;
    outer = [ for (a = [-ang/2 : step : ang/2]) [(cr+depth)*cos(a), (cr+depth)*sin(a)] ];
    inner = [ for (a = [ ang/2 : -step : -ang/2]) [ cr*cos(a),        cr*sin(a)] ];
    union() {
        circle(r = cr);
        polygon(concat(outer, inner));
    }
}
// thread solide (= tige filetée pleine) ; on perce le passage d'air ensuite
module ext_thread(h, cr, depth, pitch) {
    turns = h / pitch;
    linear_extrude(height = h, twist = 360 * turns, slices = ceil(h * 3), $fn = 120)
        thread_profile_2d(cr, depth);
}

// ---- Téton conique mâle (creux, laisse passer l'air) ----
module joint_male(r = joint_r, h = joint_h) {
    difference() {
        cylinder(h = h, r1 = r, r2 = r - joint_taper);
        translate([0,0,-1]) cylinder(h = h + 2, r = bore_r);
    }
}
// ---- Logement conique femelle (à soustraire d'un bloc) ----
module joint_female_cut(r = joint_r, h = joint_h) {
    translate([0,0,-0.01])
        cylinder(h = h + 0.02, r1 = r + joint_clear, r2 = r - joint_taper + joint_clear);
}

// ---- Anneau crénelé (prise pour les doigts / molette de réglage) ----
module knurl_ring(r, h, n = 36, d = 1.8) {
    cylinder(h = h, r = r);
    for (a = [0 : 360/n : 359])
        rotate([0,0,a]) translate([r,0,0]) cylinder(h = h, d = d);
}

// ====================================================================
// ====================== 1. CENDRIER (bas) ===========================
// ====================================================================
module ashtray_base() {
    inner = ashtray_dia/2 + clamp_clear;   // 52
    outer = inner + wall;                  // 55
    ear   = 14;
    funnel_h = 45;                         // hauteur du cône qui canalise la fumée

    // --- collier de serrage fendu ---
    difference() {
        union() {
            cylinder(h = clamp_h, r = outer);
            translate([-12, outer-2, 0]) cube([24, ear, clamp_h]);   // oreilles
        }
        translate([0,0,-1]) cylinder(h = clamp_h+2, r = inner);
        translate([-clamp_gap/2, 0, -1]) cube([clamp_gap, outer+ear+2, clamp_h+2]);
        translate([0, outer+ear/2, clamp_h/2]) rotate([0,90,0])
            translate([0,0,-20]) cylinder(h = 40, d = clamp_screw_d);
        translate([0, outer+ear/2, clamp_h/2]) rotate([0,90,0])
            translate([0,0,-20]) cylinder(h = 6, d = 10);            // lamage tête
    }

    // --- cône de canalisation : de Ø100 vers le conduit, + socket femelle ---
    translate([0,0,clamp_h]) difference() {
        union() {
            // paroi conique externe
            cylinder(h = funnel_h, r1 = outer, r2 = joint_r + joint_clear + wall);
        }
        // intérieur conique (le flux d'air monte ici)
        translate([0,0,-1])
            cylinder(h = funnel_h+1, r1 = inner, r2 = joint_r + joint_clear - 0.5);
        // logement femelle pour le téton du duct_outer (en haut du cône)
        translate([0,0,funnel_h - joint_h]) joint_female_cut();
    }
}

// ====================================================================
// ============ 2. TUBE TÉLESCOPIQUE (pieds réglables) ================
// ====================================================================

// --- tube EXTÉRIEUR (bas) : filet femelle + téton mâle dessous ---
module duct_outer() {
    fem_cr   = core_r + clear;
    outer_R  = core_r + thread_depth + clear + wall;   // ~40.5
    skirt_h  = 8;

    // téton mâle vers le bas (s'emboîte dans le cône du cendrier)
    translate([0,0,-joint_h]) joint_male();

    difference() {
        union() {
            cylinder(h = thread_len, r = outer_R);
            knurl_ring(outer_R + 1.5, skirt_h);        // prise basse
        }
        // filet femelle (on creuse une "tige filetée" surdimensionnée)
        translate([0,0,-0.01]) ext_thread(thread_len + 0.5, fem_cr, thread_depth + 0.3, thread_pitch);
        // débouché du téton
        translate([0,0,-joint_h-1]) cylinder(h = joint_h+2, r = bore_r);
    }
}

// --- tube INTÉRIEUR (haut) : filet mâle + molette + téton vers le ventilo ---
module duct_inner() {
    grip_h = 14;
    top_h  = 12;

    difference() {
        union() {
            // molette de réglage crantée (on tourne ça pour la hauteur)
            knurl_ring(core_r + thread_depth + 4, grip_h);
            // partie filetée
            translate([0,0,grip_h]) ext_thread(thread_len, core_r, thread_depth, thread_pitch);
            // col + téton mâle vers le module ventilo
            translate([0,0,grip_h + thread_len]) cylinder(h = top_h, r = core_r);
            translate([0,0,grip_h + thread_len + top_h]) joint_male();
        }
        // passage d'air sur toute la hauteur
        translate([0,0,-1])
            cylinder(h = grip_h + thread_len + top_h + joint_h + 2, r = bore_r);
    }
}

// ====================================================================
// =============== 3. VENTILATEUR + FILTRE (haut) =====================
// ====================================================================
module fan_housing() {
    outer = hous_r + wall;
    total = joint_h + fan_zone_h + filter_h;

    difference() {
        cylinder(h = total, r = outer);

        // logement femelle pour le téton du tube intérieur (en bas)
        joint_female_cut();
        // chambre ventilo + filtre
        translate([0,0,joint_h]) cylinder(h = total, r = hous_r);
    }

    // cloison support ventilateur (sépare aspiration / filtre)
    translate([0,0,joint_h + fan_zone_h])
        difference() {
            cylinder(h = wall, r = hous_r);
            translate([0,0,-1]) cylinder(h = wall+2, d = fan_bore_d);     // passage d'air
            for (x=[-1,1], y=[-1,1])                                       // vis ventilo
                translate([x*fan_screw_span/2, y*fan_screw_span/2, -1])
                    cylinder(h = wall+2, d = fan_screw_d);
        }
    // rebord haut qui retient le charbon
    translate([0,0,total - wall])
        difference() {
            cylinder(h = wall, r = hous_r);
            translate([0,0,-1]) cylinder(h = wall+2, r = hous_r - ledge);
        }
}

// --- couvercle ajouré (sorties d'air), s'emboîte par une lèvre ---
module filter_lid() {
    outer = hous_r + wall;
    difference() {
        union() {
            cylinder(h = wall, r = outer);
            translate([0,0,-7])                       // lèvre d'emboîtement
                difference() {
                    cylinder(h = 7, r = hous_r - 0.4);
                    translate([0,0,-1]) cylinder(h = 9, r = hous_r - 0.4 - wall);
                }
            translate([outer-6,-8,0]) cube([8,16,wall+4]);   // languette de préhension
        }
        for (r = [14 : 13 : hous_r-8])               // grille
            for (a = [0 : 28 : 359])
                rotate([0,0,a]) translate([r,0,-1]) cylinder(h = wall+2, d = 6);
    }
}

// ====================================================================
// ===================== MOLETTE PWM (bouton) =========================
// ====================================================================
module knob() {
    shaft_d = 6.2;     // axe potentiomètre 6 mm (méplat type D)
    flat    = 4.6;
    h = 20; d = 26;
    difference() {
        union() {
            cylinder(h = h, d = d);
            for (a = [0 : 18 : 359])                 // crantage
                rotate([0,0,a]) translate([d/2,0,0]) cylinder(h = h, d = 2.4);
            translate([0,0,h-1]) cylinder(h = 4, d1 = d-2, d2 = 3);  // repère/pointe
        }
        translate([0,0,-1]) cylinder(h = 15, d = shaft_d);           // logement axe
        translate([flat/2 + shaft_d/2 - 0.3, -5, -1]) cube([5,10,15]); // méplat
        translate([0,0,-1]) cylinder(h = 4, d = 9);                   // dégagement écrou
    }
}

// ====================================================================
// ===================== COUPONS DE TEST ==============================
// (imprime en 1er : valide les jeux, ~10 min chacun)
// ====================================================================
module thread_test() {
    h = 18;
    // mâle
    difference() { ext_thread(h, core_r, thread_depth, thread_pitch);
                   translate([0,0,-1]) cylinder(h=h+2, r=bore_r); }
    // femelle (à côté)
    translate([2*(core_r+thread_depth+wall)+6, 0, 0])
        difference() {
            cylinder(h=h, r=core_r+thread_depth+clear+wall);
            translate([0,0,-0.01]) ext_thread(h+0.5, core_r+clear, thread_depth+0.3, thread_pitch);
        }
}
module taper_test() {
    joint_male();
    translate([2*joint_r+10,0,0])
        difference() { cylinder(h=joint_h, r=joint_r+joint_clear+wall);
                       joint_female_cut(); }
}

// ====================================================================
// ============================ APERÇU ================================
// ====================================================================
module preview() {
    ext = 35;  // extension du tube (réglage de hauteur simulé)
    color("SteelBlue") ashtray_base();
    color("Gray")      translate([0,0,clamp_h+45 - joint_h + 0.5]) duct_outer();
    color("LightGray") translate([0,0,clamp_h+45 - joint_h + ext]) duct_inner();
    color("Tomato")    translate([0,0,clamp_h+45 - joint_h + ext + 14 + thread_len + 12 + 0.5]) fan_housing();
}

if      (part == "ashtray_base") ashtray_base();
else if (part == "duct_outer")   duct_outer();
else if (part == "duct_inner")   duct_inner();
else if (part == "fan_housing")  fan_housing();
else if (part == "filter_lid")   filter_lid();
else if (part == "knob")         knob();
else if (part == "taper_test")   taper_test();
else if (part == "thread_test")  thread_test();
else                             preview();
