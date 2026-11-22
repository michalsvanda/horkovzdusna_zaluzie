// =====================================================================
//  Krabička stěnové jednotky – motorizovaná žaluzie krbu
//  Spodní díl (na zeď) + vkládané víčko, které leží na sloupcích.
//  Uvnitř: patice s ESP32-DevKitC a deska s pájivým polem (svorkovnice).
//
//  Souřadnice (pohled zepředu na krabičku na zdi):
//    X = šířka (zleva doprava), Y = výška (zdola nahoru), Z = hloubka od zdi
//
//  Export:  openscad -D 'part="base"' -o stenova-krabicka.stl stenova-krabicka.scad
//           openscad -D 'part="lid"'  -o stenova-vicko.stl    stenova-krabicka.scad
//  part = "assembly" zobrazí složenou krabičku (jen pro kontrolu).
// =====================================================================

part = "assembly";        // "base" | "lid" | "assembly"

$fn = 64;

// --- hlavní rozměry ---------------------------------------------------
W       = 90;     // šířka
H       = 140;    // výška
D       = 45;     // celková tloušťka (včetně víčka)
wall    = 2.0;    // tloušťka bočních stěn
floor_t = 2.5;    // tloušťka zadní stěny (dno)
lid_t   = 2.5;    // tloušťka víčka
r_out   = 3;      // zaoblení svislých hran
clr     = 0.3;    // vůle víčka vůči stěnám (na každou stranu)

// --- sloupky pro víčko (rohy + uprostřed delších stran) ----------------
post_d          = 5;
post_hole       = 2;      // předvrtání pro vrut (dovrtat dle šroubu; 0 = plný)
post_hole_depth = 15;
post_inset      = wall + post_d/2 - 0.2;   // 0,2 mm zapuštění do stěny
post_top        = D - lid_t;               // víčko lícuje s hranou krabičky

post_x = [post_inset, W - post_inset];
post_y = [post_inset, H/2, H - post_inset];

// --- sloupky pro ESP32 a desku s pájivým polem -------------------------------------
so_h    = 4;      // výška nad dnem
so_d    = 5;
so_hole = 2;

esp_dx = 57;  esp_dy = 71;  esp_y0 = 20;   // rozteč a výška spodní řady
bb_dx  = 36;  bb_gap = 20;                  // deska s pájivým polem nad horní řadou ESP

esp_x = [W/2 - esp_dx/2, W/2 + esp_dx/2];
esp_y = [esp_y0, esp_y0 + esp_dy];
bb_y  = esp_y[1] + bb_gap;

standoffs = [
  [esp_x[0], esp_y[0]], [esp_x[1], esp_y[0]],
  [esp_x[0], esp_y[1]], [esp_x[1], esp_y[1]],
  [esp_x[0], bb_y],     [esp_x[0] + bb_dx, bb_y]
];

// --- průchodky kabelů v levé stěně (vlevo nahoře) ----------------------
notch_w   = 5;                  // šířka vyhloubení = průměr kabelu
notch_y   = [H - 13, H - 22];   // středy: napájení, UTP
tab_clr   = 0.2;                // vůle výstupku víčka v drážce (na stranu)
cable_z   = post_top - notch_w/2;   // osa kabelu; kabel se dotýká víčka

// --- tlačítka ve víčku --------------------------------------------------
btn_d = 11;
btn_y = 11;              // výška středu otvoru od spodní hrany
btn_x = [28, 62];        // vlevo zelené (otevřít), vpravo červené (zavřít)

// --- větrací mřížka nad čipem ESP --------------------------------------
vent_d     = 35;
vent_c     = [W/2, 69];
vent_slot  = 2;          // šířka štěrbiny
vent_pitch = 4;          // rozteč štěrbin (žebro = pitch - slot)

// --- otvory pro montáž na zeď (zápustné vruty) -------------------------
wall_holes = true;
wh_d    = 4.5;
wh_head = 9;
wh_pos  = [[W/2, 9], [70, 122]];

// =====================================================================

module outer2d() {
  offset(r = r_out) offset(delta = -r_out) square([W, H]);
}

module base() {
  difference() {
    union() {
      // skořepina
      difference() {
        linear_extrude(D) outer2d();
        translate([0, 0, floor_t]) linear_extrude(D) offset(delta = -wall) outer2d();
      }
      // sloupky víčka
      for (x = post_x, y = post_y)
        translate([x, y, 0]) cylinder(d = post_d, h = post_top);
      // sloupky ESP a pájivého pole
      for (p = standoffs)
        translate([p[0], p[1], 0]) cylinder(d = so_d, h = floor_t + so_h);
    }

    // předvrtání sloupků víčka
    if (post_hole > 0)
      for (x = post_x, y = post_y)
        translate([x, y, post_top - post_hole_depth])
          cylinder(d = post_hole, h = post_hole_depth + 1);

    // předvrtání sloupků ESP / pájivého pole (1 mm dna zůstane)
    for (p = standoffs)
      translate([p[0], p[1], 1]) cylinder(d = so_hole, h = floor_t + so_h);

    // vyhloubení pro kabely v levé stěně, odshora, s půlkruhovým dnem
    for (y = notch_y) {
      translate([-1, y - notch_w/2, cable_z]) cube([wall + 2, notch_w, D]);
      translate([-1, y, cable_z]) rotate([0, 90, 0]) cylinder(d = notch_w, h = wall + 2);
    }

    // montážní otvory do zdi se zahloubením z vnitřní strany
    if (wall_holes)
      for (p = wh_pos) {
        translate([p[0], p[1], -1]) cylinder(d = wh_d, h = floor_t + 2);
        translate([p[0], p[1], floor_t - (wh_head - wh_d)/2])
          cylinder(d1 = wh_d, d2 = wh_head, h = (wh_head - wh_d)/2 + 0.01);
      }
  }
}

// víčko v souřadnicích krabičky, vnější plocha v z = lid_t
module lid_flat() {
  difference() {
    union() {
      linear_extrude(lid_t) offset(delta = -(wall + clr)) outer2d();
      // výstupky zacelující vyhloubení pro kabely
      for (y = notch_y)
        translate([0, y - notch_w/2 + tab_clr, 0])
          cube([wall + clr + 0.5, notch_w - 2*tab_clr, lid_t]);
    }

    // otvory pro vruty do sloupků
    for (x = post_x, y = post_y)
      translate([x, y, -1]) cylinder(d = post_hole, h = lid_t + 2);

    // otvory pro tlačítka
    for (x = btn_x)
      translate([x, btn_y, -1]) cylinder(d = btn_d, h = lid_t + 2);

    // větrací mřížka s kruhovým obvodem
    translate([vent_c[0], vent_c[1], -1])
      linear_extrude(lid_t + 2)
        intersection() {
          circle(d = vent_d);
          n = ceil(vent_d / vent_pitch);
          union()
            for (i = [-n : n])
              translate([-vent_d/2 - 1, i * vent_pitch - vent_slot/2])
                square([vent_d + 2, vent_slot]);
        }
  }
}

// víčko otočené vnější plochou na podložku (fyzické otočení, ne zrcadlení)
module lid_print() {
  translate([W, 0, lid_t]) rotate([0, 180, 0]) lid_flat();
}

if (part == "base") base();
else if (part == "lid") lid_print();
else {
  base();
  color("SteelBlue", 0.85) translate([0, 0, post_top]) lid_flat();
}
