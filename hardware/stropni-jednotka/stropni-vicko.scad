// =====================================================================
//  Víčko stropní krabičky (k modelu stropni-krabicka.stl)
//
//  Souřadnice shodné se spodním dílem; víčko leží na stěnách a sloupcích
//  v z = 70. Popisy stran = pohled do krabičky shora (od víka):
//    vlevo = +Y, vpravo = −Y, nahoře = +X, dole = −X
//
//  part = "print"    -> víčko otočené vnější plochou na podložku (export STL)
//                       openscad -o stropni-vicko.stl stropni-vicko.scad
//  part = "assembly" -> víčko na spodním dílu (jen pro kontrolu)
// =====================================================================

part = "print";

$fn = 48;
e = 0.01;

// --- půdorys (shodný se spodním dílem) ----------------------------------
outline = [[88, -79], [88, 33], [50, 83], [50, 50],
           [-66, 50], [-66, 4.568], [-7.698, -79]];

box_h  = 70;      // horní hrana stěn a sloupků
lid_t  = 2.5;     // tloušťka víčka

// --- otvory pro vruty do tří dlouhých sloupků ----------------------------
posts  = [[79, 29.97], [1, -69], [79, -69]];
screw_d = 3.2;    // průchod pro vrut 2,5–2,9 mm

// --- lem na stranách bez bočnic ----------------------------------------
skirt_h = 5;
skirt_t = 2;

// zkosené levé čelo spodního dílu: od A k B, profil 70 – lichoběžník – 20 mm
chamfer_A = [88, 33];
chamfer_B = [50, 83];
front_ratio = [20, 18, 20];
h_high = 70;
h_low  = 20;
slope_clr = 0.4;  // vůle šikmé plochy lemu nad šikmou hranou stěny

// konec lemu na šikmé hraně vlevo dole (tam začíná šikmá stěna spodního dílu)
diag_P0      = [-66, 4.568];
diag_P1      = [-7.698, -79];
diag_end_len = 60.9;   // mm od rohu (-66; 4,568)

// --- ventilační žebrování ------------------------------------------------
// oblast od spojnice levého horního a pravého dolního sloupku k levému dolnímu rohu
vent_line   = [[79, 29.97], [1, -69]];
vent_border = 10;     // nežebrovaný okraj
slot_w      = 2.5;    // šířka štěrbiny
rib_w       = 2.0;    // šířka žebra
bridge_w    = 3.0;    // příčné přepážky
bridge_pitch = 25;
post_keep_r = 7;      // nežebrovaný kruh kolem otvorů na spojnici

// =====================================================================

function unit(v) = v / norm(v);

module outline2d() { polygon(outline); }

// polorovina na straně levého dolního rohu od spojnice sloupků
module vent_halfplane2d() {
  p1 = vent_line[0]; p2 = vent_line[1];
  d  = unit(p2 - p1);
  n  = [-d[1], d[0]];
  s  = ((n * ([-66, 50] - p1)) > 0) ? n : -n;
  polygon([p1 - 400*d, p1 + 400*d, p1 + 400*d + 400*s, p1 - 400*d + 400*s]);
}

module vent2d() {
  p1 = vent_line[0];
  ang = atan2(vent_line[1][1] - p1[1], vent_line[1][0] - p1[0]);
  pitch = slot_w + rib_w;
  difference() {
    intersection() {
      offset(delta = -vent_border) outline2d();
      vent_halfplane2d();
      // štěrbiny rovnoběžné se spojnicí sloupků
      translate(p1) rotate(ang)
        for (i = [-60 : 60]) translate([-300, i * pitch + rib_w/2]) square([600, slot_w]);
    }
    // příčné přepážky pro tuhost
    translate(p1) rotate(ang)
      for (j = [-20 : 20]) translate([j * bridge_pitch - bridge_w/2, -300]) square([bridge_w, 600]);
    for (p = posts) translate(p) circle(r = post_keep_r);
  }
}

// lem podél zkosení – spodní hrana kopíruje horní hranu stěny (zkosený protikus)
module chamfer_skirt() {
  d  = chamfer_B - chamfer_A;
  L  = norm(d);
  u  = d / L;
  tot = front_ratio[0] + front_ratio[1] + front_ratio[2];
  s1 = L * front_ratio[0] / tot;                       // konec 70mm části
  ds = (L * front_ratio[1] / tot) * skirt_h / (h_high - h_low);  // o kolik klesne o 5 mm
  z0 = box_h - skirt_h;
  intersection() {
    multmatrix([[u[0], 0,  u[1], chamfer_A[0]],
                [u[1], 0, -u[0], chamfer_A[1]],
                [0,    1,  0,    0],
                [0,    0,  0,    1]])
      translate([0, 0, -skirt_t])
        linear_extrude(skirt_t)
          polygon([[s1 + slope_clr, box_h + e], [s1 + slope_clr + ds, z0],
                   [L + 10, z0], [L + 10, box_h + e]]);
    translate([0, 0, z0 - 1]) linear_extrude(skirt_h + 2) outline2d();
  }
}

// lem na ostatních otevřených stranách (schod obrysu, levá a spodní strana,
// šikmá hrana vlevo dole až k šikmé stěně)
module open_skirt() {
  dd   = unit(diag_P1 - diag_P0);
  nin  = [-dd[1], dd[0]] * ((([-dd[1], dd[0]] * ([0, 0] - diag_P0)) > 0) ? 1 : -1);
  E    = diag_P0 + diag_end_len * dd;
  Pout = E - 15 * nin;
  Pin  = E + 15 * nin;
  translate([0, 0, box_h - skirt_h])
    linear_extrude(skirt_h + e)
      intersection() {
        difference() { outline2d(); offset(delta = -skirt_t) outline2d(); }
        polygon([[52.5, 95], [-90, 95], [-90, -20], Pout, Pin, [52.5, 47.5]]);
      }
}

module lid() {
  difference() {
    union() {
      translate([0, 0, box_h]) linear_extrude(lid_t) outline2d();
      chamfer_skirt();
      open_skirt();
    }
    translate([0, 0, box_h - 1]) linear_extrude(lid_t + 2) vent2d();
    for (p = posts) translate([p[0], p[1], box_h - 1]) cylinder(d = screw_d, h = lid_t + 2);
  }
}

if (part == "print") {
  // vnější (pohledová) plocha na podložce, lem nahoru – bez podpěr
  translate([0, 0, box_h + lid_t]) rotate([180, 0, 0]) lid();
} else {
  color("Gainsboro") import("stropni-krabicka.stl", convexity = 10);
  color("SteelBlue", 0.8) lid();
}
