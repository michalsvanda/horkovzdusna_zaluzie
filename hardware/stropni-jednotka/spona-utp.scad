// =====================================================================
//  Spona proti vytržení UTP – pro sloupky ve stropní krabičce
//  Sloupky: Ø6 mm, rozteč 13 mm, horní plocha 0,5 mm pod vrcholem kabelu.
//
//  Export k tisku (žebra nahoru, bez podpěr):
//    openscad -o spona-utp.stl spona-utp.scad
// =====================================================================

$fn = 48;

post_pitch = 13;     // rozteč sloupků
utp_d      = 6;      // průměr kabelu
gap        = 7;      // světlost mezi sloupky (= rozteč − průměr sloupku)

len   = 22;          // délka spony
width = 8;           // šířka spony (ve směru kabelu)
thick = 2.5;         // tloušťka

screw_d = 3.2;       // průchod pro vrut 2,5–2,9 mm
head_cb = 0;         // >0 = zahloubení pro hlavu (průměr), 0 = bez

// žebra na spodní straně, napříč kabelem; zakousnou se do pláště
rib_h     = 0.6;     // výška (k 0,5 mm stlačení od sloupků navíc)
rib_w     = 1.2;     // šířka u základny
rib_len   = gap - 1; // jen nad kabelem, mimo plochy sloupků
rib_offs  = [-2, 2]; // polohy žeber napříč šířkou spony

module strap() {
  difference() {
    union() {
      // tělo spony se zaoblenými konci
      hull()
        for (x = [-(len - width)/2, (len - width)/2])
          translate([x, 0, 0]) cylinder(d = width, h = thick);
      // žebra pod spodní plochou (z < 0)
      for (o = rib_offs)
        translate([-rib_len/2, o, 0])
          rotate([0, 90, 0])
            linear_extrude(rib_len)
              polygon([[0, -rib_w/2], [0, rib_w/2], [rib_h, 0]]);
    }
    // otvory pro vruty
    for (x = [-post_pitch/2, post_pitch/2]) {
      translate([x, 0, -1]) cylinder(d = screw_d, h = thick + 2);
      if (head_cb > 0) translate([x, 0, thick - 1]) cylinder(d = head_cb, h = 2);
    }
  }
}

// tisková poloha: horní plocha spony na podložce, žebra nahoru
translate([0, 0, thick]) rotate([180, 0, 0]) strap();
