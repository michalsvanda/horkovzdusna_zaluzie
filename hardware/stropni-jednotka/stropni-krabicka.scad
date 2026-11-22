// =====================================================================
//  Stropní krabička – spodní díl (servo, koncové spínače, DPS se svorkami)
//
//  Model vzniká doplněním základního tvaru zdroj/stropni-krabicka-zaklad.stl:
//  - zkosení vlevo nahoře s levým čelem 70 mm – přechod – 20 mm (průchod táhla)
//  - tři sloupky víka s otvory Ø2 × 40 mm
//  - dva sloupky DPS (rozteč 10 mm) s otvory Ø2 × 5 mm
//  - plný lichoběžníkový hranol pod úchyty serva
//  - dva zápustné otvory pro vruty do stropu se sloupkem 2 mm
//  - průchod UTP v pravém čele (shora, kabel přitlačí víko) a sloupky spony
//
//  Orientace v popisech = pohled do krabičky shora (od víka):
//    vlevo = +Y, vpravo = −Y, nahoře = +X, dole = −X
//
//  Export:  openscad -o stropni-krabicka.stl stropni-krabicka.scad
// =====================================================================

$fn = 64;
e = 0.01;

floor_t = 2;      // tloušťka dna
wall_t  = 3;      // tloušťka stěn
box_h   = 70;     // výška stěn = horní plocha sloupků víka

// --- obrys vlevo nahoře (zkosení) --------------------------------------------
chamfer_A = [88, 33];     // začátek zkosení na horní hraně
chamfer_B = [50, 83];     // konec zkosení na levém převisu
step_x    = 50;           // schod obrysu
step_y    = 50;

// levé čelo na zkosení: obdélník 70 mm – lichoběžník – obdélník 20 mm,
// délky v poměru 20 : 18 : 20
front_ratio = [20, 18, 20];
h_high = 70;
h_low  = 20;

// --- sloupky víka --------------------------------------------------------
lid_post_d     = 8;
lid_posts_base = [[1, -69], [79, -69]];
lid_post_new   = [79, 29.97];   // 9 mm od vnějších líců obou stěn, jako ostatní
lid_hole_d     = 2;
lid_hole_depth = 40;

// --- sloupky DPS ----------------------------------------------------------
dps_post_d     = 6;
dps_post_h     = 6;
dps_hole_d     = 2;
dps_hole_depth = 5;
dps_post_old   = [56, -44];
dps_post_new   = [50.12, -35.91];

// --- lichoběžníkový hranol bloku serva (lokální souřadnice bloku) ----------
blk_a     = 36.0047;
blk_pivot = [-2.31, -37.25];
trap_poly = [[15.19, -37.30], [15.19, -36.20], [15.40, -36.20], [24.40, -27.20],
             [50.40, -27.20], [59.40, -36.20], [60.19, -36.20], [60.19, -37.30]];
trap_z0   = 2;
trap_z1   = 29.5;
ear_holes = [[32.53, -31.56], [42.48, -31.58]];
ear_hole_d = 3.55;

// --- montáž na strop -------------------------------------------------------
boss_h  = 2;
boss_d  = 14;
screw_d = 4.5;
head_d  = 8.9;
mount_holes = [[72, 18],        // horní část krabičky
               [-28, 11.03]];   // pod blokem serva

// --- průchod UTP a spona ---------------------------------------------------
utp_d      = 6;       // průměr kabelu
utp_press  = 0.5;     // o kolik víko kabel přimáčkne
utp_x      = 14;      // poloha průchodu v pravém čele (spodní polovina)
wall_r_y0  = -79;     // pravé čelo: vnější a vnitřní líc
wall_r_y1  = -76;

clamp_x       = 30;                   // spona nad průchodem (kabel jde zdola nahoru)
clamp_post_d  = 6;
clamp_gap     = utp_d + 1;            // světlost mezi sloupky
clamp_y_wall  = wall_r_y1 + clamp_post_d/2 - 0.2;              // těsně u stěny
clamp_y_in    = clamp_y_wall + clamp_post_d + clamp_gap;       // druhý sloupek
clamp_post_h  = floor_t + utp_d - utp_press;                   // spona kabel přitlačí
clamp_hole_d  = 2;
clamp_hole_depth = 5;

// =====================================================================

module in_block_frame() {
  translate(blk_pivot) rotate(blk_a) translate(-blk_pivot) children();
}

// stěna podél zkosení; lokálně x = podél zkosení od A k B, y = výška
module chamfer_front() {
  d  = chamfer_B - chamfer_A;
  L  = norm(d);
  u  = d / L;
  s1 = L * front_ratio[0] / (front_ratio[0] + front_ratio[1] + front_ratio[2]);
  s2 = L * (front_ratio[0] + front_ratio[1]) / (front_ratio[0] + front_ratio[1] + front_ratio[2]);
  // sloupce: u, z, −n (pravotočivý systém); vytlačení do −z = dovnitř krabičky
  multmatrix([[u[0], 0,  u[1], chamfer_A[0]],
              [u[1], 0, -u[0], chamfer_A[1]],
              [0,    1,  0,    0],
              [0,    0,  0,    1]])
    translate([0, 0, -wall_t])
      linear_extrude(wall_t)
        polygon([[0, 0], [L + 5, 0], [L + 5, h_low], [s2, h_low],
                 [s1, h_high], [0, h_high]]);
}

module countersink() {
  top = floor_t + boss_h;
  translate([0, 0, -1]) cylinder(d = screw_d, h = top + 2);
  cs_h = (head_d - screw_d) / 2;
  translate([0, 0, top - cs_h]) cylinder(d1 = screw_d, d2 = head_d, h = cs_h + e);
  translate([0, 0, top]) cylinder(d = head_d, h = 1);
}

difference() {
  union() {
    difference() {
      import("zdroj/stropni-krabicka-zaklad.stl", convexity = 10);
      // levé čelo základního tvaru (nahrazeno čelem na zkosení)
      translate([29, 79.99, -1]) cube([60, 5, box_h + 2]);
    }

    chamfer_front();

    // levý horní sloupek víka (v rohu u zkosení)
    translate(lid_post_new) cylinder(d = lid_post_d, h = box_h);

    // druhý sloupek DPS
    translate(dps_post_new) cylinder(d = dps_post_d, h = dps_post_h);

    // plný lichoběžníkový hranol pod úchyty serva
    in_block_frame()
      translate([0, 0, trap_z0]) linear_extrude(trap_z1 - trap_z0) polygon(trap_poly);

    // sloupky montážních otvorů
    for (p = mount_holes) translate(p) cylinder(d = boss_d, h = floor_t + boss_h);

    // sloupky pro sponu UTP
    for (y = [clamp_y_wall, clamp_y_in])
      translate([clamp_x, y, 0]) cylinder(d = clamp_post_d, h = clamp_post_h);
  }

  // --- obrys: odříznout vše za zkosením a levý převis pod x = 50 ---
  translate([0, 0, -1]) linear_extrude(box_h + 2)
    polygon([chamfer_A, chamfer_B, [chamfer_B[0], 300], [300, 300], [300, chamfer_A[1]]]);
  translate([-300, step_y, -1]) cube([300 + step_x, 300, box_h + 2]);

  // otvory ve sloupcích víka
  for (p = concat(lid_posts_base, [lid_post_new]))
    translate([p[0], p[1], box_h - lid_hole_depth]) cylinder(d = lid_hole_d, h = lid_hole_depth + 1);

  // otvory ve sloupcích DPS
  for (p = [dps_post_old, dps_post_new])
    translate([p[0], p[1], dps_post_h - dps_hole_depth]) cylinder(d = dps_hole_d, h = dps_hole_depth + 1);

  // obnovení otvorů pro uši serva
  in_block_frame()
    for (p = ear_holes) translate([p[0], p[1], trap_z0]) cylinder(d = ear_hole_d, h = trap_z1);

  // zápustné otvory na strop
  for (p = mount_holes) translate(p) countersink();

  // průchod UTP v pravém čele, shora, s půlkruhovým dnem
  utp_zc = box_h - utp_d + utp_press + (utp_d + 0.5) / 2;
  translate([utp_x - (utp_d + 0.5)/2, wall_r_y0 - 1, utp_zc]) cube([utp_d + 0.5, wall_t + 2, box_h]);
  translate([utp_x, wall_r_y0 - 1, utp_zc]) rotate([-90, 0, 0])
    cylinder(d = utp_d + 0.5, h = wall_t + 2);

  // otvory ve sloupcích spony
  for (y = [clamp_y_wall, clamp_y_in])
    translate([clamp_x, y, clamp_post_h - clamp_hole_depth]) cylinder(d = clamp_hole_d, h = clamp_hole_depth + 1);
}
